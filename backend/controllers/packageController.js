
const pool = require("../config/db");

// Get all tour packages
const getAllPackages = async (req, res) => {
    try {
        const result = await pool.query(`
            SELECT
                tp.package_id,
                tp.package_name,
                tp.description,
                tp.duration_days,
                tp.base_price,

                COALESCE(
                    json_agg(
                        json_build_object(
                            'destination_id', d.destination_id,
                            'destination_name', d.destination_name,
                            'stop_order', pd.stop_order
                        )
                        ORDER BY pd.stop_order
                    ) FILTER (WHERE d.destination_id IS NOT NULL),
                    '[]'
                ) AS destinations

            FROM tour_packages tp

            LEFT JOIN package_destinations pd
                ON tp.package_id = pd.package_id

            LEFT JOIN destinations d
                ON pd.destination_id = d.destination_id

            GROUP BY tp.package_id

            ORDER BY tp.package_id;
        `);

        res.status(200).json(result.rows);

    } catch (error) {
        console.error("Error retrieving packages:", error.message);

        res.status(500).json({
            message: "Server error while retrieving packages."
        });
    }
};


const getPackageById = async (req, res) => {
    try {
        const { id } = req.params;

        // Validate package ID
        if (!Number.isInteger(Number(id)) || Number(id) <= 0) {
            return res.status(400).json({
                message: "Invalid package ID."
            });
        }

        const result = await pool.query(`
            SELECT
                tp.package_id,
                tp.package_name,
                tp.description,
                tp.duration_days,
                tp.base_price,

                COALESCE(
                    json_agg(
                        json_build_object(
                            'destination_id', d.destination_id,
                            'destination_name', d.destination_name,
                            'stop_order', pd.stop_order,
                            'distance_to_next_km', dr.distance_km,
                            'estimated_duration_to_next_minutes',
                                dr.estimated_duration_minutes
                        )
                        ORDER BY pd.stop_order
                    ) FILTER (WHERE d.destination_id IS NOT NULL),
                    '[]'
                ) AS destinations

            FROM tour_packages tp

            LEFT JOIN package_destinations pd
                ON tp.package_id = pd.package_id

            LEFT JOIN destinations d
                ON pd.destination_id = d.destination_id

            LEFT JOIN package_destinations next_pd
                ON next_pd.package_id = pd.package_id
                AND next_pd.stop_order = pd.stop_order + 1

            LEFT JOIN destination_routes dr
                ON dr.origin_destination_id = pd.destination_id
                AND dr.destination_destination_id = next_pd.destination_id

            WHERE tp.package_id = $1

            GROUP BY tp.package_id;
        `, [id]);

        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "Tour package not found."
            });
        }

        res.status(200).json(result.rows[0]);

    } catch (error) {
        console.error("Error retrieving package:", error.message);

        res.status(500).json({
            message: "Server error while retrieving package."
        });
    }
};


const createPackage = async (req, res) => {
    const {
        package_name,
        description,
        duration_days,
        base_price,
        destinations
    } = req.body;

    // Basic validation
    if (
        !package_name ||
        !Number.isInteger(duration_days) ||
        duration_days <= 0 ||
        !Number.isFinite(Number(base_price)) ||
        Number(base_price) < 0 ||
        !Array.isArray(destinations) ||
        destinations.length === 0
    ) {
        return res.status(400).json({
            message: "Invalid package details or destinations."
        });
    }

    const client = await pool.connect();

    try {
        await client.query("BEGIN");

        // Insert package
        const packageResult = await client.query(
            `INSERT INTO tour_packages
                (package_name, description, duration_days, base_price)
             VALUES ($1, $2, $3, $4)
             RETURNING *`,
            [package_name, description, duration_days, base_price]
        );

        const newPackage = packageResult.rows[0];

        // Insert package destinations
        for (let i = 0; i < destinations.length; i++) {
            await client.query(
                `INSERT INTO package_destinations
                    (package_id, destination_id, stop_order)
                 VALUES ($1, $2, $3)`,
                [newPackage.package_id, destinations[i], i + 1]
            );
        }

        await client.query("COMMIT");

        res.status(201).json({
            message: "Tour package created successfully.",
            package: newPackage
        });

    } catch (error) {
        await client.query("ROLLBACK");

        console.error("Error creating package:", error.message);

        res.status(500).json({
            message: "Server error while creating package."
        });

    } finally {
        client.release();
    }
};


const updatePackage = async (req, res) => {
    const { id } = req.params;

    const {
        package_name,
        description,
        duration_days,
        base_price,
        destinations
    } = req.body;

    if (
        !Number.isInteger(Number(id)) ||
        Number(id) <= 0 ||
        !package_name ||
        !Number.isInteger(duration_days) ||
        duration_days <= 0 ||
        !Number.isFinite(Number(base_price)) ||
        Number(base_price) < 0 ||
        !Array.isArray(destinations) ||
        destinations.length === 0
    ) {
        return res.status(400).json({
            message: "Invalid package details or destinations."
        });
    }

    const client = await pool.connect();

    try {
        await client.query("BEGIN");

        // Update package details
        const packageResult = await client.query(
            `UPDATE tour_packages
             SET package_name = $1,
                 description = $2,
                 duration_days = $3,
                 base_price = $4
             WHERE package_id = $5
             RETURNING *`,
            [
                package_name,
                description,
                duration_days,
                base_price,
                id
            ]
        );

        if (packageResult.rows.length === 0) {
            await client.query("ROLLBACK");

            return res.status(404).json({
                message: "Tour package not found."
            });
        }

        // Remove old destination relationships
        await client.query(
            `DELETE FROM package_destinations
             WHERE package_id = $1`,
            [id]
        );

        // Insert the updated destination relationships
        for (let i = 0; i < destinations.length; i++) {
            await client.query(
                `INSERT INTO package_destinations
                    (package_id, destination_id, stop_order)
                 VALUES ($1, $2, $3)`,
                [id, destinations[i], i + 1]
            );
        }

        await client.query("COMMIT");

        res.status(200).json({
            message: "Tour package updated successfully.",
            package: packageResult.rows[0]
        });

    } catch (error) {
        await client.query("ROLLBACK");

        console.error("Error updating package:", error.message);

        res.status(500).json({
            message: "Server error while updating package."
        });

    } finally {
        client.release();
    }
};


const deletePackage = async (req, res) => {
    const { id } = req.params;

    if (!Number.isInteger(Number(id)) || Number(id) <= 0) {
        return res.status(400).json({
            message: "Invalid package ID."
        });
    }

    const client = await pool.connect();

    try {
        await client.query("BEGIN");

        // Check whether package exists
        const packageResult = await client.query(
            `SELECT *
             FROM tour_packages
             WHERE package_id = $1
             FOR UPDATE`,
            [id]
        );

        if (packageResult.rows.length === 0) {
            await client.query("ROLLBACK");

            return res.status(404).json({
                message: "Tour package not found."
            });
        }

        // Delete package-destination relationships
        await client.query(
            `DELETE FROM package_destinations
             WHERE package_id = $1`,
            [id]
        );

        // Delete package
        await client.query(
            `DELETE FROM tour_packages
             WHERE package_id = $1`,
            [id]
        );

        await client.query("COMMIT");

        res.status(200).json({
            message: "Tour package deleted successfully."
        });

    } catch (error) {
        await client.query("ROLLBACK");

        console.error("Error deleting package:", error.message);

        res.status(500).json({
            message: "Server error while deleting package."
        });

    } finally {
        client.release();
    }
};




module.exports = {
    getAllPackages,
    getPackageById,
    createPackage,
    updatePackage,
    deletePackage
};
