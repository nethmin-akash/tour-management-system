const pool = require("../config/db");
const bcrypt = require("bcryptjs");

const jwt = require("jsonwebtoken");

const registerCustomer = async (req, res) => {
    const { full_name, email, phone, password, country_of_residence } = req.body;

    // Validate required fields
    if (!full_name || !email || !password) {
        return res.status(400).json({
            message: "Full name, email and password are required."
        });
    }

    const client = await pool.connect();

    try {
        // Check whether email already exists
        const existingUser = await client.query(
            "SELECT user_id FROM users WHERE email = $1",
            [email]
        );

        if (existingUser.rows.length > 0) {
            return res.status(409).json({
                message: "An account with this email already exists."
            });
        }

        // Hash password
        const passwordHash = await bcrypt.hash(password, 12);

        // Begin transaction
        await client.query("BEGIN");

        // Create user account
        const userResult = await client.query(
            `INSERT INTO users
                (role_id, full_name, email, password_hash, phone)
             VALUES ($1, $2, $3, $4, $5)
             RETURNING user_id, full_name, email`,
            [1, full_name, email, passwordHash, phone || null]
        );

        const user = userResult.rows[0];

        // Create customer profile
        await client.query(
            `INSERT INTO customers (user_id, country_of_residence)
             VALUES ($1, $2)`,
            [user.user_id, country_of_residence || null]
        );

        await client.query("COMMIT");

        res.status(201).json({
            message: "Customer registered successfully.",
            user
        });

    } catch (error) {
        await client.query("ROLLBACK");

        console.error("Registration error:", error);

        res.status(500).json({
            message: "An error occurred during registration."
        });

    } finally {
        client.release();
    }
};

const loginUser = async (req, res) => {
    const { email, password } = req.body;

    // Validate input
    if (!email || !password) {
        return res.status(400).json({
            message: "Email and password are required."
        });
    }

    try {
        // Find user by email
        const result = await pool.query(
            `SELECT user_id, role_id, full_name, email,
                    password_hash, account_status
             FROM users
             WHERE email = $1`,
            [email]
        );

        if (result.rows.length === 0) {
            return res.status(401).json({
                message: "Invalid email or password."
            });
        }

        const user = result.rows[0];

        // Check account status
        if (user.account_status !== "active") {
            return res.status(403).json({
                message: "Your account is not active."
            });
        }

        // Verify password
        const passwordMatch = await bcrypt.compare(
            password,
            user.password_hash
        );

        if (!passwordMatch) {
            return res.status(401).json({
                message: "Invalid email or password."
            });
        }

        // Generate JWT
        const token = jwt.sign(
            {
                user_id: user.user_id,
                role_id: user.role_id
            },
            process.env.JWT_SECRET,
            {
                expiresIn: process.env.JWT_EXPIRES_IN || "1d"
            }
        );

        res.status(200).json({
            message: "Login successful.",
            token,
            user: {
                user_id: user.user_id,
                full_name: user.full_name,
                email: user.email,
                role_id: user.role_id
            }
        });

    } catch (error) {
        console.error("Login error:", error);

        res.status(500).json({
            message: "An error occurred during login."
        });
    }
};

module.exports = { 
    registerCustomer,
    loginUser
 };