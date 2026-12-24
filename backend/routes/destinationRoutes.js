const express = require("express");

const router = express.Router();

const ROLES = require("../constants/roles");

const destinationController = require("../controllers/destinationController");


const authenticateUser = require("../middleware/authMiddleware");
const authorizeRoles = require("../middleware/roleMiddleware");


router.get("/", destinationController.getAllDestinations);
router.get("/:id", destinationController.getDestinationById);


router.post("/", 
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    destinationController.createDestination)
    ;

router.put("/:id", 
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    destinationController.updateDestination)
    ;

router.delete("/:id", 
    authenticateUser,
    authorizeRoles(ROLES.ADMINISTRATOR),
    destinationController.deleteDestination)
    ;


module.exports = router;