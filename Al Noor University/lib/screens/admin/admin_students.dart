import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/data_services.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';
import 'admin_student_detail.dart';

class AdminStudents extends StatefulWidget {
  const AdminStudents({super.key});

  @override
  State<AdminStudents> createState() => _AdminStudentsState();
}

class _AdminStudentsState extends State<AdminStudents> {
  final _service = StudentsService();
  List<StudentSummary> _students = [];
  List<StudentSummary> _filtered = [];
  bool _loading = true;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
    _searchCtrl.addListener(_filter);
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _students = await _service.getStudents();
    _filtered = _students;
    setState(() => _loading = false);
  }

  void _filter() {
    final q = _searchCtrl.text.toLowerCase();
    setState(() {
      _filtered = _students
          .where((s) => s.name.toLowerCase().contains(q) || s.email.toLowerCase().contains(q))
          .toList();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'قائمة الطلبة'),
      body: _loading
          ? const LoadingWidget()
          : Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: TextField(
                    controller: _searchCtrl,
                    decoration: InputDecoration(
                      hintText: 'بحث عن طالب...',
                      hintStyle: const TextStyle(fontFamily: 'Cairo'),
                      prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () { _searchCtrl.clear(); _filter(); },
                            )
                          : null,
                    ),
                  ),
                ),
                // Count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Row(
                    children: [
                      Text(
                        '${_filtered.length} طالب',
                        style: const TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Cairo'),
                      ),
                    ],
                  ),
                ),
                // List
                Expanded(
                  child: _filtered.isEmpty
                      ? const EmptyState(icon: '👥', message: 'لا يوجد طلبة')
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                            itemCount: _filtered.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) => _StudentCard(
                              student: _filtered[i],
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => AdminStudentDetail(studentId: _filtered[i].id)),
                              ).then((_) => _load()),
                            ),
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}

class _StudentCard extends StatelessWidget {
  final StudentSummary student;
  final VoidCallback onTap;

  const _StudentCard({required this.student, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPaid = student.remaining <= 0;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: AppColors.gradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(child: Text('👨‍🎓', style: TextStyle(fontSize: 24))),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(student.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                Text(
                  '${student.enrolledCoursesCount} دروس مسجلة',
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Cairo'),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AppBadge(
                isPaid ? 'مدفوع ✓' : '${student.remaining.toStringAsFixed(0)} DA متبقي',
                color: isPaid ? AppColors.success : AppColors.danger,
              ),
              const SizedBox(height: 4),
              const Icon(Icons.arrow_back_ios, size: 14, color: AppColors.textMuted),
            ],
          ),
        ],
      ),
    );
  }
}
