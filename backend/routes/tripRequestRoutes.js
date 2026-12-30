
const express = require("express");
const router = express.Router();

const authenticateUser = require("../middleware/authMiddleware");
const authorizeRoles = require("../middleware/roleMiddleware");

const ROLES = require("../constants/roles");
const tripRequestController = require("../controllers/tripRequestController");

// Customer creates a trip request
router.post(
    "/",
    authenticateUser,
    authorizeRoles(ROLES.CUSTOMER),
    tripRequestController.createTripRequest
);

module.exports = router;
 