
const express = require("express");
const router = express.Router();

const authenticateUser = require("../middleware/authMiddleware");
const authorizeRoles = require("../middleware/roleMiddleware");

const ROLES = require("../constants/roles");
const tripRequestController = require("../controllers/tripRequestController");


router.post(
    "/",
    authenticateUser,
    authorizeRoles(ROLES.CUSTOMER),
    tripRequestController.createTripRequest
);

router.get(
    "/my-requests",
    authenticateUser,
    authorizeRoles(ROLES.CUSTOMER),
    tripRequestController.getMyTripRequests
);

router.get(
    "/",
    authenticateUser,
    authorizeRoles(
        ROLES.OPERATIONS_STAFF,
        ROLES.ADMINISTRATOR
    ),
    tripRequestController.getAllTripRequests
);

router.patch(
    "/:id/status",
    authenticateUser,
    authorizeRoles(
        ROLES.OPERATIONS_STAFF,
        ROLES.ADMINISTRATOR
    ),
    tripRequestController.updateTripRequestStatus
);

module.exports = router;
 