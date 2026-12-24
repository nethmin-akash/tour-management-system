const express = require("express");
const router = express.Router();

const ROLES = require("../constants/roles");

const authenticateUser = require("../middleware/authMiddleware");
const authorizeRoles = require("../middleware/roleMiddleware");
const userController = require("../controllers/userController");

// Protected profile endpoint
router.get(
    "/profile",
    authenticateUser,
    userController.getProfile
);

//admin routes
router.get(
    "/",
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    userController.getAllUsers
);

// Get a specific user (Admin only)
router.get(
    "/:id",
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    userController.getUserById
);

// Update user account status (Admin only)
router.patch(
    "/:id/status",
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    userController.updateUserStatus
);

// Update user role (Admin only)
router.patch(
    "/:id/role",
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    userController.updateUserRole
);

module.exports = router;