const express = require("express");
const { readDB, writeDB } = require("../middleware/db");
const { authenticate, adminOnly } = require("../middleware/auth");

const router = express.Router();

// ─────────────────────────────────────────────────────────────
// GET /api/courses  - list all courses (authenticated)
// ─────────────────────────────────────────────────────────────
router.get("/", authenticate, (req, res) => {
  try {
    const courses = readDB("courses");
    const enrollments = readDB("enrollments");

    // Attach enrollment count to each course
    const coursesWithStats = courses.map((course) => ({
      ...course,
      enrolledCount: enrollments.filter((e) => e.courseId === course.id).length,
    }));

    return res.json({ success: true, data: coursesWithStats });
  } catch (err) {
    console.error("[Courses] GET / error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب قائمة الدروس." });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/courses/:id  - get single course
// ─────────────────────────────────────────────────────────────
router.get("/:id", authenticate, (req, res) => {
  try {
    const courses = readDB("courses");
    const course = courses.find((c) => c.id === req.params.id);

    if (!course) {
      return res.status(404).json({ success: false, message: "الدرس غير موجود." });
    }

    const enrollments = readDB("enrollments");
    const courseEnrollments = enrollments.filter((e) => e.courseId === course.id);

    return res.json({
      success: true,
      data: { ...course, enrolledCount: courseEnrollments.length },
    });
  } catch (err) {
    console.error("[Courses] GET /:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب بيانات الدرس." });
  }
});

// ─────────────────────────────────────────────────────────────
// POST /api/courses  - create new course (admin only)
// Body: { id, name, startDate, endDate, price }
// ─────────────────────────────────────────────────────────────
router.post("/", authenticate, adminOnly, (req, res) => {
  try {
    const { id, name, startDate, endDate, price } = req.body;

    // Validation
    if (!id || !name || !startDate || !endDate || price === undefined) {
      return res.status(400).json({
        success: false,
        message: "يرجى ملء جميع الحقول: id, name, startDate, endDate, price.",
      });
    }

    if (isNaN(Number(price)) || Number(price) < 0) {
      return res.status(400).json({ success: false, message: "السعر يجب أن يكون رقماً موجباً." });
    }

    if (new Date(startDate) >= new Date(endDate)) {
      return res.status(400).json({ success: false, message: "تاريخ البداية يجب أن يكون قبل تاريخ النهاية." });
    }

    const courses = readDB("courses");

    // Check unique ID
    if (courses.find((c) => c.id === id)) {
      return res.status(409).json({ success: false, message: `رقم الدرس "${id}" موجود مسبقاً.` });
    }

    const newCourse = {
      id,
      name,
      startDate,
      endDate,
      price: Number(price),
      createdAt: new Date().toISOString(),
    };

    courses.push(newCourse);
    writeDB("courses", courses);

    return res.status(201).json({ success: true, message: "تم إضافة الدرس بنجاح.", data: newCourse });
  } catch (err) {
    console.error("[Courses] POST / error:", err);
    return res.status(500).json({ success: false, message: "خطأ في إضافة الدرس." });
  }
});

// ─────────────────────────────────────────────────────────────
// PUT /api/courses/:id  - update course (admin only)
// Body: any subset of { name, startDate, endDate, price }
// ─────────────────────────────────────────────────────────────
router.put("/:id", authenticate, adminOnly, (req, res) => {
  try {
    const courses = readDB("courses");
    const index = courses.findIndex((c) => c.id === req.params.id);

    if (index === -1) {
      return res.status(404).json({ success: false, message: "الدرس غير موجود." });
    }

    const { name, startDate, endDate, price } = req.body;

    // Validate price if provided
    if (price !== undefined && (isNaN(Number(price)) || Number(price) < 0)) {
      return res.status(400).json({ success: false, message: "السعر يجب أن يكون رقماً موجباً." });
    }

    // Validate dates if both provided
    const newStart = startDate || courses[index].startDate;
    const newEnd = endDate || courses[index].endDate;
    if (new Date(newStart) >= new Date(newEnd)) {
      return res.status(400).json({ success: false, message: "تاريخ البداية يجب أن يكون قبل تاريخ النهاية." });
    }

    courses[index] = {
      ...courses[index],
      ...(name !== undefined && { name }),
      ...(startDate !== undefined && { startDate }),
      ...(endDate !== undefined && { endDate }),
      ...(price !== undefined && { price: Number(price) }),
      updatedAt: new Date().toISOString(),
    };

    writeDB("courses", courses);

    return res.json({ success: true, message: "تم تحديث الدرس بنجاح.", data: courses[index] });
  } catch (err) {
    console.error("[Courses] PUT /:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في تحديث الدرس." });
  }
});

// ─────────────────────────────────────────────────────────────
// DELETE /api/courses/:id  - delete course (admin only)
// ─────────────────────────────────────────────────────────────
router.delete("/:id", authenticate, adminOnly, (req, res) => {
  try {
    const courses = readDB("courses");
    const index = courses.findIndex((c) => c.id === req.params.id);

    if (index === -1) {
      return res.status(404).json({ success: false, message: "الدرس غير موجود." });
    }

    // Also remove all related enrollments
    const enrollments = readDB("enrollments");
    const filteredEnrollments = enrollments.filter((e) => e.courseId !== req.params.id);
    writeDB("enrollments", filteredEnrollments);

    const deletedCourse = courses.splice(index, 1)[0];
    writeDB("courses", courses);

    return res.json({
      success: true,
      message: `تم حذف الدرس "${deletedCourse.name}" وجميع تسجيلاته.`,
    });
  } catch (err) {
    console.error("[Courses] DELETE /:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في حذف الدرس." });
  }
});

module.exports = router;
