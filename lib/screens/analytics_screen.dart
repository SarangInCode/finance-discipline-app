import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/app_state.dart';
import '../models/transaction.dart';
import '../theme.dart';
import '../widgets/shared.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final reviewed = state.reviewed;
    final waste = reviewed.where((t) => t.verdict == TransactionVerdict.waste).toList();
    final nec = reviewed.where((t) => t.verdict == TransactionVerdict.necessary).toList();
    final wastePct = reviewed.isNotEmpty ? (waste.length / reviewed.length * 100).round() : 0;
    final necPct = 100 - wastePct;
    final cats = state.categoryTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final sources = state.sourceCounts;
    final maxCat = cats.isNotEmpty ? cats.first.value : 1.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Analytics', style: TextStyle(color: AppTheme.textPrimary, fontSize: 30, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          const Text('Your spending insights', style: TextStyle(color: AppTheme.textSecondary)),
          const SizedBox(height: 28),

          // Streak cards
          Row(children: [
            Expanded(child: GlassCard(
              tint: const Color(0x1AEF4444),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0x33EF4444), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.local_fire_department, color: AppTheme.waste, size: 20)),
                  const SizedBox(width: 8),
                  const Flexible(child: Text('Waste Streak', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                ]),
                const SizedBox(height: 10),
                const Text('3 days', style: TextStyle(color: AppTheme.waste, fontSize: 26, fontWeight: FontWeight.w700)),
                const Text('Current streak', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ]),
            )),
            const SizedBox(width: 12),
            Expanded(child: GlassCard(
              tint: const Color(0x1A22C55E),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: const Color(0x3322C55E), borderRadius: BorderRadius.circular(12)),
                      child: const Icon(Icons.emoji_events, color: AppTheme.necessary, size: 20)),
                  const SizedBox(width: 8),
                  const Flexible(child: Text('Best Streak', style: TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                ]),
                const SizedBox(height: 10),
                const Text('12 days', style: TextStyle(color: AppTheme.necessary, fontSize: 26, fontWeight: FontWeight.w700)),
                const Text('Personal record', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ]),
            )),
          ]),
          const SizedBox(height: 16),

          // Waste vs Necessary ratio
          GlassCard(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Waste vs Necessary', style: TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                  const SizedBox(height: 4),
                  Text('$wastePct% / $necPct%', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.w700)),
                ]),
                const Icon(Icons.donut_large, color: Color(0xFFC084FC), size: 32),
              ]),
              const SizedBox(height: 16),
              AnimatedBuilder(
                animation: _anim,
                builder: (_, __) => ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: SizedBox(
                    height: 16,
                    child: Row(children: [
                      Expanded(
                        flex: (wastePct * _anim.value).round(),
                        child: Container(color: const Color(0xFFEF4444)),
                      ),
                      Expanded(
                        flex: (necPct * _anim.value).round().clamp(1, 100),
                        child: Container(color: const Color(0xFF22C55E)),
                      ),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Wasteful', style: TextStyle(color: AppTheme.waste, fontSize: 12, fontWeight: FontWeight.w600)),
                Text('Necessary', style: TextStyle(color: AppTheme.necessary, fontSize: 12, fontWeight: FontWeight.w600)),
              ]),
            ],
          )),
          const SizedBox(height: 16),

          // Pie chart
          if (reviewed.isNotEmpty)
            GlassCard(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Spending Breakdown', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 16)),
                const SizedBox(height: 20),
                SizedBox(
                  height: 200,
                  child: PieChart(PieChartData(
                    sections: [
                      PieChartSectionData(value: waste.fold<double>(0.0, (s, t) => s + t.amount), color: AppTheme.waste, title: 'Waste', radius: 80, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                      PieChartSectionData(value: nec.fold<double>(0.0, (s, t) => s + t.amount), color: AppTheme.necessary, title: 'Necessary', radius: 80, titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                    ],
                    borderData: FlBorderData(show: false),
                    sectionsSpace: 3,
                  )),
                ),
              ],
            )),
          const SizedBox(height: 16),

          // Category breakdown
          GlassCard(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Top Categories', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 16),
              if (cats.isEmpty)
                const Text('Import transactions to see category breakdown', style: TextStyle(color: AppTheme.textMuted, fontSize: 14))
              else
                ...cats.take(5).map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(e.key, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
                      Text('₹${e.value.toStringAsFixed(0)}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                    ]),
                    const SizedBox(height: 6),
                    AnimatedBuilder(
                      animation: _anim,
                      builder: (_, __) => ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: _anim.value * e.value / maxCat,
                          minHeight: 8,
                          backgroundColor: Colors.white12,
                          valueColor: const AlwaysStoppedAnimation(AppTheme.purple),
                        ),
                      ),
                    ),
                  ]),
                )),
            ],
          )),
          const SizedBox(height: 16),

          // Source breakdown
          GlassCard(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Transaction Sources', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 16)),
              const SizedBox(height: 16),
              if (sources.isEmpty)
                const Text('No data yet', style: TextStyle(color: AppTheme.textMuted, fontSize: 14))
              else
                ...sources.entries.map((e) {
                  final src = TransactionSource.values.firstWhere((s) => s.name == e.key, orElse: () => TransactionSource.manual);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      SourceChip(source: src),
                      Text('${e.value} transactions', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
                    ]),
                  );
                }),
            ],
          )),
        ],
      ),
    );
  }
}
