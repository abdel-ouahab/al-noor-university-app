const express = require("express");
const { v4: uuidv4 } = require("uuid");
const { readDB, writeDB } = require("../middleware/db");
const { authenticate, adminOnly } = require("../middleware/auth");

const router = express.Router();

// ─────────────────────────────────────────────────────────────
// GET /api/payments  - admin: all payments
// ─────────────────────────────────────────────────────────────
router.get("/", authenticate, adminOnly, (req, res) => {
  try {
    const payments = readDB("payments");
    const users = readDB("users");

    const enriched = payments.map((p) => {
      const student = users.find((u) => u.id === p.studentId);
      return { ...p, studentName: student?.name || "غير معروف", studentEmail: student?.email || "" };
    });

    return res.json({ success: true, data: enriched });
  } catch (err) {
    console.error("[Payments] GET / error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب الدفعيات." });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/payments/student/:studentId  - payments for a student
// ─────────────────────────────────────────────────────────────
router.get("/student/:studentId", authenticate, (req, res) => {
  try {
    // Students can only see their own; admins see all
    if (req.user.role !== "admin" && req.user.id !== req.params.studentId) {
      return res.status(403).json({ success: false, message: "غير مصرح." });
    }

    const payments = readDB("payments");
    const studentPayments = payments.filter((p) => p.studentId === req.params.studentId);

    const totalPaid = studentPayments.reduce((sum, p) => sum + p.amount, 0);

    return res.json({ success: true, data: { payments: studentPayments, totalPaid } });
  } catch (err) {
    console.error("[Payments] GET /student/:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في جلب دفعيات الطالب." });
  }
});

// ─────────────────────────────────────────────────────────────
// POST /api/payments  - admin records a payment for a student
// Body: { studentId, amount, note }
// ─────────────────────────────────────────────────────────────
router.post("/", authenticate, adminOnly, (req, res) => {
  try {
    const { studentId, amount, note = "" } = req.body;

    if (!studentId || amount === undefined) {
      return res.status(400).json({ success: false, message: "يرجى تحديد الطالب والمبلغ." });
    }

    if (isNaN(Number(amount)) || Number(amount) <= 0) {
      return res.status(400).json({ success: false, message: "المبلغ يجب أن يكون رقماً موجباً أكبر من صفر." });
    }

    // Verify student exists
    const users = readDB("users");
    const student = users.find((u) => u.id === studentId && u.role === "student");
    if (!student) {
      return res.status(404).json({ success: false, message: "الطالب غير موجود." });
    }

    // Verify student has enrollments (has fees to pay)
    const enrollments = readDB("enrollments");
    const studentEnrollments = enrollments.filter((e) => e.studentId === studentId);
    if (studentEnrollments.length === 0) {
      return res.status(400).json({ success: false, message: "هذا الطالب غير مسجل في أي درس." });
    }

    // Calculate remaining balance
    const courses = readDB("courses");
    const totalFees = studentEnrollments.reduce((sum, e) => {
      const course = courses.find((c) => c.id === e.courseId);
      return sum + (course?.price || 0);
    }, 0);

    const payments = readDB("payments");
    const totalPaid = payments
      .filter((p) => p.studentId === studentId)
      .reduce((sum, p) => sum + p.amount, 0);

    const remaining = totalFees - totalPaid;

    if (Number(amount) > remaining) {
      return res.status(400).json({
        success: false,
        message: `المبلغ المدخل (${amount} DA) أكبر من المبلغ المتبقي (${remaining} DA).`,
      });
    }

    const newPayment = {
      id: `pay-${uuidv4().slice(0, 8)}`,
      studentId,
      amount: Number(amount),
      note,
      paidAt: new Date().toISOString(),
      recordedBy: req.user.id,
    };

    payments.push(newPayment);
    writeDB("payments", payments);

    const newTotalPaid = totalPaid + Number(amount);
    const newRemaining = totalFees - newTotalPaid;

    return res.status(201).json({
      success: true,
      message: `تم تسجيل دفعة ${Number(amount).toLocaleString()} DA للطالب ${student.name}.`,
      data: {
        payment: newPayment,
        updatedSummary: {
          totalFees,
          totalPaid: newTotalPaid,
          remaining: newRemaining,
          fullyPaid: newRemaining === 0,
        },
      },
    });
  } catch (err) {
    console.error("[Payments] POST / error:", err);
    return res.status(500).json({ success: false, message: "خطأ في تسجيل الدفعة." });
  }
});

// ─────────────────────────────────────────────────────────────
// DELETE /api/payments/:id  - admin removes a payment record
// ─────────────────────────────────────────────────────────────
router.delete("/:id", authenticate, adminOnly, (req, res) => {
  try {
    const payments = readDB("payments");
    const index = payments.findIndex((p) => p.id === req.params.id);

    if (index === -1) {
      return res.status(404).json({ success: false, message: "الدفعة غير موجودة." });
    }

    payments.splice(index, 1);
    writeDB("payments", payments);

    return res.json({ success: true, message: "تم حذف سجل الدفعة بنجاح." });
  } catch (err) {
    console.error("[Payments] DELETE /:id error:", err);
    return res.status(500).json({ success: false, message: "خطأ في حذف الدفعة." });
  }
});

module.exports = router;
