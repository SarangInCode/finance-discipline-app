import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../theme.dart';
import '../widgets/shared.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _scaleAnim = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final deposits = state.vaultDeposits.reversed.toList();
    final total = state.vaultTotal;
    final monthTotal = deposits.fold(0.0, (s, d) => s + d.amount);
    final avg = deposits.isNotEmpty ? monthTotal / deposits.length : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Savings Vault', style: TextStyle(color: AppTheme.textPrimary, fontSize: 30, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Your punishment savings', style: TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(height: 28),

          // Main vault card
          ScaleTransition(
            scale: _scaleAnim,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.vaultGold.withOpacity(0.2), const Color(0xFFF97316).withOpacity(0.15)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.vaultGold.withOpacity(0.3)),
              ),
              child: Column(children: [
                const Icon(Icons.lock, color: AppTheme.vaultGold, size: 48),
                const SizedBox(height: 12),
                const Text('Total Locked', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: total),
                  duration: const Duration(milliseconds: 1200),
                  curve: Curves.easeOut,
                  builder: (_, v, __) => Text(
                    '₹${v.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppTheme.vaultGold, fontSize: 60, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: GestureDetector(
                    onTap: () => _showWithdrawDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: AppTheme.vaultGold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.vaultGold.withOpacity(0.3)),
                      ),
                      alignment: Alignment.center,
                      child: const Text('Request Withdrawal', style: TextStyle(color: AppTheme.vaultGold, fontWeight: FontWeight.w700, fontSize: 16)),
                    ),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),

          // Warning
          GlassCard(
            tint: const Color(0x1AF97316),
            border: Border.all(color: const Color(0x33F97316)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.info_outline, color: Color(0xFFFB923C), size: 24),
              SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Withdrawal Restriction', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600)),
                SizedBox(height: 4),
                Text('14-day cooldown prevents impulsive spending and keeps you disciplined.',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.5)),
              ])),
            ]),
          ),
          const SizedBox(height: 16),

          Row(children: [
            Expanded(child: GlassCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('This Month', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                const SizedBox(height: 8),
                Text('₹${monthTotal.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('${deposits.length} wasteful purchases', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ]),
            )),
            const SizedBox(width: 12),
            Expanded(child: GlassCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Average', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                const SizedBox(height: 8),
                Text('₹${avg.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                const Text('Per wasteful purchase', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ]),
            )),
          ]),
          const SizedBox(height: 24),

          const SectionHeader(title: 'Recent Deposits', subtitle: 'Automatic'),
          const SizedBox(height: 12),

          if (deposits.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('No deposits yet. Mark transactions as wasteful.', style: TextStyle(color: AppTheme.textMuted, fontSize: 14), textAlign: TextAlign.center)),
            )
          else
            ...deposits.map((d) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(16),
                child: Row(children: [
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('₹${d.amount.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w500, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(d.reason, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(d.date, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  ])),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(color: AppTheme.vaultGold.withOpacity(0.15), borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.lock, color: AppTheme.vaultGold, size: 16),
                  ),
                ]),
              ),
            )),
        ],
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF18181B),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(children: [
          Icon(Icons.lock_clock, color: AppTheme.vaultGold),
          SizedBox(width: 12),
          Text('Withdrawal Request', style: TextStyle(color: AppTheme.textPrimary)),
        ]),
        content: const Text(
          'Withdrawals are subject to a 14-day cooldown period to prevent impulsive spending. Your request has been noted.',
          style: TextStyle(color: AppTheme.textSecondary, height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Understood', style: TextStyle(color: AppTheme.purple, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
