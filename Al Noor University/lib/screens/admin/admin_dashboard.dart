import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import '../../services/data_services.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import '../auth/login_screen.dart';
import 'admin_courses.dart';
import 'admin_students.dart';
import 'admin_payments.dart';
import 'admin_add_student.dart';
import '../auth/edit_profile_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _auth = AuthService();
  final _studentsService = StudentsService();
  final _coursesService = CoursesService();
  final _paymentsService = PaymentsService();

  String _adminName = '';
  int _studentsCount = 0;
  int _coursesCount = 0;
  double _totalRevenue = 0;
  int _pendingCount = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final user = await _auth.getSavedUser();
    final students = await _studentsService.getStudents();
    final courses = await _coursesService.getCourses();
    final payments = await _paymentsService.getAllPayments();

    final totalRevenue = payments.fold(0.0, (s, p) => s + p.amount);
    final pendingCount = students.where((s) => s.remaining > 0).length;

    setState(() {
      _adminName = user?.name ?? 'المدير';
      _studentsCount = students.length;
      _coursesCount = courses.length;
      _totalRevenue = totalRevenue;
      _pendingCount = pendingCount;
      _loading = false;
    });
  }

  Future<void> _logout() async {
    await _auth.logout();
    if (!mounted) return;
    Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GradientAppBar(
        title: 'لوحة الإدارة',
        showBack: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
            tooltip: 'خروج',
          ),
        ],
      ),
      body: _loading
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: _loadData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Welcome banner ────────────────────────
                    AppCard(
                      color: AppColors.primary,
                      child: Row(
                        children: [
                          const Text('👔', style: TextStyle(fontSize: 42)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'مرحباً، $_adminName',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    fontFamily: 'Cairo',
                                  ),
                                ),
                                Text(
                                  'لوحة تحكم الإدارة',
                                  style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13, fontFamily: 'Cairo'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── Stats grid ────────────────────────────
                    const Text('الإحصائيات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.2,
                      children: [
                        StatCard(icon: '📚', value: '$_coursesCount', label: 'الدروس', color: AppColors.primary),
                        StatCard(icon: '👨‍🎓', value: '$_studentsCount', label: 'الطلبة', color: AppColors.accent),
                        StatCard(
                          icon: '💰',
                          value: '${(_totalRevenue / 1000).toStringAsFixed(0)}K DA',
                          label: 'إجمالي المداخيل',
                          color: AppColors.success,
                        ),
                        StatCard(
                          icon: '⏳',
                          value: '$_pendingCount',
                          label: 'لم يدفعوا بعد',
                          color: AppColors.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Quick actions ─────────────────────────
                    const Text('الخدمات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                    const SizedBox(height: 12),
                    ActionTile(
                      icon: '📖',
                      title: 'إدارة الدروس',
                      subtitle: 'إضافة / تعديل / حذف الدروس',
                      color: AppColors.primary,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminCourses())).then((_) => _loadData()),
                    ),
                    const SizedBox(height: 10),
                    ActionTile(
                      icon: '👥',
                      title: 'قائمة الطلبة',
                      subtitle: 'عرض الطلبة المسجلين وتفاصيلهم',
                      color: AppColors.accent,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminStudents())).then((_) => _loadData()),
                    ),
                    const SizedBox(height: 10),
                    ActionTile(
                      icon: '💳',
                      title: 'إدارة الدفع',
                      subtitle: 'تسجيل مدفوعات الطلبة',
                      color: AppColors.success,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminPayments())).then((_) => _loadData()),
                    ),
                    const SizedBox(height: 10),
                    ActionTile(
                      icon: '➕',
                      title: 'إضافة طالب جديد',
                      subtitle: 'إنشاء حساب طالب',
                      color: AppColors.warning,
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminAddStudent())).then((_) => _loadData()),
                    ),
                    const SizedBox(height: 10),
                    ActionTile(
                      icon: '✏️',
                      title: 'تعديل الملف الشخصي',
                      subtitle: 'تغيير الاسم أو كلمة السر',
                      color: AppColors.accent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(currentName: _adminName),
                        ),
                      ).then((updated) { if (updated == true) _loadData(); }),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
