const express = require("express");
const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const { v4: uuidv4 } = require("uuid");
const { readDB, writeDB } = require("../middleware/db");
const { JWT_SECRET, authenticate } = require("../middleware/auth");

const router = express.Router();

// ─────────────────────────────────────────────────────────────
// POST /api/auth/login
// Body: { email, password }
// ─────────────────────────────────────────────────────────────
router.post("/login", async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({ success: false, message: "يرجى إدخال الإيميل وكلمة السر." });
    }

    const users = readDB("users");
    const user = users.find((u) => u.email.toLowerCase() === email.toLowerCase());

    if (!user) {
      return res.status(401).json({ success: false, message: "الإيميل أو كلمة السر غير صحيحة." });
    }

    const isMatch = await bcrypt.compare(password, user.password);
    if (!isMatch) {
      return res.status(401).json({ success: false, message: "الإيميل أو كلمة السر غير صحيحة." });
    }

    const token = jwt.sign(
      { id: user.id, name: user.name, email: user.email, role: user.role },
      JWT_SECRET,
      { expiresIn: "7d" }
    );

    return res.json({
      success: true,
      message: "تم تسجيل الدخول بنجاح.",
      token,
      user: {
        id: user.id,
        name: user.name,
        email: user.email,
        role: user.role,
      },
    });
  } catch (err) {
    console.error("[Auth] Login error:", err);
    return res.status(500).json({ success: false, message: "خطأ داخلي في الخادم." });
  }
});

// ─────────────────────────────────────────────────────────────
// POST /api/auth/register  (Admin only - to add new students)
// Body: { name, email, password, role }
// ─────────────────────────────────────────────────────────────
router.post("/register", authenticate, async (req, res) => {
  try {
    // Only admin can create accounts
    if (req.user.role !== "admin") {
      return res.status(403).json({ success: false, message: "إنشاء الحسابات مخصص للإدارة فقط." });
    }

    const { name, email, password, role = "student" } = req.body;

    if (!name || !email || !password) {
      return res.status(400).json({ success: false, message: "يرجى ملء جميع الحقول المطلوبة." });
    }

    if (!["student", "admin"].includes(role)) {
      return res.status(400).json({ success: false, message: "الدور يجب أن يكون student أو admin." });
    }

    const users = readDB("users");

    const exists = users.find((u) => u.email.toLowerCase() === email.toLowerCase());
    if (exists) {
      return res.status(409).json({ success: false, message: "هذا الإيميل مسجل مسبقاً." });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const newUser = {
      id: `${role}-${uuidv4().slice(0, 8)}`,
      name,
      email,
      password: hashedPassword,
      role,
      createdAt: new Date().toISOString(),
    };

    users.push(newUser);
    writeDB("users", users);

    return res.status(201).json({
      success: true,
      message: "تم إنشاء الحساب بنجاح.",
      user: { id: newUser.id, name: newUser.name, email: newUser.email, role: newUser.role },
    });
  } catch (err) {
    console.error("[Auth] Register error:", err);
    return res.status(500).json({ success: false, message: "خطأ داخلي في الخادم." });
  }
});

// ─────────────────────────────────────────────────────────────
// GET /api/auth/me  - get current logged-in user info
// ─────────────────────────────────────────────────────────────
router.get("/me", authenticate, (req, res) => {
  const users = readDB("users");
  const user = users.find((u) => u.id === req.user.id);
  if (!user) return res.status(404).json({ success: false, message: "المستخدم غير موجود." });

  return res.json({
    success: true,
    user: { id: user.id, name: user.name, email: user.email, role: user.role, createdAt: user.createdAt },
  });
});

// ─────────────────────────────────────────────────────────────
// PUT /api/auth/profile  - update own name and/or password
// Body: { name?, currentPassword?, newPassword? }
// ─────────────────────────────────────────────────────────────
router.put("/profile", authenticate, async (req, res) => {
  try {
    const { name, currentPassword, newPassword } = req.body;

    const users = readDB("users");
    const idx = users.findIndex((u) => u.id === req.user.id);
    if (idx === -1) return res.status(404).json({ success: false, message: "المستخدم غير موجود." });

    const user = users[idx];

    // Update name if provided
    if (name && name.trim()) {
      user.name = name.trim();
    }

    // Update password if provided
    if (newPassword) {
      if (!currentPassword) {
        return res.status(400).json({ success: false, message: "يرجى إدخال كلمة السر الحالية." });
      }
      const isMatch = await bcrypt.compare(currentPassword, user.password);
      if (!isMatch) {
        return res.status(401).json({ success: false, message: "كلمة السر الحالية غير صحيحة." });
      }
      if (newPassword.length < 6) {
        return res.status(400).json({ success: false, message: "كلمة السر الجديدة يجب أن تكون 6 أحرف على الأقل." });
      }
      user.password = await bcrypt.hash(newPassword, 10);
    }

    users[idx] = user;
    writeDB("users", users);

    return res.json({
      success: true,
      message: "تم تحديث البيانات بنجاح.",
      user: { id: user.id, name: user.name, email: user.email, role: user.role },
    });
  } catch (err) {
    console.error("[Auth] Update profile error:", err);
    return res.status(500).json({ success: false, message: "خطأ داخلي في الخادم." });
  }
});

module.exports = router;
