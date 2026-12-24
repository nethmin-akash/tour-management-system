
const jwt = require("jsonwebtoken");
const pool = require("../config/db");

const authenticateUser = async (req, res, next) => {
    try {
        // Get token from Authorization header
        const authHeader = req.headers.authorization;

        if (!authHeader || !authHeader.startsWith("Bearer ")) {
            return res.status(401).json({
                message: "Authentication token is required."
            });
        }

        const token = authHeader.split(" ")[1];

        // Verify token
        const decoded = jwt.verify(
            token,
            process.env.JWT_SECRET
        );

        // Retrieve current user from database
        const result = await pool.query(
            `SELECT user_id, role_id, full_name, email, account_status
             FROM users
             WHERE user_id = $1`,
            [decoded.user_id]
        );

        if (result.rows.length === 0) {
            return res.status(401).json({
                message: "User account not found."
            });
        }

        const user = result.rows[0];

        if (user.account_status !== "active") {
            return res.status(403).json({
                message: "Your account is not active."
            });
        }

        // Attach user information to request
        req.user = user;

        next();

    } catch (error) {
        if (error.name === "JsonWebTokenError" ||
            error.name === "TokenExpiredError") {
            return res.status(401).json({
                message: "Invalid or expired token."
            });
        }

        console.error("Authentication error:", error);

        return res.status(500).json({
            message: "Authentication failed."
        });
    }
};

module.exports = authenticateUser;
