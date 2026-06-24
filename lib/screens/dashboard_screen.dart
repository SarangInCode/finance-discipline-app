import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/transaction.dart';
import '../theme.dart';
import '../widgets/shared.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../services/sms_service.dart';



class DashboardScreen extends StatefulWidget {
  final Function(int) onNavigate;
  const DashboardScreen({super.key, required this.onNavigate});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scoreAnim;
  final SmsService smsService =
    SmsService();

Future<void> _initializeSms() async {

  final status =
      await Permission.sms.request();

  if (status.isGranted) {

    await smsService.readSms();
  }
}

  @override
  @override
void initState() {

  super.initState();

  _ctrl = AnimationController(

    vsync: this,

    duration: const Duration(
      milliseconds: 1200,
    ),
  );

  _scoreAnim = CurvedAnimation(

    parent: _ctrl,

    curve: Curves.easeOut,
  );

  _ctrl.forward();

  _initializeSms();
}

  Future<void> _initSms() async {
    await Permission.sms.request();
    final SmsService smsService = SmsService();
    smsService.readSms();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final score = state.disciplineScore;
    final recent = state.allTransactions.reversed.take(10).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Financial Discipline', style: TextStyle(color: AppTheme.textPrimary, fontSize: 30, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Master your spending habits', style: TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(height: 28),

          // Score card
          GlassCard(
            tint: const Color(0x33A855F7),
            border: Border.all(color: const Color(0x33A855F7)),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: const Color(0x33A855F7), borderRadius: BorderRadius.circular(16)),
                      child: const Icon(Icons.track_changes, color: Color(0xFFC084FC), size: 28),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Discipline Score', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                        Text('$score', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 40, fontWeight: FontWeight.w700, height: 1)),
                      ],
                    ),
                    const Spacer(),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('↑ +5', style: TextStyle(color: AppTheme.necessary, fontSize: 24, fontWeight: FontWeight.w700)),
                        SizedBox(height: 4),
                        Text('This week', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AnimatedBuilder(
                  animation: _scoreAnim,
                  builder: (_, __) => ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _scoreAnim.value * score / 100,
                      minHeight: 12,
                      backgroundColor: Colors.white12,
                      valueColor: const AlwaysStoppedAnimation(Color(0xFFA855F7)),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Stats row
          Row(
            children: [
              Expanded(
                child: GlassCard(
                  tint: const Color(0x1AEF4444),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0x33EF4444), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.trending_down, color: AppTheme.waste, size: 20)),
                        const SizedBox(width: 8),
                        const Flexible(child: Text('Monthly Waste', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                      ]),
                      const SizedBox(height: 10),
                      Text('₹${state.totalWaste.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.waste, fontSize: 22, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text(
                        state.totalSpend > 0 ? '${(state.totalWaste / state.totalSpend * 100).toStringAsFixed(0)}% of spending' : '0% of spending',
                        style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GlassCard(
                  tint: const Color(0x1AF59E0B),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0x33F59E0B), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.lock, color: AppTheme.vaultGold, size: 20)),
                        const SizedBox(width: 8),
                        const Flexible(child: Text('Savings Vault', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                      ]),
                      const SizedBox(height: 10),
                      Text('₹${state.vaultTotal.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.vaultGold, fontSize: 22, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      const Text('Locked savings', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Import CTA
          GlassCard(
            tint: const Color(0x1A6366F1),
            border: Border.all(color: const Color(0x336366F1)),
            child: Row(
              children: [
                const Icon(Icons.upload_file, color: Color(0xFF818CF8), size: 24),
                const SizedBox(width: 12),
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Import Transactions', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                    SizedBox(height: 2),
                    Text('Google Pay · PhonePe CSV/PDF', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  ],
                )),
                GestureDetector(
                  onTap: () => widget.onNavigate(1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: AppTheme.indigo, borderRadius: BorderRadius.circular(12)),
                    child: const Text('Import', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Pending review
          if (state.reviewQueue.isNotEmpty) ...[
            GlassCard(
              tint: const Color(0x1AF97316),
              border: Border.all(color: const Color(0x33F97316)),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Color(0xFFFB923C), size: 24),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Pending Reviews', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      Text('${state.reviewQueue.length} transaction${state.reviewQueue.length != 1 ? 's' : ''} to review',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ],
                  )),
                  GestureDetector(
                    onTap: () => widget.onNavigate(2),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFFF97316), borderRadius: BorderRadius.circular(12)),
                      child: const Text('Review', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Recent activity
          const SectionHeader(title: 'Recent Activity', subtitle: 'All transactions'),
          const SizedBox(height: 12),
          if (recent.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Column(children: [
                  const Icon(Icons.account_balance_wallet_outlined, color: Color(0xFF4B5563), size: 48),
                  const SizedBox(height: 12),
                  const Text('Import UPI transactions to get started', style: TextStyle(color: Color(0xFF4B5563), fontSize: 14)),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => widget.onNavigate(1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                      decoration: BoxDecoration(gradient: AppTheme.purplePink, borderRadius: BorderRadius.circular(12)),
                      child: const Text('Import Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ]),
              ),
            )
          else
            ...recent.map((t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.merchant, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 6),
                        Row(children: [
                          SourceChip(source: t.source),
                          const SizedBox(width: 8),
                          Text(t.date, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                        ]),
                      ],
                    )),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${t.amount.toStringAsFixed(0)}',
                          style: TextStyle(
                            color: t.verdict == TransactionVerdict.waste ? AppTheme.waste
                                : t.verdict == TransactionVerdict.necessary ? AppTheme.necessary
                                : AppTheme.vaultGold,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        VerdictChip(verdict: t.verdict),
                      ],
                    ),
                  ],
                ),
              ),
            )),
        ],
      ),
    );
  }
}
