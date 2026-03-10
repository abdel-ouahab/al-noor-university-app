import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../services/data_services.dart';
import '../../utils/constants.dart';
import '../../widgets/widgets.dart';

// ─────────────────────────────────────────────────────────────
// ADMIN PAYMENTS SCREEN
// ─────────────────────────────────────────────────────────────
class AdminPayments extends StatefulWidget {
  const AdminPayments({super.key});

  @override
  State<AdminPayments> createState() => _AdminPaymentsState();
}

class _AdminPaymentsState extends State<AdminPayments> {
  final _service = PaymentsService();
  List<PaymentModel> _payments = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    _payments = await _service.getAllPayments();
    setState(() => _loading = false);
  }

  double get _total => _payments.fold(0.0, (s, p) => s + p.amount);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GradientAppBar(title: 'سجل الدفعيات'),
      body: _loading
          ? const LoadingWidget()
          : Column(
              children: [
                // Total banner
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: AppCard(
                    color: AppColors.success,
                    child: Row(
                      children: [
                        const Text('💰', style: TextStyle(fontSize: 36)),
                        const SizedBox(width: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('إجمالي المداخيل', style: TextStyle(color: Colors.white, fontSize: 13, fontFamily: 'Cairo')),
                            Text(
                              '${_total.toStringAsFixed(0)} DA',
                              style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800, fontFamily: 'Cairo'),
                            ),
                          ],
                        ),
                        const Spacer(),
                        AppBadge('${_payments.length} دفعة', color: Colors.white),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: _payments.isEmpty
                      ? const EmptyState(icon: '💳', message: 'لا توجد دفعيات مسجلة')
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            itemCount: _payments.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final p = _payments[i];
                              return AppCard(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 46,
                                      height: 46,
                                      decoration: BoxDecoration(
                                        color: AppColors.success.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Center(child: Text('💳', style: TextStyle(fontSize: 22))),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            p.studentName ?? p.studentId,
                                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, fontFamily: 'Cairo'),
                                          ),
                                          if (p.note.isNotEmpty)
                                            Text(p.note, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontFamily: 'Cairo')),
                                          Text(
                                            p.paidAt.split('T').first,
                                            style: const TextStyle(fontSize: 11, color: AppColors.textMuted, fontFamily: 'Cairo'),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '${p.amount.toStringAsFixed(0)} DA',
                                      style: const TextStyle(
                                        color: AppColors.success,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15,
                                        fontFamily: 'Cairo',
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }
}
