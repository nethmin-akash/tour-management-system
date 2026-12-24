const pool = require("../config/db");

// Get all destinations
const getAllDestinations = async (req, res) => {
    try {
        const result = await pool.query(
            "SELECT * FROM destinations ORDER BY destination_id"
        );

        res.status(200).json(result.rows);

    } catch (error) {
        console.error("Error fetching destinations:", error.message);

        res.status(500).json({
            message: "Internal server error"
        });
    }
};

// Create a destination
const createDestination = async (req, res) => {
    try {
        const {
            destination_name,
            description,
            district,
            latitude,
            longitude
        } = req.body;

        const result = await pool.query(
            `INSERT INTO destinations
            (destination_name, description, district, latitude, longitude)
            VALUES ($1, $2, $3, $4, $5)
            RETURNING *`,
            [
                destination_name,
                description,
                district,
                latitude,
                longitude
            ]
        );

        res.status(201).json(result.rows[0]);

    } catch (error) {
        console.error("Error creating destination:", error.message);

        res.status(500).json({
            message: "Internal server error"
        });
    }
};

// Get a destination
const getDestinationById = async (req, res) => {
    try {
        const { id } = req.params;

        const result = await pool.query(
            "SELECT * FROM destinations WHERE destination_id = $1",
            [id]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "Destination not found"
            });
        }

        res.status(200).json(result.rows[0]);

    } catch (error) {
        console.error("Error fetching destination:", error.message);

        res.status(500).json({
            message: "Internal server error"
        });
    }
};

// Update destination
const updateDestination = async (req, res) => {
    try {
        const { id } = req.params;

        const {
            destination_name,
            description,
            district,
            latitude,
            longitude
        } = req.body;

        const result = await pool.query(
            `UPDATE destinations
             SET destination_name = $1,
                 description = $2,
                 district = $3,
                 latitude = $4,
                 longitude = $5
             WHERE destination_id = $6
             RETURNING *`,
            [
                destination_name,
                description,
                district,
                latitude,
                longitude,
                id
            ]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "Destination not found"
            });
        }

        res.status(200).json({
            message: "Destination updated successfully",
            destination: result.rows[0]
        });

    } catch (error) {
        console.error("Error updating destination:", error.message);

        res.status(500).json({
            message: "Internal server error"
        });
    }
};

// Delete a destination
const deleteDestination = async (req, res) => {
    try {
        const { id } = req.params;

        const result = await pool.query(
            `DELETE FROM destinations
             WHERE destination_id = $1
             RETURNING *`,
            [id]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "Destination not found"
            });
        }

        res.status(200).json({
            message: "Destination deleted successfully",
            destination: result.rows[0]
        });

    } catch (error) {
        console.error("Error deleting destination:", error.message);

        res.status(500).json({
            message: "Internal server error"
        });
    }
};

module.exports = {
    getAllDestinations,
    createDestination,
    getDestinationById,
    updateDestination,
    deleteDestination
};