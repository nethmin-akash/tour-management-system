
const pool = require("../config/db");

// Create a trip request
const createTripRequest = async (req, res) => {
    const {
        package_id,
        start_date,
        end_date,
        passenger_count,
        destinations,
        customer_notes
    } = req.body;

    // Validate dates
    const isValidDate = (date) => {
        if (typeof date !== "string" ||
            !/^\d{4}-\d{2}-\d{2}$/.test(date)) {
            return false;
        }

        const parsed = new Date(`${date}T00:00:00Z`);

        return !Number.isNaN(parsed.getTime()) &&
            parsed.toISOString().slice(0, 10) === date;
    };

    if (
        !isValidDate(start_date) ||
        !isValidDate(end_date) ||
        end_date < start_date ||
        !Number.isInteger(Number(passenger_count)) ||
        Number(passenger_count) <= 0
    ) {
        return res.status(400).json({
            message: "Invalid trip dates or passenger count."
        });
    }

    
    // Validate customer notes
    let cleanedNotes = null;

    if (customer_notes !== undefined && customer_notes !== null) {
        if (typeof customer_notes !== "string") {
            return res.status(400).json({
                message: "Customer notes must be text."
            });
        }

        cleanedNotes = customer_notes.trim();

        if (cleanedNotes.length > 2000) {
            return res.status(400).json({
                message: "Customer notes cannot exceed 2000 characters."
            });
        }

        if (cleanedNotes === "") {
            cleanedNotes = null;
        }
    }

    // Determine whether this is a package or custom request
    const isPackageRequest =
        package_id !== undefined && package_id !== null;

    if (
        isPackageRequest &&
        (!Number.isInteger(Number(package_id)) ||
            Number(package_id) <= 0)
    ) {
        return res.status(400).json({
            message: "Invalid package ID."
        });
    }

    if (
        !isPackageRequest &&
        (!Array.isArray(destinations) || destinations.length === 0)
    ) {
        return res.status(400).json({
            message: "Please provide at least one destination."
        });
    }
    

    const client = await pool.connect();

    try {
        await client.query("BEGIN");

        // Find the customer associated with the authenticated user
        const customerResult = await client.query(
            `SELECT customer_id
             FROM customers
             WHERE user_id = $1`,
            [req.user.user_id]
        );

        if (customerResult.rows.length === 0) {
            await client.query("ROLLBACK");

            return res.status(404).json({
                message: "Customer profile not found."
            });
        }

        const customerId = customerResult.rows[0].customer_id;

        let selectedDestinations = [];

        if (isPackageRequest) {

            // Check whether the selected package exists and is active
            const packageResult = await client.query(
                `SELECT package_id
                 FROM tour_packages
                 WHERE package_id = $1
                 AND is_active = TRUE`,
                [Number(package_id)]
            );

            if (packageResult.rows.length === 0) {
                await client.query("ROLLBACK");

                return res.status(404).json({
                    message: "Tour package not found or inactive."
                });
            }

            // Get the destinations belonging to the package
            const destinationResult = await client.query(
                `SELECT
                    d.destination_id,
                    d.destination_name
                 FROM package_destinations pd
                 JOIN destinations d
                    ON pd.destination_id = d.destination_id
                 WHERE pd.package_id = $1
                 AND d.is_active = TRUE
                 ORDER BY pd.stop_order`,
                [Number(package_id)]
            );

            selectedDestinations = destinationResult.rows;

        } else {

            // Validate custom destination IDs
            const destinationIds = destinations.map(Number);

            if (
                destinationIds.some(id =>
                    !Number.isInteger(id) || id <= 0
                ) ||
                new Set(destinationIds).size !== destinationIds.length
            ) {
                await client.query("ROLLBACK");

                return res.status(400).json({
                    message: "Invalid or duplicate destination IDs."
                });
            }

            // Check that all selected destinations exist and are active
            const destinationResult = await client.query(
                `SELECT destination_id, destination_name
                 FROM destinations
                 WHERE destination_id = ANY($1::int[])
                 AND is_active = TRUE`,
                [destinationIds]
            );

            if (destinationResult.rows.length !== destinationIds.length) {
                await client.query("ROLLBACK");

                return res.status(400).json({
                    message: "One or more destinations are invalid or inactive."
                });
            }

            // Preserve the order selected by the customer
            const destinationMap = new Map(
                destinationResult.rows.map(destination => [
                    destination.destination_id,
                    destination
                ])
            );

            selectedDestinations = destinationIds.map(
                id => destinationMap.get(id)
            );
        }

        if (selectedDestinations.length === 0) {
            await client.query("ROLLBACK");

            return res.status(400).json({
                message: "The selected package has no active destinations."
            });
        }


        // Create the trip request
        const requestResult = await client.query(
            `INSERT INTO trip_requests (
                customer_id,
                package_id,
                start_date,
                end_date,
                passenger_count,
                customer_notes
            )
            VALUES ($1, $2, $3, $4, $5, $6)
            RETURNING *`,
            [
                customerId,
                isPackageRequest ? Number(package_id) : null,
                start_date,
                end_date,
                Number(passenger_count),
                cleanedNotes
            ]
        );

        const newRequest = requestResult.rows[0];

        // Insert the selected destinations
        for (let i = 0; i < selectedDestinations.length; i++) {
            await client.query(
                `INSERT INTO trip_request_destinations
                    (trip_request_id, destination_id, stop_order)
                 VALUES ($1, $2, $3)`,
                [
                    newRequest.trip_request_id,
                    selectedDestinations[i].destination_id,
                    i + 1
                ]
            );
        }

        await client.query("COMMIT");

        res.status(201).json({
            message: "Trip request created successfully.",
            trip_request: newRequest,
            destinations: selectedDestinations
        });

    } catch (error) {
        await client.query("ROLLBACK");

        console.error("Create trip request error:", error);

        res.status(500).json({
            message: "Unable to create trip request."
        });

    } finally {
        client.release();
    }
};


const getMyTripRequests = async (req, res) => {
    try {
        const result = await pool.query(
            `SELECT
                tr.trip_request_id,
                tr.package_id,
                tp.package_name,
                tr.start_date,
                tr.end_date,
                tr.passenger_count,
                tr.customer_notes,
                tr.request_status,
                tr.created_at,
                COALESCE(
                    json_agg(
                        json_build_object(
                            'destination_id', d.destination_id,
                            'destination_name', d.destination_name,
                            'stop_order', trd.stop_order
                        )
                        ORDER BY trd.stop_order
                    ) FILTER (WHERE d.destination_id IS NOT NULL),
                    '[]'
                ) AS destinations
            FROM trip_requests tr
            JOIN customers c
                ON tr.customer_id = c.customer_id
            LEFT JOIN tour_packages tp
                ON tr.package_id = tp.package_id
            LEFT JOIN trip_request_destinations trd
                ON tr.trip_request_id = trd.trip_request_id
            LEFT JOIN destinations d
                ON trd.destination_id = d.destination_id
            WHERE c.user_id = $1
            GROUP BY tr.trip_request_id, tp.package_name
            ORDER BY tr.created_at DESC`,
            [req.user.user_id]
        );

        return res.status(200).json({
            count: result.rows.length,
            trip_requests: result.rows
        });

    } catch (error) {
        console.error("Get my trip requests error:", error);

        return res.status(500).json({
            message: "Server error while retrieving your trip requests."
        });
    }
};

 const getAllTripRequests = async (req, res) => {
    try {
        const result = await pool.query(
            `SELECT
                tr.trip_request_id,
                tr.customer_id,
                u.full_name AS customer_name,
                u.email AS customer_email,
                u.phone AS customer_phone,
                tr.package_id,
                tp.package_name,
                tr.start_date,
                tr.end_date,
                tr.passenger_count,
                tr.customer_notes,
                tr.request_status,
                tr.created_at,
                COALESCE(
                    (
                        SELECT json_agg(
                            json_build_object(
                                'destination_id', d.destination_id,
                                'destination_name', d.destination_name,
                                'stop_order', trd.stop_order
                            )
                            ORDER BY trd.stop_order
                        )
                        FROM trip_request_destinations trd
                        JOIN destinations d
                            ON trd.destination_id = d.destination_id
                        WHERE trd.trip_request_id = tr.trip_request_id
                    ),
                    '[]'
                ) AS destinations
            FROM trip_requests tr
            JOIN customers c
                ON tr.customer_id = c.customer_id
            JOIN users u
                ON c.user_id = u.user_id
            LEFT JOIN tour_packages tp
                ON tr.package_id = tp.package_id
            ORDER BY tr.created_at DESC`
        );

        return res.status(200).json({
            count: result.rows.length,
            trip_requests: result.rows
        });

    } catch (error) {
        console.error("Get all trip requests error:", error);

        return res.status(500).json({
            message: "Server error while retrieving trip requests."
        });
    }
};

const updateTripRequestStatus = async (req, res) => {
    try {
        const { id } = req.params;
        const { request_status } = req.body;

        // Validate trip request ID
        const tripRequestId = Number(id);

        if (!Number.isInteger(tripRequestId) || tripRequestId <= 0) {
            return res.status(400).json({
                message: "Invalid trip request ID."
            });
        }

        // Validate request status
        const allowedStatuses = [
            "pending",
            "approved",
            "rejected"
        ];

        if (!allowedStatuses.includes(request_status)) {
            return res.status(400).json({
                message: "Invalid request status. Allowed values: pending, approved, rejected."
            });
        }

        // Update the request status
        const result = await pool.query(
            `UPDATE trip_requests
             SET request_status = $1
             WHERE trip_request_id = $2
             RETURNING trip_request_id, request_status`,
            [request_status, tripRequestId]
        );

        // Check whether the request exists
        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "Trip request not found."
            });
        }

        return res.status(200).json({
            message: "Trip request status updated successfully.",
            trip_request: result.rows[0]
        });

    } catch (error) {
        console.error("Update trip request status error:", error);

        return res.status(500).json({
            message: "Server error while updating trip request status."
        });
    }
};


module.exports = {
    createTripRequest,
    getMyTripRequests,
    getAllTripRequests,
    updateTripRequestStatus
};
