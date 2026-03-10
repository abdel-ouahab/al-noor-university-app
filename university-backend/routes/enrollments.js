const express = require("express");
const { v4: uuidv4 } = require("uuid");
const { readDB, writeDB } = require("../middleware/db");
const { authenticate, adminOnly } = require("../middleware/auth");

const router = express.Router();

// ─────────────────────────────────────────────────────────────
// GET /api/enrollments  - admin: all enrollments with details
// ─────────────────────────────────────────────────────────────
router.get("/", authenticate, adminOnly, (req, res) => {
  try {
    const enrollments = readDB("enrollments");
    const users = readDB("users");
    const courses = readDB("courses");

    const enriched = enrollments.map((e) => {
      const student = users.find((u) => u.id === e.studentId);
      const course = courses.find((c) => c.id === e.courseId);
      return {
        ...e,
        studentName: student?.name || "غير معروف",
        studentEmail: student?.email || "",
        courseName: course?.name || "غير معروف",
        coursePrice: course?.price || 0,
      };
    });

    return res.json({ success: true, data: enriched });
  } catch (err) {
    console.error("[Enrollments] GET / error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب التسجيلات." });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/enrollments/my  - student: my own enrollments
// ─────────────────────────────────────────────────────────────
router.get("/my", authenticate, (req, res) => {
  try {
    const enrollments = readDB("enrollments");
    const courses = readDB("courses");
    const payments = readDB("payments");

    const myEnrollments = enrollments.filter((e) => e.studentId === req.user.id);

    const myCoursesDetails = myEnrollments.map((e) => {
      const course = courses.find((c) => c.id === e.courseId);
      return {
        enrollmentId: e.id,
        enrolledAt: e.enrolledAt,
        course: course || null,
      };
    });

    // Calculate total fees
    const totalFees = myCoursesDetails.reduce(
      (sum, item) => sum + (item.course?.price || 0),
      0
    );

    // Calculate total paid
    const myPayments = payments.filter((p) => p.studentId === req.user.id);
    const totalPaid = myPayments.reduce((sum, p) => sum + p.amount, 0);

    return res.json({
      success: true,
      data: {
        enrollments: myCoursesDetails,
        summary: {
          totalCourses: myCoursesDetails.length,
          totalFees,
          totalPaid,
          remaining: totalFees - totalPaid,
        },
      },
    });
  } catch (err) {
    console.error("[Enrollments] GET /my error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب دروسك." });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/enrollments/student/:studentId  - admin: specific student
// ─────────────────────────────────────────────────────────────
router.get("/student/:studentId", authenticate, adminOnly, (req, res) => {
  try {
    const enrollments = readDB("enrollments");
    const courses = readDB("courses");
    const users = readDB("users");
    const payments = readDB("payments");

    const student = users.find((u) => u.id === req.params.studentId);
    if (!student) {
      return res.status(404).json({ success: false, message: "الطالب غير موجود." });
    }

    const studentEnrollments = enrollments.filter((e) => e.studentId === req.params.studentId);

    const enrolledCourses = studentEnrollments.map((e) => {
      const course = courses.find((c) => c.id === e.courseId);
      return { enrollmentId: e.id, enrolledAt: e.enrolledAt, course };
    });

    const totalFees = enrolledCourses.reduce((sum, item) => sum + (item.course?.price || 0), 0);
    const studentPayments = payments.filter((p) => p.studentId === req.params.studentId);
    const totalPaid = studentPayments.reduce((sum, p) => sum + p.amount, 0);

    return res.json({
      success: true,
      data: {
        student: { id: student.id, name: student.name, email: student.email },
        enrollments: enrolledCourses,
        payments: studentPayments,
        summary: { totalCourses: enrolledCourses.length, totalFees, totalPaid, remaining: totalFees - totalPaid },
      },
    });
  } catch (err) {
    console.error("[Enrollments] GET /student/:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب بيانات الطالب." });
  }
});

// ─────────────────────────────────────────────────────────────
// POST /api/enrollments  - student enrolls in a course
// Body: { courseId }
// ─────────────────────────────────────────────────────────────
router.post("/", authenticate, (req, res) => {
  try {
    const { courseId } = req.body;

    if (!courseId) {
      return res.status(400).json({ success: false, message: "يرجى تحديد رقم الدرس." });
    }

    const courses = readDB("courses");
    const course = courses.find((c) => c.id === courseId);
    if (!course) {
      return res.status(404).json({ success: false, message: "الدرس غير موجود." });
    }

    const enrollments = readDB("enrollments");
    const alreadyEnrolled = enrollments.find(
      (e) => e.studentId === req.user.id && e.courseId === courseId
    );
    if (alreadyEnrolled) {
      return res.status(409).json({ success: false, message: "أنت مسجل في هذا الدرس مسبقاً." });
    }

    const newEnrollment = {
      id: `enroll-${uuidv4().slice(0, 8)}`,
      studentId: req.user.id,
      courseId,
      enrolledAt: new Date().toISOString(),
    };

    enrollments.push(newEnrollment);
    writeDB("enrollments", enrollments);

    return res.status(201).json({
      success: true,
      message: `تم التسجيل في درس "${course.name}" بنجاح.`,
      data: { ...newEnrollment, course },
    });
  } catch (err) {
    console.error("[Enrollments] POST / error:", err);
    return res.status(500).json({ success: false, message: "خطأ في التسجيل." });
  }
});

// ─────────────────────────────────────────────────────────────
// DELETE /api/enrollments/:enrollmentId  - cancel enrollment
// Student can cancel their own; admin can cancel any
// ─────────────────────────────────────────────────────────────
router.delete("/:enrollmentId", authenticate, (req, res) => {
  try {
    const enrollments = readDB("enrollments");
    const index = enrollments.findIndex((e) => e.id === req.params.enrollmentId);

    if (index === -1) {
      return res.status(404).json({ success: false, message: "التسجيل غير موجود." });
    }

    const enrollment = enrollments[index];

    // Only the student themselves or admin can cancel
    if (req.user.role !== "admin" && enrollment.studentId !== req.user.id) {
      return res.status(403).json({ success: false, message: "غير مصرح لك بإلغاء هذا التسجيل." });
    }

    enrollments.splice(index, 1);
    writeDB("enrollments", enrollments);

    return res.json({ success: true, message: "تم إلغاء التسجيل بنجاح." });
  } catch (err) {
    console.error("[Enrollments] DELETE /:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في إلغاء التسجيل." });
  }
});

module.exports = router;
