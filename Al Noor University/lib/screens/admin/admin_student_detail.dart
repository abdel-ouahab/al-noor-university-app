import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/data_services.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

class AdminStudentDetail extends StatefulWidget {
  final String studentId;
  const AdminStudentDetail({super.key, required this.studentId});

  @override
  State<AdminStudentDetail> createState() => _AdminStudentDetailState();
}

class _AdminStudentDetailState extends State<AdminStudentDetail> {
  final _studentsService = StudentsService();
  final _paymentsService = PaymentsService();

  Map<String, dynamic>? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await _studentsService.getStudentDetail(widget.studentId);
    setState(() {
      _data = res['success'] == true ? res['data'] : null;
      _loading = false;
    });
  }

  void _openPaymentForm() {
    if (_data == null) return;
    final remainingRaw = _data!['summary']?['remaining'] ?? 0;
    final remaining = (remainingRaw as num).toDouble();
    if (remaining <= 0) {
      showSnack(context, 'الطالب دفع المبلغ الكامل بالفعل');
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PaymentForm(
        studentId: widget.studentId,
        studentName: _data!['name'] ?? '',
        maxAmount: remaining,
        onSaved: () { Navigator.pop(context); _load(); },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(appBar: GradientAppBar(title: 'تفاصيل الطالب'), body: LoadingWidget());
    if (_data == null) return const Scaffold(appBar: GradientAppBar(title: 'خطأ'), body: EmptyState(icon: '❌', message: 'تعذر تحميل البيانات'));

    final summary = _data!['summary'] ?? {};
    final courses = (_data!['courses'] as List? ?? []);
    final payments = (_data!['payments'] as List? ?? []).map((p) => PaymentModel.fromJson(p)).toList();
    final totalFees = (summary['totalFees'] ?? 0).toDouble();
    final totalPaid = (summary['totalPaid'] ?? 0).toDouble();
    final remaining = (summary['remaining'] ?? 0).toDouble();

    return Scaffold(
      appBar: GradientAppBar(title: _data!['name'] ?? ''),
      floatingActionButton: remaining > 0
          ? FloatingActionButton.extended(
              onPressed: _openPaymentForm,
              backgroundColor: AppColors.success,
              icon: const Icon(Icons.payment, color: Colors.white),
              label: const Text('تسجيل دفع', style: TextStyle(color: Colors.white, fontFamily: 'Cairo')),
            )
          : null,
      body: RefreshIndicator(
        onRefresh: _load,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Profile card
            AppCard(
              color: AppColors.primary,
              child: Row(
                children: [
                  const Text('👨‍🎓', style: TextStyle(fontSize: 50)),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_data!['name'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800, fontFamily: 'Cairo')),
                        Text(_data!['email'] ?? '', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13, fontFamily: 'Cairo')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Fee summary
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('ملخص المصاريف', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                  const SizedBox(height: 12),
                  _feeRow('إجمالي الدروس', '${totalFees.toStringAsFixed(0)} DA', AppColors.textDark),
                  const Divider(height: 16, color: AppColors.divider),
                  _feeRow('المبلغ المدفوع', '${totalPaid.toStringAsFixed(0)} DA', AppColors.success),
                  const Divider(height: 16, color: AppColors.divider),
                  _feeRow(
                    'المبلغ المتبقي',
                    remaining <= 0 ? 'مدفوع بالكامل ✓' : '${remaining.toStringAsFixed(0)} DA',
                    remaining <= 0 ? AppColors.success : AppColors.danger,
                    bold: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Enrolled courses
            const Text('الدروس المسجلة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
            const SizedBox(height: 10),
            if (courses.isEmpty)
              const EmptyState(icon: '📚', message: 'لم يسجل في أي درس')
            else
              ...courses.map((e) {
                final course = e['course'] != null ? CourseModel.fromJson(e['course']) : null;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(course?.name ?? '-', style: const TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
                              Text(course?.id ?? '', style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Cairo')),
                            ],
                          ),
                        ),
                        AppBadge('${course?.price.toStringAsFixed(0) ?? '0'} DA', color: AppColors.success),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 16),

            // Payments history
            const Text('سجل الدفعيات', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, fontFamily: 'Cairo')),
            const SizedBox(height: 10),
            if (payments.isEmpty)
              const EmptyState(icon: '💳', message: 'لا توجد دفعيات مسجلة')
            else
              ...payments.map((p) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: AppCard(
                  child: Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(color: AppColors.success.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                        child: const Center(child: Text('💰', style: TextStyle(fontSize: 20))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${p.amount.toStringAsFixed(0)} DA', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: AppColors.success, fontFamily: 'Cairo')),
                            if (p.note.isNotEmpty)
                              Text(p.note, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Cairo')),
                            Text(p.paidAt.split('T').first, style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'Cairo')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )),
          ],
          ),
        ),
      ),
    );
  }

  Widget _feeRow(String label, String value, Color valueColor, {bool bold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 14, fontFamily: 'Cairo')),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
            fontFamily: 'Cairo',
          ),
        ),
      ],
    );
  }
}

// ── Payment Form ──────────────────────────────────────────────────────────────
class _PaymentForm extends StatefulWidget {
  final String studentId;
  final String studentName;
  final double maxAmount;
  final VoidCallback onSaved;

  const _PaymentForm({
    required this.studentId,
    required this.studentName,
    required this.maxAmount,
    required this.onSaved,
  });

  @override
  State<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<_PaymentForm> {
  final _service = PaymentsService();
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  bool _loading = false;

  Future<void> _save() async {
    final amount = double.tryParse(_amountCtrl.text);
    if (amount == null || amount <= 0) {
      showSnack(context, 'يرجى إدخال مبلغ صحيح', error: true);
      return;
    }
    if (amount > widget.maxAmount) {
      showSnack(context, 'المبلغ أكبر من المتبقي (${widget.maxAmount.toStringAsFixed(0)} DA)', error: true);
      return;
    }
    setState(() => _loading = true);
    final res = await _service.recordPayment(
      studentId: widget.studentId,
      amount: amount,
      note: _noteCtrl.text.trim(),
    );
    setState(() => _loading = false);
    if (!mounted) return;
    showSnack(context, res['message'] ?? '', error: res['success'] != true);
    if (res['success'] == true) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
          const SizedBox(height: 16),
          Text('تسجيل دفعة — ${widget.studentName}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, fontFamily: 'Cairo')),
          const SizedBox(height: 6),
          Text('المبلغ المتبقي: ${widget.maxAmount.toStringAsFixed(0)} DA',
              style: const TextStyle(fontSize: 13, color: AppColors.danger, fontFamily: 'Cairo')),
          const SizedBox(height: 20),
          TextField(
            controller: _amountCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'المبلغ (DA)', prefixIcon: Icon(Icons.attach_money, color: AppColors.primary)),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(labelText: 'ملاحظة (اختياري)', prefixIcon: Icon(Icons.note_outlined, color: AppColors.primary)),
          ),
          const SizedBox(height: 20),
          PrimaryButton(text: 'تأكيد الدفع', onPressed: _save, loading: _loading, color: AppColors.success),
        ],
      ),
    );
  }
}
