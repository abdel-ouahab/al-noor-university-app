const jwt = require("jsonwebtoken");

const JWT_SECRET = process.env.JWT_SECRET || "university_secret_key_2025";

/**
 * Middleware: verify JWT token from Authorization header.
 * Attaches decoded user payload to req.user.
 */
function authenticate(req, res, next) {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res.status(401).json({ success: false, message: "لم يتم توفير التوكن. يرجى تسجيل الدخول." });
  }

  const token = authHeader.split(" ")[1];

  try {
    const decoded = jwt.verify(token, JWT_SECRET);
    req.user = decoded;
    next();
  } catch (err) {
    return res.status(401).json({ success: false, message: "التوكن غير صالح أو منتهي الصلاحية." });
  }
}

/**
 * Middleware: only allow admin role.
 */
function adminOnly(req, res, next) {
  if (req.user?.role !== "admin") {
    return res.status(403).json({ success: false, message: "هذه العملية مخصصة للإدارة فقط." });
  }
  next();
}

/**
 * Middleware: allow admin OR the student themselves.
 */
function selfOrAdmin(req, res, next) {
  const { role, id } = req.user;
  const targetId = req.params.studentId || req.params.id;

  if (role === "admin" || id === targetId) {
    return next();
  }

  return res.status(403).json({ success: false, message: "غير مصرح لك بهذه العملية." });
}

module.exports = { authenticate, adminOnly, selfOrAdmin, JWT_SECRET };
