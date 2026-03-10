import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/data_services.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class StudentBrowse extends StatefulWidget {
  const StudentBrowse({super.key});

  @override
  State<StudentBrowse> createState() => _StudentBrowseState();
}

class _StudentBrowseState extends State<StudentBrowse> {
  final _coursesService = CoursesService();
  final _enrollmentsService = EnrollmentsService();

  List<CourseModel> _courses = [];
  Set<String> _enrolledIds = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final courses = await _coursesService.getCourses();
    final summary = await _enrollmentsService.getMyEnrollments();
    final enrolledIds = summary?.enrollments
            .where((e) => e.course != null)
            .map((e) => e.course!.id)
            .toSet() ??
        {};
    setState(() {
      _courses = courses;
      _enrolledIds = enrolledIds;
      _loading = false;
    });
  }

  Future<void> _enroll(CourseModel course) async {
    final res = await _enrollmentsService.enroll(course.id);
    if (!mounted) return;
    showSnack(context, res['message'] ?? '', error: res['success'] != true);
    if (res['success'] == true) _load();
  }

  Future<void> _cancel(CourseModel course) async {
    // Find enrollment id
    final summary = await _enrollmentsService.getMyEnrollments();
    final enrollment = summary?.enrollments.firstWhere(
      (e) => e.course?.id == course.id,
      orElse: () => EnrollmentModel(enrollmentId: '', enrolledAt: ''),
    );
    if (enrollment == null || enrollment.enrollmentId.isEmpty) return;

    final res = await _enrollmentsService.cancelEnrollment(enrollment.enrollmentId);
    if (!mounted) return;
    showSnack(context, res['message'] ?? '', error: res['success'] != true);
    if (res['success'] == true) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'الدروس المتاحة'),
      body: _loading
          ? const LoadingWidget()
          : _courses.isEmpty
              ? const EmptyState(icon: '📚', message: 'لا توجد دروس متاحة')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _courses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final course = _courses[i];
                      final isEnrolled = _enrolledIds.contains(course.id);
                      return _CourseCard(
                        course: course,
                        isEnrolled: isEnrolled,
                        onEnroll: () => _enroll(course),
                        onCancel: () => _cancel(course),
                      );
                    },
                  ),
                ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  final bool isEnrolled;
  final VoidCallback onEnroll;
  final VoidCallback onCancel;

  const _CourseCard({
    required this.course,
    required this.isEnrolled,
    required this.onEnroll,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      border: Border(
        right: BorderSide(
          color: isEnrolled ? AppColors.success : AppColors.primary,
          width: 4,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppBadge(course.id, color: isEnrolled ? AppColors.success : AppColors.primary),
              const Spacer(),
              if (isEnrolled) const Text('✅', style: TextStyle(fontSize: 18)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            course.name,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo'),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_month_outlined, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                '${course.startDate}  →  ${course.endDate}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Cairo'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              AppBadge('💰 ${course.price.toStringAsFixed(0)} DA', color: AppColors.warning),
              const Spacer(),
              ElevatedButton(
                onPressed: isEnrolled ? onCancel : onEnroll,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isEnrolled ? AppColors.danger : AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(
                  isEnrolled ? 'إلغاء التسجيل' : 'سجّل الآن',
                  style: const TextStyle(fontSize: 13, fontFamily: 'Cairo', color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
