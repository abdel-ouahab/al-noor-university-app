import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/data_services.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class AdminCourses extends StatefulWidget {
  const AdminCourses({super.key});

  @override
  State<AdminCourses> createState() => _AdminCoursesState();
}

class _AdminCoursesState extends State<AdminCourses> {
  final _service = CoursesService();
  List<CourseModel> _courses = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _courses = await _service.getCourses();
    setState(() => _loading = false);
  }

  void _openForm({CourseModel? course}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CourseForm(
        course: course,
        onSaved: () { Navigator.pop(context); _load(); },
      ),
    );
  }

  Future<void> _delete(CourseModel course) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تأكيد الحذف', style: TextStyle(fontFamily: 'Cairo')),
        content: Text('هل تريد حذف درس "${course.name}"؟', style: const TextStyle(fontFamily: 'Cairo')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('إلغاء', style: TextStyle(fontFamily: 'Cairo'))),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف', style: TextStyle(color: AppColors.danger, fontFamily: 'Cairo')),
          ),
        ],
      ),
    );
    if (confirm == true) {
      final res = await _service.deleteCourse(course.id);
      if (!mounted) return;
      showSnack(context, res['message'] ?? '', error: res['success'] != true);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'إدارة الدروس'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('درس جديد', style: TextStyle(color: Colors.white, fontFamily: 'Cairo')),
      ),
      body: _loading
          ? const LoadingWidget()
          : _courses.isEmpty
              ? const EmptyState(icon: '📚', message: 'لا توجد دروس بعد')
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                    itemCount: _courses.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) => _CourseCard(
                      course: _courses[i],
                      onEdit: () => _openForm(course: _courses[i]),
                      onDelete: () => _delete(_courses[i]),
                    ),
                  ),
                ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  final CourseModel course;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _CourseCard({required this.course, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppBadge(course.id, color: AppColors.primary),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppColors.accent, size: 20),
                onPressed: onEdit,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppColors.danger, size: 20),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(course.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.calendar_today_outlined, size: 13, color: AppColors.textMuted),
              const SizedBox(width: 4),
              Text(
                '${course.startDate}  →  ${course.endDate}',
                style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Cairo'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              AppBadge('${course.price.toStringAsFixed(0)} DA', color: AppColors.success),
              const SizedBox(width: 8),
              AppBadge('👨‍🎓 ${course.enrolledCount} طالب', color: AppColors.primary),
            ],
          ),
        ],
      ),
    );
  }
}

// ── Course Form (Add / Edit) ───────────────────────────────────────────────
class _CourseForm extends StatefulWidget {
  final CourseModel? course;
  final VoidCallback onSaved;

  const _CourseForm({this.course, required this.onSaved});

  @override
  State<_CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends State<_CourseForm> {
  final _service = CoursesService();
  final _idCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _startCtrl = TextEditingController();
  final _endCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.course != null) {
      _idCtrl.text = widget.course!.id;
      _nameCtrl.text = widget.course!.name;
      _startCtrl.text = widget.course!.startDate;
      _endCtrl.text = widget.course!.endDate;
      _priceCtrl.text = widget.course!.price.toStringAsFixed(0);
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty) {
      showSnack(context, 'يرجى ملء جميع الحقول', error: true);
      return;
    }
    setState(() => _loading = true);

    final body = {
      'id': _idCtrl.text.trim(),
      'name': _nameCtrl.text.trim(),
      'startDate': _startCtrl.text.trim(),
      'endDate': _endCtrl.text.trim(),
      'price': double.tryParse(_priceCtrl.text) ?? 0,
    };

    Map<String, dynamic> res;
    if (widget.course != null) {
      res = await _service.updateCourse(widget.course!.id, body);
    } else {
      res = await _service.createCourse(body);
    }

    setState(() => _loading = false);
    if (!mounted) return;
    showSnack(context, res['message'] ?? '', error: res['success'] != true);
    if (res['success'] == true) widget.onSaved();
  }

  Future<void> _pickDate(TextEditingController ctrl) async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('ar'),
    );
    if (date != null) {
      ctrl.text = '${date.year}-${date.month.toString().padLeft(2,'0')}-${date.day.toString().padLeft(2,'0')}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.course != null;
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
            ),
            const SizedBox(height: 16),
            Text(
              isEdit ? 'تعديل الدرس' : 'إضافة درس جديد',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Cairo'),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _idCtrl,
              readOnly: isEdit,
              decoration: const InputDecoration(labelText: 'رقم الدرس (مثال: CS101)', prefixIcon: Icon(Icons.tag, color: AppColors.primary)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameCtrl,
              decoration: const InputDecoration(labelText: 'اسم الدرس', prefixIcon: Icon(Icons.book_outlined, color: AppColors.primary)),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _startCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(_startCtrl),
                    decoration: const InputDecoration(labelText: 'تاريخ البداية', prefixIcon: Icon(Icons.event, color: AppColors.primary)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _endCtrl,
                    readOnly: true,
                    onTap: () => _pickDate(_endCtrl),
                    decoration: const InputDecoration(labelText: 'تاريخ النهاية', prefixIcon: Icon(Icons.event_available, color: AppColors.primary)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _priceCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'السعر (DA)', prefixIcon: Icon(Icons.attach_money, color: AppColors.primary)),
            ),
            const SizedBox(height: 20),
            PrimaryButton(text: isEdit ? 'حفظ التعديلات' : 'إضافة الدرس', onPressed: _save, loading: _loading),
          ],
        ),
      ),
    );
  }
}
