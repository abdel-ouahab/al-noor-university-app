const express = require("express");
const { readDB, writeDB } = require("../middleware/db");
const { authenticate, adminOnly } = require("../middleware/auth");

const router = express.Router();

// ─────────────────────────────────────────────────────────────
// GET /api/students  - admin: list all students
// ─────────────────────────────────────────────────────────────
router.get("/", authenticate, adminOnly, (req, res) => {
  try {
    const users = readDB("users");
    const enrollments = readDB("enrollments");
    const payments = readDB("payments");
    const courses = readDB("courses");

    const students = users
      .filter((u) => u.role === "student")
      .map((student) => {
        const studentEnrollments = enrollments.filter((e) => e.studentId === student.id);

        const enrolledCourses = studentEnrollments.map((e) => {
          const course = courses.find((c) => c.id === e.courseId);
          return course || null;
        }).filter(Boolean);

        const totalFees = enrolledCourses.reduce((sum, c) => sum + c.price, 0);

        const studentPayments = payments.filter((p) => p.studentId === student.id);
        const totalPaid = studentPayments.reduce((sum, p) => sum + p.amount, 0);

        return {
          id: student.id,
          name: student.name,
          email: student.email,
          createdAt: student.createdAt,
          enrolledCoursesCount: enrolledCourses.length,
          totalFees,
          totalPaid,
          remaining: totalFees - totalPaid,
        };
      });

    return res.json({ success: true, data: students });
  } catch (err) {
    console.error("[Students] GET / error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب قائمة الطلبة." });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/students/:id  - get student detail with courses
// ─────────────────────────────────────────────────────────────
router.get("/:id", authenticate, (req, res) => {
  try {
    // Students can only view themselves; admins can view all
    if (req.user.role !== "admin" && req.user.id !== req.params.id) {
      return res.status(403).json({ success: false, message: "غير مصرح." });
    }

    const users = readDB("users");
    const student = users.find((u) => u.id === req.params.id && u.role === "student");

    if (!student) {
      return res.status(404).json({ success: false, message: "الطالب غير موجود." });
    }

    const enrollments = readDB("enrollments");
    const courses = readDB("courses");
    const payments = readDB("payments");

    const studentEnrollments = enrollments.filter((e) => e.studentId === student.id);
    const enrolledCourses = studentEnrollments.map((e) => {
      const course = courses.find((c) => c.id === e.courseId);
      return { enrollmentId: e.id, enrolledAt: e.enrolledAt, ...course };
    });

    const totalFees = enrolledCourses.reduce((sum, c) => sum + (c.price || 0), 0);
    const studentPayments = payments.filter((p) => p.studentId === student.id);
    const totalPaid = studentPayments.reduce((sum, p) => sum + p.amount, 0);

    return res.json({
      success: true,
      data: {
        id: student.id,
        name: student.name,
        email: student.email,
        createdAt: student.createdAt,
        courses: enrolledCourses,
        payments: studentPayments,
        summary: {
          totalCourses: enrolledCourses.length,
          totalFees,
          totalPaid,
          remaining: totalFees - totalPaid,
        },
      },
    });
  } catch (err) {
    console.error("[Students] GET /:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب بيانات الطالب." });
  }
});

// ─────────────────────────────────────────────────────────────
// DELETE /api/students/:id  - admin removes a student
// ─────────────────────────────────────────────────────────────
router.delete("/:id", authenticate, adminOnly, (req, res) => {
  try {
    const users = readDB("users");
    const index = users.findIndex((u) => u.id === req.params.id && u.role === "student");

    if (index === -1) {
      return res.status(404).json({ success: false, message: "الطالب غير موجود." });
    }

    const deletedStudent = users.splice(index, 1)[0];
    writeDB("users", users);

    // Clean up enrollments and payments
    const enrollments = readDB("enrollments");
    writeDB("enrollments", enrollments.filter((e) => e.studentId !== req.params.id));

    const payments = readDB("payments");
    writeDB("payments", payments.filter((p) => p.studentId !== req.params.id));

    return res.json({ success: true, message: `تم حذف الطالب "${deletedStudent.name}" بنجاح.` });
  } catch (err) {
    console.error("[Students] DELETE /:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في حذف الطالب." });
  }
});

module.exports = router;
