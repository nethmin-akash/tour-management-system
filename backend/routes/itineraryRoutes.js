
const express = require("express");
const router = express.Router();

const authenticateUser = require("../middleware/authMiddleware");
const authorizeRoles = require("../middleware/roleMiddleware");

const ROLES = require("../constants/roles");
const itineraryController = require("../controllers/itineraryController");

// All itinerary endpoints require authentication.
router.use(authenticateUser);

// Create initial itinerary.
router.post(
    "/",
    authorizeRoles(
        ROLES.OPERATIONS_STAFF,
        ROLES.ADMINISTRATOR
    ),
    itineraryController.createItinerary
);

// Get itinerary by its ID.
router.get(
    "/:id",
    authorizeRoles(
        ROLES.OPERATIONS_STAFF,
        ROLES.ADMINISTRATOR
    ),
    itineraryController.getItineraryById
);

// Get the latest itinerary and version history for a trip request.
router.get(
    "/trip-request/:tripRequestId",
    authorizeRoles(
        ROLES.OPERATIONS_STAFF,
        ROLES.ADMINISTRATOR
    ),
    itineraryController.getItineraryByTripRequest
);

// Create a new itinerary revision.
router.post(
    "/trip-request/:tripRequestId/revisions",
    authorizeRoles(
        ROLES.OPERATIONS_STAFF,
        ROLES.ADMINISTRATOR
    ),
    itineraryController.createItineraryRevision
);

module.exports = router;
