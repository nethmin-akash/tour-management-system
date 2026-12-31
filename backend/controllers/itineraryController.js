
const pool = require("../config/db");

// Validate YYYY-MM-DD dates.
const isValidDate = (value) => {
    if (!/^\d{4}-\d{2}-\d{2}$/.test(value)) {
        return false;
    }

    const date = new Date(`${value}T00:00:00Z`);

    return !Number.isNaN(date.getTime()) &&
        date.toISOString().slice(0, 10) === value;
};

const formatDate = (value) => {
    if (value instanceof Date) {
        return value.toISOString().slice(0, 10);
    }

    return String(value).slice(0, 10);
};

// Validate itinerary stop data before inserting it.
const validateStops = (stops) => {
    if (!Array.isArray(stops) || stops.length === 0) {
        return "At least one itinerary stop is required.";
    }

    const usedPositions = new Set();

    for (const stop of stops) {
        const {
            destination_id,
            day_number,
            stop_order,
            arrival_date,
            departure_date
        } = stop;

        if (
            !Number.isInteger(Number(destination_id)) ||
            Number(destination_id) <= 0 ||
            !Number.isInteger(Number(day_number)) ||
            Number(day_number) <= 0 ||
            !Number.isInteger(Number(stop_order)) ||
            Number(stop_order) <= 0
        ) {
            return "Each stop must have valid destination_id, day_number and stop_order values.";
        }

        const position = `${day_number}-${stop_order}`;

        if (usedPositions.has(position)) {
            return "Stop order must be unique within each day.";
        }

        usedPositions.add(position);

        if (
            arrival_date &&
            !isValidDate(arrival_date)
        ) {
            return "Invalid arrival_date. Use YYYY-MM-DD.";
        }

        if (
            departure_date &&
            !isValidDate(departure_date)
        ) {
            return "Invalid departure_date. Use YYYY-MM-DD.";
        }

        if (
            arrival_date &&
            departure_date &&
            departure_date < arrival_date
        ) {
            return "Departure date cannot be earlier than arrival date.";
        }
    }

    return null;
};

// Check that all itinerary destinations belong to the trip request.
const validateDestinations = async (client, tripRequestId, stops) => {
    const destinationIds = [
        ...new Set(stops.map(stop => Number(stop.destination_id)))
    ];

    const result = await client.query(
        `SELECT destination_id
         FROM trip_request_destinations
         WHERE trip_request_id = $1
         AND destination_id = ANY($2::integer[])`,
        [tripRequestId, destinationIds]
    );

    if (result.rows.length !== destinationIds.length) {
        return "One or more destinations do not belong to this trip request.";
    }

    const activeResult = await client.query(
        `SELECT destination_id
         FROM destinations
         WHERE destination_id = ANY($1::integer[])
         AND is_active = TRUE`,
        [destinationIds]
    );

    if (activeResult.rows.length !== destinationIds.length) {
        return "One or more destinations are inactive or unavailable.";
    }

    return null;
};

// Insert the itinerary stops.
const insertStops = async (client, itineraryId, stops) => {
    for (const stop of stops) {
        await client.query(
            `INSERT INTO itinerary_stops
                (
                    itinerary_id,
                    destination_id,
                    day_number,
                    stop_order,
                    arrival_date,
                    departure_date,
                    notes
                )
             VALUES ($1, $2, $3, $4, $5, $6, $7)`,
            [
                itineraryId,
                stop.destination_id,
                stop.day_number,
                stop.stop_order,
                stop.arrival_date || null,
                stop.departure_date || null,
                stop.notes || null
            ]
        );
    }
};

// Create the initial itinerary.
const createItinerary = async (req, res) => {
    const {
        trip_request_id,
        notes,
        stops
    } = req.body;

    const requestId = Number(trip_request_id);

    if (!Number.isInteger(requestId) || requestId <= 0) {
        return res.status(400).json({
            message: "A valid trip_request_id is required."
        });
    }

    if (notes !== undefined && notes !== null && typeof notes !== "string") {
        return res.status(400).json({
            message: "Itinerary notes must be a string."
        });
    }

    if (typeof notes === "string" && notes.length > 2000) {
        return res.status(400).json({
            message: "Itinerary notes cannot exceed 2000 characters."
        });
    }

    const validationError = validateStops(stops);

    if (validationError) {
        return res.status(400).json({
            message: validationError
        });
    }

    const client = await pool.connect();

    try {
        await client.query("BEGIN");

        // Lock the request so two staff members cannot create
        // the first itinerary simultaneously.
        const requestResult = await client.query(
            `SELECT *
             FROM trip_requests
             WHERE trip_request_id = $1
             FOR UPDATE`,
            [requestId]
        );

        if (requestResult.rows.length === 0) {
            await client.query("ROLLBACK");

            return res.status(404).json({
                message: "Trip request not found."
            });
        }

        const tripRequest = requestResult.rows[0];

        if (tripRequest.request_status !== "approved") {
            await client.query("ROLLBACK");

            return res.status(400).json({
                message: "An itinerary can only be created for an approved trip request."
            });
        }

        const existingResult = await client.query(
            `SELECT itinerary_id
             FROM itineraries
             WHERE trip_request_id = $1
             LIMIT 1`,
            [requestId]
        );

        if (existingResult.rows.length > 0) {
            await client.query("ROLLBACK");

            return res.status(409).json({
                message: "An itinerary already exists. Create a revision instead."
            });
        }

        const startDate = formatDate(tripRequest.start_date);
        const endDate = formatDate(tripRequest.end_date);

        const durationDays =
            Math.floor(
                (new Date(`${endDate}T00:00:00Z`) -
                 new Date(`${startDate}T00:00:00Z`)) / 86400000
            ) + 1;

        for (const stop of stops) {
            if (Number(stop.day_number) > durationDays) {
                await client.query("ROLLBACK");

                return res.status(400).json({
                    message: "A stop cannot be scheduled beyond the trip duration."
                });
            }

            if (
                (stop.arrival_date &&
                    (stop.arrival_date < startDate || stop.arrival_date > endDate)) ||
                (stop.departure_date &&
                    (stop.departure_date < startDate || stop.departure_date > endDate))
            ) {
                await client.query("ROLLBACK");

                return res.status(400).json({
                    message: "Stop dates must fall within the trip request dates."
                });
            }
        }

        const destinationError = await validateDestinations(
            client,
            requestId,
            stops
        );

        if (destinationError) {
            await client.query("ROLLBACK");

            return res.status(400).json({
                message: destinationError
            });
        }

        const itineraryResult = await client.query(
            `INSERT INTO itineraries
                (
                    trip_request_id,
                    previous_itinerary_id,
                    version_number,
                    created_by,
                    notes
                )
             VALUES ($1, NULL, 1, $2, $3)
             RETURNING *`,
            [
                requestId,
                req.user.user_id,
                notes?.trim() || null
            ]
        );

        const itinerary = itineraryResult.rows[0];

        await insertStops(client, itinerary.itinerary_id, stops);

        await client.query("COMMIT");

        return res.status(201).json({
            message: "Itinerary created successfully.",
            itinerary_id: itinerary.itinerary_id,
            version_number: itinerary.version_number
        });

    } catch (error) {
        try {
            await client.query("ROLLBACK");
        } catch (rollbackError) {
            console.error("Rollback error:", rollbackError);
        }

        console.error("Create itinerary error:", error);

        return res.status(500).json({
            message: "An error occurred while creating the itinerary."
        });

    } finally {
        client.release();
    }
};

// Retrieve one itinerary, including its stops.
const getItineraryById = async (req, res) => {
    const itineraryId = Number(req.params.id);

    if (!Number.isInteger(itineraryId) || itineraryId <= 0) {
        return res.status(400).json({
            message: "Invalid itinerary ID."
        });
    }

    try {
        const itineraryResult = await pool.query(
            `SELECT
                i.*,
                tr.start_date,
                tr.end_date,
                tr.request_status,
                u.full_name AS created_by_name
             FROM itineraries i
             JOIN trip_requests tr
                ON tr.trip_request_id = i.trip_request_id
             JOIN users u
                ON u.user_id = i.created_by
             WHERE i.itinerary_id = $1`,
            [itineraryId]
        );

        if (itineraryResult.rows.length === 0) {
            return res.status(404).json({
                message: "Itinerary not found."
            });
        }

        const stopsResult = await pool.query(
            `SELECT
                s.itinerary_stop_id,
                s.destination_id,
                d.destination_name,
                s.day_number,
                s.stop_order,
                s.arrival_date,
                s.departure_date,
                s.notes
             FROM itinerary_stops s
             JOIN destinations d
                ON d.destination_id = s.destination_id
             WHERE s.itinerary_id = $1
             ORDER BY s.day_number, s.stop_order`,
            [itineraryId]
        );

        return res.status(200).json({
            itinerary: itineraryResult.rows[0],
            stops: stopsResult.rows
        });

    } catch (error) {
        console.error("Get itinerary error:", error);

        return res.status(500).json({
            message: "An error occurred while retrieving the itinerary."
        });
    }
};

// Retrieve the latest itinerary and its version history for a request.
const getItineraryByTripRequest = async (req, res) => {
    const requestId = Number(req.params.tripRequestId);

    if (!Number.isInteger(requestId) || requestId <= 0) {
        return res.status(400).json({
            message: "Invalid trip request ID."
        });
    }

    try {
        const result = await pool.query(
            `SELECT
                itinerary_id,
                trip_request_id,
                previous_itinerary_id,
                version_number,
                created_by,
                created_at,
                notes
             FROM itineraries
             WHERE trip_request_id = $1
             ORDER BY version_number DESC`,
            [requestId]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "No itinerary has been created for this trip request."
            });
        }

        const latestItinerary = result.rows[0];

        const stopsResult = await pool.query(
            `SELECT
                s.itinerary_stop_id,
                s.destination_id,
                d.destination_name,
                s.day_number,
                s.stop_order,
                s.arrival_date,
                s.departure_date,
                s.notes
             FROM itinerary_stops s
             JOIN destinations d
                ON d.destination_id = s.destination_id
             WHERE s.itinerary_id = $1
             ORDER BY s.day_number, s.stop_order`,
            [latestItinerary.itinerary_id]
        );

        return res.status(200).json({
            latest_itinerary: {
                ...latestItinerary,
                stops: stopsResult.rows
            },
            versions: result.rows
        });

    } catch (error) {
        console.error("Get itinerary by request error:", error);

        return res.status(500).json({
            message: "An error occurred while retrieving the itinerary."
        });
    }
};

// Create a new version without overwriting the previous itinerary.
const createItineraryRevision = async (req, res) => {
    const requestId = Number(req.params.tripRequestId);
    const { notes, stops } = req.body;

    if (!Number.isInteger(requestId) || requestId <= 0) {
        return res.status(400).json({
            message: "Invalid trip request ID."
        });
    }

    if (notes !== undefined && notes !== null && typeof notes !== "string") {
        return res.status(400).json({
            message: "Itinerary notes must be a string."
        });
    }

    if (typeof notes === "string" && notes.length > 2000) {
        return res.status(400).json({
            message: "Itinerary notes cannot exceed 2000 characters."
        });
    }

    const validationError = validateStops(stops);

    if (validationError) {
        return res.status(400).json({
            message: validationError
        });
    }

    const client = await pool.connect();

    try {
        await client.query("BEGIN");

        const requestResult = await client.query(
            `SELECT *
             FROM trip_requests
             WHERE trip_request_id = $1
             FOR UPDATE`,
            [requestId]
        );

        if (requestResult.rows.length === 0) {
            await client.query("ROLLBACK");

            return res.status(404).json({
                message: "Trip request not found."
            });
        }

        const tripRequest = requestResult.rows[0];

        if (tripRequest.request_status !== "approved") {
            await client.query("ROLLBACK");

            return res.status(400).json({
                message: "Only approved trip requests can have itineraries."
            });
        }

        const previousResult = await client.query(
            `SELECT *
             FROM itineraries
             WHERE trip_request_id = $1
             ORDER BY version_number DESC
             LIMIT 1`,
            [requestId]
        );

        if (previousResult.rows.length === 0) {
            await client.query("ROLLBACK");

            return res.status(404).json({
                message: "No existing itinerary was found. Create the initial itinerary first."
            });
        }

        const previousItinerary = previousResult.rows[0];

        const startDate = formatDate(tripRequest.start_date);
        const endDate = formatDate(tripRequest.end_date);

        const durationDays =
            Math.floor(
                (new Date(`${endDate}T00:00:00Z`) -
                 new Date(`${startDate}T00:00:00Z`)) / 86400000
            ) + 1;

        for (const stop of stops) {
            if (Number(stop.day_number) > durationDays) {
                await client.query("ROLLBACK");

                return res.status(400).json({
                    message: "A stop cannot be scheduled beyond the trip duration."
                });
            }

            if (
                (stop.arrival_date &&
                    (stop.arrival_date < startDate || stop.arrival_date > endDate)) ||
                (stop.departure_date &&
                    (stop.departure_date < startDate || stop.departure_date > endDate))
            ) {
                await client.query("ROLLBACK");

                return res.status(400).json({
                    message: "Stop dates must fall within the trip request dates."
                });
            }
        }

        const destinationError = await validateDestinations(
            client,
            requestId,
            stops
        );

        if (destinationError) {
            await client.query("ROLLBACK");

            return res.status(400).json({
                message: destinationError
            });
        }

        const newItineraryResult = await client.query(
            `INSERT INTO itineraries
                (
                    trip_request_id,
                    previous_itinerary_id,
                    version_number,
                    created_by,
                    notes
                )
             VALUES ($1, $2, $3, $4, $5)
             RETURNING *`,
            [
                requestId,
                previousItinerary.itinerary_id,
                previousItinerary.version_number + 1,
                req.user.user_id,
                notes?.trim() || null
            ]
        );

        const newItinerary = newItineraryResult.rows[0];

        await insertStops(client, newItinerary.itinerary_id, stops);

        await client.query("COMMIT");

        return res.status(201).json({
            message: "Itinerary revision created successfully.",
            itinerary_id: newItinerary.itinerary_id,
            previous_itinerary_id: newItinerary.previous_itinerary_id,
            version_number: newItinerary.version_number
        });

    } catch (error) {
        try {
            await client.query("ROLLBACK");
        } catch (rollbackError) {
            console.error("Rollback error:", rollbackError);
        }

        console.error("Create itinerary revision error:", error);

        return res.status(500).json({
            message: "An error occurred while creating the itinerary revision."
        });

    } finally {
        client.release();
    }
};

module.exports = {
    createItinerary,
    getItineraryById,
    getItineraryByTripRequest,
    createItineraryRevision
};
