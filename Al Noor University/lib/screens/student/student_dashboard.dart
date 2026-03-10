import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/data_services.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import '../auth/login_screen.dart';
import 'student_browse.dart';
import 'student_my_courses.dart';
import '../auth/edit_profile_screen.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  final _auth = AuthService();
  final _enrollmentsService = EnrollmentsService();

  String _name = '';
  EnrollmentSummary? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final user = await _auth.getSavedUser();
    final summary = await _enrollmentsService.getMyEnrollments();
    setState(() {
      _name = user?.name ?? '';
      _summary = summary;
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
        title: 'بوابة الطالب',
        showBack: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: _load,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Welcome card
                    AppCard(
                      color: AppColors.primary,
                      child: Row(
                        children: [
                          const Text('👨‍🎓', style: TextStyle(fontSize: 46)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('مرحباً،', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13, fontFamily: 'Cairo')),
                                Text(
                                  _name,
                                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'Cairo'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Fee summary
                    if (_summary != null) ...[
                      const Text('ملخص حسابي', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                      const SizedBox(height: 12),
                      GridView.count(
                        crossAxisCount: 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.2,
                        children: [
                          StatCard(
                            icon: '📚',
                            value: '${_summary!.totalCourses}',
                            label: 'دروسي',
                            color: AppColors.primary,
                          ),
                          StatCard(
                            icon: '💰',
                            value: '${_summary!.totalFees.toStringAsFixed(0)} DA',
                            label: 'إجمالي المصاريف',
                            color: AppColors.textDark,
                          ),
                          StatCard(
                            icon: '✅',
                            value: '${_summary!.totalPaid.toStringAsFixed(0)} DA',
                            label: 'المدفوع',
                            color: AppColors.success,
                          ),
                          StatCard(
                            icon: _summary!.remaining > 0 ? '⚠️' : '🎉',
                            value: _summary!.remaining > 0
                                ? '${_summary!.remaining.toStringAsFixed(0)} DA'
                                : 'مكتمل',
                            label: 'المتبقي',
                            color: _summary!.remaining > 0 ? AppColors.danger : AppColors.success,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Actions
                    const Text('الخدمات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                    const SizedBox(height: 12),
                    ActionTile(
                      icon: '🔍',
                      title: 'التسجيل في الدروس',
                      subtitle: 'استعرض الدروس المتاحة وسجل فيها',
                      color: AppColors.primary,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const StudentBrowse()),
                      ).then((_) => _load()),
                    ),
                    const SizedBox(height: 10),
                    ActionTile(
                      icon: '📋',
                      title: 'دروسي المسجلة',
                      subtitle: 'عرض دروسي وتفاصيل المصاريف',
                      color: AppColors.accent,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const StudentMyCourses()),
                      ).then((_) => _load()),
                    ),
                    const SizedBox(height: 10),
                    ActionTile(
                      icon: '✏️',
                      title: 'تعديل الملف الشخصي',
                      subtitle: 'تغيير الاسم أو كلمة السر',
                      color: AppColors.primary,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => EditProfileScreen(currentName: _name),
                        ),
                      ).then((updated) { if (updated == true) _load(); }),
                    ),

                    // Payment notice
                    if (_summary != null && _summary!.remaining > 0) ...[
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.12),
                          border: Border.all(color: AppColors.warning.withOpacity(0.4)),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            const Text('⚠️', style: TextStyle(fontSize: 22)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'لديك مبلغ متبقي ${_summary!.remaining.toStringAsFixed(0)} DA. يرجى التواصل مع الإدارة للدفع.',
                                style: const TextStyle(fontSize: 13, color: AppColors.textDark, fontFamily: 'Cairo'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
    );
  }
}
