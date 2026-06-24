import 'package:flutter/material.dart';
import '../theme.dart';
import '../models/transaction.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final Color? tint;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final Border? border;

  const GlassCard({
    super.key,
    required this.child,
    this.tint,
    this.padding,
    this.onTap,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: padding ?? const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: tint ?? AppTheme.glass,
          borderRadius: BorderRadius.circular(24),
          border: border ?? Border.all(color: AppTheme.border, width: 1),
        ),
        child: child,
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final double height;

  const GradientButton({
    super.key,
    required this.label,
    this.onTap,
    this.gradient,
    this.height = 56,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: onTap != null
              ? (gradient ?? AppTheme.purplePink)
              : null,
          color: onTap == null ? const Color(0xFF1F2937) : null,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            color: onTap != null ? Colors.white : AppTheme.textMuted,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

class SourceChip extends StatelessWidget {
  final TransactionSource source;
  const SourceChip({super.key, required this.source});

  @override
  Widget build(BuildContext context) {
    final isGpay = source == TransactionSource.gpay;
    final isPhonePe = source == TransactionSource.phonepe;
    final label = isGpay ? 'GPay' : isPhonePe ? 'PhonePe' : 'Manual';
    final color = isGpay ? AppTheme.gpayBlue : isPhonePe ? AppTheme.ppePurple : AppTheme.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class VerdictChip extends StatelessWidget {
  final TransactionVerdict verdict;
  const VerdictChip({super.key, required this.verdict});

  @override
  Widget build(BuildContext context) {
    final isWaste = verdict == TransactionVerdict.waste;
    final isNec = verdict == TransactionVerdict.necessary;
    final label = isWaste ? 'Wasteful' : isNec ? 'Necessary' : 'Pending';
    final color = isWaste ? AppTheme.waste : isNec ? AppTheme.necessary : AppTheme.vaultGold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  const SectionHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 16)),
        if (subtitle != null)
          Text(subtitle!, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
      ],
    );
  }
}
