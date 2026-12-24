
const authorizeRoles = (...allowedRoles) => {
    return (req, res, next) => {

        // Check whether the user has been authenticated
        if (!req.user) {
            return res.status(401).json({
                message: "Authentication required."
            });
        }

        // Check whether user's role is allowed
        if (!allowedRoles.includes(req.user.role_id)) {
            return res.status(403).json({
                message: "You do not have permission to access this resource."
            });
        }

        // User has the required role
        next();
    };
};

module.exports = authorizeRoles;
