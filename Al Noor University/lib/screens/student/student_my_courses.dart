import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/data_services.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class StudentMyCourses extends StatefulWidget {
  const StudentMyCourses({super.key});

  @override
  State<StudentMyCourses> createState() => _StudentMyCoursesState();
}

class _StudentMyCoursesState extends State<StudentMyCourses> {
  final _service = EnrollmentsService();
  EnrollmentSummary? _summary;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _summary = await _service.getMyEnrollments();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'دروسي المسجلة'),
      body: _loading
          ? const LoadingWidget()
          : RefreshIndicator(
              onRefresh: _load,
              child: _summary == null || _summary!.enrollments.isEmpty
                  ? const EmptyState(icon: '📋', message: 'لم تسجل في أي درس بعد')
                  : SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Course list
                          const Text('الدروس', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                          const SizedBox(height: 10),
                          ..._summary!.enrollments.map((e) {
                            final c = e.course;
                            if (c == null) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: AppCard(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Center(child: Text('📖', style: TextStyle(fontSize: 22))),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(c.name, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                                          Text('${c.id}  •  ${c.startDate}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Cairo')),
                                        ],
                                      ),
                                    ),
                                    AppBadge('${c.price.toStringAsFixed(0)} DA', color: AppColors.success),
                                  ],
                                ),
                              ),
                            );
                          }),

                          const SizedBox(height: 20),

                          // Fee summary card
                          const Text('ملخص المصاريف', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                          const SizedBox(height: 10),
                          AppCard(
                            border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                            child: Column(
                              children: [
                                _row('إجمالي الدروس', '${_summary!.totalFees.toStringAsFixed(0)} DA', AppColors.textDark),
                                const Divider(height: 20, color: AppColors.divider),
                                _row('المبلغ المدفوع', '${_summary!.totalPaid.toStringAsFixed(0)} DA', AppColors.success),
                                const Divider(height: 20, color: AppColors.divider),
                                _row(
                                  'المبلغ المتبقي',
                                  _summary!.remaining <= 0
                                      ? 'تم الدفع الكامل ✓'
                                      : '${_summary!.remaining.toStringAsFixed(0)} DA',
                                  _summary!.remaining <= 0 ? AppColors.success : AppColors.danger,
                                  bold: true,
                                ),
                              ],
                            ),
                          ),

                          if (_summary!.remaining > 0) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.06),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Text('📌', style: TextStyle(fontSize: 20)),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      'يرجى التواصل مع الإدارة لتسوية المبلغ المتبقي.',
                                      style: TextStyle(fontSize: 13, color: AppColors.textMuted, fontFamily: 'Cairo'),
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

  Widget _row(String label, String value, Color color, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: AppColors.textMuted, fontFamily: 'Cairo')),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            color: color,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }
}
