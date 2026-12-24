const express = require("express");

const router = express.Router();

const ROLES = require("../constants/roles");

const packageController = require("../controllers/packageController");

const authenticateUser = require("../middleware/authMiddleware");
const authorizeRoles = require("../middleware/roleMiddleware");

// Public routes
router.get("/", packageController.getAllPackages);
router.get("/:id", packageController.getPackageById);

// Admin-only routes
router.post(
    "/",
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    packageController.createPackage
);

router.put(
    "/:id",
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    packageController.updatePackage
);

router.delete(
    "/:id",
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    packageController.deletePackage
);

module.exports = router;