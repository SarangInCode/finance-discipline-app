import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import '../models/transaction.dart';
import '../theme.dart';
import '../widgets/shared.dart';

class ReviewScreen extends StatefulWidget {
  final Function(int) onNavigate;
  const ReviewScreen({super.key, required this.onNavigate});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> with TickerProviderStateMixin {
  late AnimationController _swipeCtrl;
  double _dragX = 0;
  bool _dragging = false;
  bool _showResult = false;
  bool _lastWaste = false;
  double _lastPunishment = 0;
  String _lastMerchant = '';

  @override
  void initState() {
    super.initState();
    _swipeCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
  }

  @override
  void dispose() { _swipeCtrl.dispose(); super.dispose(); }

  void _onDragStart(DragStartDetails d) {
    _dragging = true;
    _swipeCtrl.stop();
  }

  void _onDragUpdate(DragUpdateDetails d) {
    setState(() { _dragX += d.delta.dx; });
  }

  void _onDragEnd(DragEndDetails d) {
    _dragging = false;
    if (_dragX.abs() > 120) {
      _completeSwipe(_dragX < 0);
    } else {
      setState(() { _dragX = 0; });
    }
  }

  void _completeSwipe(bool isWaste) {
    final state = context.read<AppState>();
    if (state.reviewQueue.isEmpty) return;
    final t = state.reviewQueue.first;
    final punishment = (t.amount * 0.1);
    HapticFeedback.mediumImpact();
    final targetX = isWaste ? -1000.0 : 1000.0;
    final startX = _dragX;
    final animation = Tween<double>(begin: startX, end: targetX).animate(
      CurvedAnimation(parent: _swipeCtrl, curve: Curves.easeOut),
    );
    animation.addListener(() => setState(() => _dragX = animation.value));
    _swipeCtrl.forward(from: 0).then((_) {
      state.swipeTransaction(t, isWaste);
      setState(() {
        _dragX = 0;
        _showResult = true;
        _lastWaste = isWaste;
        _lastPunishment = punishment;
        _lastMerchant = t.merchant;
      });
      Future.delayed(const Duration(milliseconds: 1800), () {
        if (mounted) setState(() => _showResult = false);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final queue = state.reviewQueue;

    if (queue.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.auto_awesome, color: AppTheme.necessary, size: 64),
            const SizedBox(height: 24),
            const Text('All Caught Up!', style: TextStyle(color: AppTheme.textPrimary, fontSize: 30, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('No transactions to review', style: TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 32),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              GestureDetector(
                onTap: () => widget.onNavigate(1),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  decoration: BoxDecoration(gradient: AppTheme.indigoPurple, borderRadius: BorderRadius.circular(16)),
                  child: const Text('Import More', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => widget.onNavigate(0),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                  decoration: BoxDecoration(gradient: AppTheme.purplePink, borderRadius: BorderRadius.circular(16)),
                  child: const Text('Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16)),
                ),
              ),
            ]),
          ],
        ),
      );
    }

    return Stack(
      children: [
        Column(
          children: [
            const SizedBox(height: 24),
            const Text('Review Purchase', style: TextStyle(color: AppTheme.textPrimary, fontSize: 30, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('${queue.length} transaction${queue.length != 1 ? 's' : ''} left',
                style: const TextStyle(color: AppTheme.textSecondary)),
            const SizedBox(height: 32),

            // Card stack
            Expanded(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Background card
                  if (queue.length > 1)
                    Transform.scale(
                      scale: 0.94,
                      child: Opacity(
                        opacity: 0.6,
                        child: _buildCardContent(queue[1], dragX: 0, opacity: 1),
                      ),
                    ),
                  // Top card
                  GestureDetector(
                    onHorizontalDragStart: _onDragStart,
                    onHorizontalDragUpdate: _onDragUpdate,
                    onHorizontalDragEnd: _onDragEnd,
                    child: Transform.translate(
                      offset: Offset(_dragX, 0),
                      child: Transform.rotate(
                        angle: _dragX * 0.0008,
                        child: _buildCardContent(
                          queue.first,
                          dragX: _dragX,
                          opacity: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Hint buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _hintButton(isWaste: true, onTap: () => _completeSwipe(true)),
                  _hintButton(isWaste: false, onTap: () => _completeSwipe(false)),
                ],
              ),
            ),
          ],
        ),

        // Result overlay
        if (_showResult) _buildResultOverlay(),
      ],
    );
  }

  Widget _buildCardContent(Transaction t, {required double dragX, required double opacity}) {
    final wasteOpacity = ((-dragX) / 200).clamp(0.0, 0.8);
    final necOpacity = (dragX / 200).clamp(0.0, 0.8);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Stack(
        children: [
          // Glow effects
          if (wasteOpacity > 0)
            Positioned.fill(child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: AppTheme.waste.withOpacity(wasteOpacity), blurRadius: 60, spreadRadius: 10)],
              ),
            )),
          if (necOpacity > 0)
            Positioned.fill(child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: AppTheme.necessary.withOpacity(necOpacity), blurRadius: 60, spreadRadius: 10)],
              ),
            )),
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF18181B), Color(0xFF000000)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.7), blurRadius: 60, offset: const Offset(0, 25))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(child: SourceChip(source: t.source)),
                const SizedBox(height: 24),
                Text('₹${t.amount.toStringAsFixed(0)}',
                    style: const TextStyle(color: AppTheme.textPrimary, fontSize: 56, fontWeight: FontWeight.w700, height: 1)),
                const SizedBox(height: 8),
                Text(t.merchant, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 18), textAlign: TextAlign.center),
                const SizedBox(height: 4),
                Text(t.date, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(999), border: Border.all(color: Colors.white24)),
                  child: Text(t.category, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 14)),
                ),
                const SizedBox(height: 28),
                const Divider(color: Colors.white12),
                const SizedBox(height: 16),
                const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text('← Waste', style: TextStyle(color: AppTheme.waste, fontWeight: FontWeight.w500, fontSize: 14)),
                  Text('SWIPE TO DECIDE', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                  Text('Necessary →', style: TextStyle(color: AppTheme.necessary, fontWeight: FontWeight.w500, fontSize: 14)),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hintButton({required bool isWaste, required VoidCallback onTap}) {
    final color = isWaste ? AppTheme.waste : AppTheme.necessary;
    final icon = isWaste ? Icons.trending_down : Icons.trending_up;
    final label = isWaste ? 'Wasteful' : 'Necessary';
    final sub = isWaste ? '10% to vault' : 'Good choice!';
    return GestureDetector(
      onTap: onTap,
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.5), width: 2),
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        const SizedBox(height: 8),
        Text(label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w600)),
        Text(sub, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
      ]),
    );
  }

  Widget _buildResultOverlay() {
    final color = _lastWaste ? AppTheme.waste : AppTheme.necessary;
    final icon = _lastWaste ? Icons.trending_down : Icons.trending_up;
    final title = _lastWaste ? 'Wasteful Spending!' : 'Good Decision!';
    final sub = _lastWaste ? '₹${_lastPunishment.toStringAsFixed(0)} moved to vault' : 'Necessary expense tracked';

    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.8, end: 1.0),
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Container(
            margin: const EdgeInsets.all(32),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: color.withOpacity(0.5), width: 2),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 40)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: color, size: 64),
                const SizedBox(height: 16),
                Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 26, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(sub, style: TextStyle(color: color, fontSize: 18, fontWeight: FontWeight.w600)),
                if (_lastWaste) ...[
                  const SizedBox(height: 8),
                  const Text('Punishment savings locked 🔒', style: TextStyle(color: AppTheme.vaultGold, fontSize: 14)),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
