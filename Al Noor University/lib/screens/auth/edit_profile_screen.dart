import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class EditProfileScreen extends StatefulWidget {
  final String currentName;

  const EditProfileScreen({super.key, required this.currentName});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();

  late final TextEditingController _nameCtrl;
  final _currentPassCtrl = TextEditingController();
  final _newPassCtrl = TextEditingController();
  final _confirmPassCtrl = TextEditingController();

  bool _loading = false;
  bool _showCurrentPass = false;
  bool _showNewPass = false;
  bool _showConfirmPass = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.currentName);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _currentPassCtrl.dispose();
    _newPassCtrl.dispose();
    _confirmPassCtrl.dispose();
    super.dispose();
  }

  // Determine whether the user is trying to change their password
  bool get _changingPassword =>
      _currentPassCtrl.text.isNotEmpty ||
      _newPassCtrl.text.isNotEmpty ||
      _confirmPassCtrl.text.isNotEmpty;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final result = await _auth.updateProfile(
      name: _nameCtrl.text.trim(),
      currentPassword: _changingPassword ? _currentPassCtrl.text : null,
      newPassword: _changingPassword ? _newPassCtrl.text : null,
    );

    if (!mounted) return;
    setState(() => _loading = false);

    if (result['success'] == true) {
      showSnack(context, result['message'] as String);
      // Return true so dashboards know to refresh
      Navigator.pop(context, true);
    } else {
      showSnack(context, result['message'] as String, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(title: 'تعديل الملف الشخصي'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Avatar area ─────────────────────────────
                Center(
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: AppColors.gradient,
                    ),
                    child: const Icon(Icons.person, color: Colors.white, size: 48),
                  ),
                ),
                const SizedBox(height: 28),

                // ── Section: Basic Info ──────────────────────
                _sectionHeader('✏️  المعلومات الأساسية'),
                const SizedBox(height: 12),

                // Name
                TextFormField(
                  controller: _nameCtrl,
                  textDirection: TextDirection.rtl,
                  decoration: const InputDecoration(
                    labelText: 'الاسم الكامل',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'الاسم مطلوب';
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                // ── Section: Change Password ─────────────────
                _sectionHeader('🔒  تغيير كلمة السر (اختياري)'),
                const SizedBox(height: 4),
                Text(
                  'اتركها فارغة إذا لم تريد تغيير كلمة السر',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                    fontFamily: 'Cairo',
                  ),
                ),
                const SizedBox(height: 14),

                // Current password
                TextFormField(
                  controller: _currentPassCtrl,
                  obscureText: !_showCurrentPass,
                  decoration: InputDecoration(
                    labelText: 'كلمة السر الحالية',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      icon: Icon(_showCurrentPass ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _showCurrentPass = !_showCurrentPass),
                    ),
                  ),
                  validator: (v) {
                    if (_newPassCtrl.text.isNotEmpty && (v == null || v.isEmpty)) {
                      return 'أدخل كلمة السر الحالية';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // New password
                TextFormField(
                  controller: _newPassCtrl,
                  obscureText: !_showNewPass,
                  decoration: InputDecoration(
                    labelText: 'كلمة السر الجديدة',
                    prefixIcon: const Icon(Icons.lock_reset),
                    suffixIcon: IconButton(
                      icon: Icon(_showNewPass ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _showNewPass = !_showNewPass),
                    ),
                  ),
                  validator: (v) {
                    if (v != null && v.isNotEmpty && v.length < 6) {
                      return 'كلمة السر يجب أن تكون 6 أحرف على الأقل';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),

                // Confirm new password
                TextFormField(
                  controller: _confirmPassCtrl,
                  obscureText: !_showConfirmPass,
                  decoration: InputDecoration(
                    labelText: 'تأكيد كلمة السر الجديدة',
                    prefixIcon: const Icon(Icons.lock_reset),
                    suffixIcon: IconButton(
                      icon: Icon(_showConfirmPass ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _showConfirmPass = !_showConfirmPass),
                    ),
                  ),
                  validator: (v) {
                    if (_newPassCtrl.text.isNotEmpty && v != _newPassCtrl.text) {
                      return 'كلمة السر غير متطابقة';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                // ── Save button ─────────────────────────────
                PrimaryButton(
                  text: 'حفظ التغييرات',
                  icon: Icons.save_outlined,
                  loading: _loading,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        fontFamily: 'Cairo',
        color: AppColors.textDark,
      ),
    );
  }
}
