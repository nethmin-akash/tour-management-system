
const pool = require("../config/db");

const getProfile = async (req, res) => {
    try {
        // Get authenticated user's ID from middleware
        const userId = req.user.user_id;

        // Retrieve user and customer information
        const result = await pool.query(
            `SELECT
                u.user_id,
                u.full_name,
                u.email,
                u.phone,
                u.account_status,
                r.role_name,
                c.country_of_residence
             FROM users u
             JOIN roles r ON u.role_id = r.role_id
             LEFT JOIN customers c ON u.user_id = c.user_id
             WHERE u.user_id = $1`,
            [userId]
        );

        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "User profile not found."
            });
        }

        res.status(200).json({
            user: result.rows[0]
        });

    } catch (error) {
        console.error("Get profile error:", error);

        res.status(500).json({
            message: "Unable to retrieve profile."
        });
    }
};

const getAllUsers = async (req, res) => {
    try {
        const result = await pool.query(
            `SELECT
                u.user_id,
                u.full_name,
                u.email,
                u.phone,
                u.account_status,
                u.created_at,
                r.role_name
            FROM users u
            JOIN roles r ON u.role_id = r.role_id
            ORDER BY u.user_id ASC`
        );

        res.status(200).json({
            count: result.rows.length,
            users: result.rows
        });

    } catch (error) {
        console.error("Get all users error:", error);

        res.status(500).json({
            message: "Unable to retrieve users."
        });
    }
};

const getUserById = async (req, res) => {
    try {
        const userId = req.params.id;

        // Check whether the ID is a valid positive integer
        if (!Number.isInteger(Number(userId)) || Number(userId) <= 0) {
            return res.status(400).json({
                message: "Invalid user ID."
            });
        }

        const result = await pool.query(
            `SELECT
                u.user_id,
                u.full_name,
                u.email,
                u.phone,
                u.account_status,
                u.created_at,
                r.role_name
            FROM users u
            JOIN roles r ON u.role_id = r.role_id
            WHERE u.user_id = $1`,
            [userId]
        );

        // Check whether the user exists
        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "User not found."
            });
        }

        res.status(200).json({
            user: result.rows[0]
        });

    } catch (error) {
        console.error("Get user by ID error:", error);

        res.status(500).json({
            message: "Unable to retrieve user."
        });
    }
};

const updateUserStatus = async (req, res) => {
    try {
        const userId = req.params.id;
        const { account_status } = req.body;

        // Validate user ID
        if (!Number.isInteger(Number(userId)) || Number(userId) <= 0) {
            return res.status(400).json({
                message: "Invalid user ID."
            });
        }

        // Validate account status
        const allowedStatuses = ["active", "inactive", "suspended"];

        if (!allowedStatuses.includes(account_status)) {
            return res.status(400).json({
                message: "Invalid account status. Allowed values: active, inactive, suspended."
            });
        }

        // Check whether the user exists
        const userCheck = await pool.query(
            "SELECT user_id FROM users WHERE user_id = $1",
            [userId]
        );

        if (userCheck.rows.length === 0) {
            return res.status(404).json({
                message: "User not found."
            });
        }

        // Update account status
        const result = await pool.query(
            `UPDATE users
             SET account_status = $1
             WHERE user_id = $2
             RETURNING user_id, full_name, email, account_status`,
            [account_status, userId]
        );

        res.status(200).json({
            message: "User account status updated successfully.",
            user: result.rows[0]
        });

    } catch (error) {
        console.error("Update user status error:", error);

        res.status(500).json({
            message: "Unable to update user account status."
        });
    }
};

const updateUserRole = async (req, res) => {
    try {
        const userId = req.params.id;
        const { role_id } = req.body;

        // Validate user ID
        if (!Number.isInteger(Number(userId)) || Number(userId) <= 0) {
            return res.status(400).json({
                message: "Invalid user ID."
            });
        }

        // Validate role ID
        if (!Number.isInteger(Number(role_id)) || Number(role_id) <= 0) {
            return res.status(400).json({
                message: "Invalid role ID."
            });
        }

        // Check whether the requested role exists
        const roleCheck = await pool.query(
            "SELECT role_id, role_name FROM roles WHERE role_id = $1",
            [role_id]
        );

        if (roleCheck.rows.length === 0) {
            return res.status(404).json({
                message: "Role not found."
            });
        }

        // Update user's role
        const result = await pool.query(
            `UPDATE users
             SET role_id = $1
             WHERE user_id = $2
             RETURNING user_id, full_name, email, role_id`,
            [role_id, userId]
        );

        // Check whether the user exists
        if (result.rows.length === 0) {
            return res.status(404).json({
                message: "User not found."
            });
        }

        res.status(200).json({
            message: "User role updated successfully.",
            user: {
                ...result.rows[0],
                role_name: roleCheck.rows[0].role_name
            }
        });

    } catch (error) {
        console.error("Update user role error:", error);

        res.status(500).json({
            message: "Unable to update user role."
        });
    }
};

module.exports = {
    getProfile,
    getAllUsers,
    getUserById,
    updateUserStatus,
    updateUserRole
};