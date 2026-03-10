const express = require("express");
const cors = require("cors");
const path = require("path");

// ── Route imports ──────────────────────────────────────────
const authRoutes = require("./routes/auth");
const coursesRoutes = require("./routes/courses");
const enrollmentsRoutes = require("./routes/enrollments");
const studentsRoutes = require("./routes/students");
const paymentsRoutes = require("./routes/payments");

const app = express();
const PORT = process.env.PORT || 3000;

// ── Middleware ─────────────────────────────────────────────
app.use(cors());
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// Request logger
app.use((req, res, next) => {
  const time = new Date().toISOString();
  console.log(`[${time}] ${req.method} ${req.path}`);
  next();
});

// ── API Routes ─────────────────────────────────────────────
app.use("/api/auth", authRoutes);
app.use("/api/courses", coursesRoutes);
app.use("/api/enrollments", enrollmentsRoutes);
app.use("/api/students", studentsRoutes);
app.use("/api/payments", paymentsRoutes);

// ── Health check ───────────────────────────────────────────
app.get("/", (req, res) => {
  res.json({
    success: true,
    message: "🎓 University Course Registration API",
    version: "1.0.0",
    endpoints: {
      auth: "/api/auth",
      courses: "/api/courses",
      enrollments: "/api/enrollments",
      students: "/api/students",
      payments: "/api/payments",
    },
  });
});

// ── 404 handler ────────────────────────────────────────────
app.use((req, res) => {
  res.status(404).json({ success: false, message: `المسار ${req.path} غير موجود.` });
});

// ── Global error handler ───────────────────────────────────
app.use((err, req, res, next) => {
  console.error("[Server] Unhandled error:", err);
  res.status(500).json({ success: false, message: "خطأ داخلي غير متوقع في الخادم." });
});

// ── Start server ───────────────────────────────────────────
app.listen(PORT, () => {
  console.log(`\n🎓 University Backend running at http://localhost:${PORT}`);
  console.log(`📁 Data stored in: ${path.join(__dirname, "data")}/`);
  console.log(`\n📌 Default credentials (password: "password" for all):`);
  console.log(`   Admin  → admin@univ.dz`);
  console.log(`   Student → ahmed@univ.dz / fatima@univ.dz / youssef@univ.dz\n`);
});

module.exports = app;
