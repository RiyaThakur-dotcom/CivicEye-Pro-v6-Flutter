import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme.dart';
import '../models/models.dart';

// ─── Glassmorphic Card ───────────────────────────────────────────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final Color? borderColor;
  final EdgeInsets? padding;
  final VoidCallback? onTap;
  final double radius;

  const GlassCard({super.key, required this.child, this.borderColor, this.padding, this.onTap, this.radius = 16});

  @override
  Widget build(BuildContext context) {
    final color = borderColor ?? AppColors.border;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: color.withOpacity(0.4), width: 1),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 8, offset: const Offset(0, 4))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Padding(padding: padding ?? const EdgeInsets.all(16), child: child),
        ),
      ),
    );
  }
}

// ─── Primary Button ──────────────────────────────────────────────────────────
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color? color;
  final IconData? icon;

  const PrimaryButton({super.key, required this.label, this.onPressed, this.loading = false, this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    final bg = color ?? AppColors.primary;
    return SizedBox(
      width: double.infinity, height: 52,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: bg, foregroundColor: Colors.white,
          disabledBackgroundColor: bg.withOpacity(0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), elevation: 0,
        ),
        child: loading
            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
            : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
                Text(label, style: GoogleFonts.nunito(fontWeight: FontWeight.w700, fontSize: 15)),
              ]),
      ),
    );
  }
}

// ─── Input Field ─────────────────────────────────────────────────────────────
class CivicField extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final bool obscure;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int maxLines;
  final Widget? suffix;
  final String? Function(String?)? validator;
  final void Function(String)? onSubmitted;

  const CivicField({super.key, required this.label, required this.controller, this.hint, this.obscure = false, this.keyboardType, this.maxLength, this.maxLines = 1, this.suffix, this.validator, this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
      const SizedBox(height: 6),
      TextFormField(
        controller: controller, obscureText: obscure, keyboardType: keyboardType,
        maxLength: maxLength, maxLines: maxLines, validator: validator, onFieldSubmitted: onSubmitted,
        style: const TextStyle(color: AppColors.white, fontSize: 15),
        decoration: InputDecoration(hintText: hint, counterText: '', suffixIcon: suffix, contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
      ),
    ]);
  }
}

// ─── FIXED Stat Card — NO OVERFLOW ───────────────────────────────────────────
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const StatCard({super.key, required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.35), width: 1),
      ),
      child: Row(children: [
        Container(
          width: 38, height: 38,
          decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
          child: Icon(icon, color: color, size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(value, style: GoogleFonts.nunito(color: color, fontSize: 22, fontWeight: FontWeight.w800, height: 1.0)),
            const SizedBox(height: 2),
            Text(label, style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 10, fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        )),
      ]),
    );
  }
}

// ─── Level Badge ─────────────────────────────────────────────────────────────
class LevelBadge extends StatelessWidget {
  final String level;
  const LevelBadge({super.key, required this.level});

  Color get _color {
    switch (level) {
      case 'Critical': return AppColors.danger;
      case 'High': return AppColors.warning;
      case 'Medium': return AppColors.accent;
      default: return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: _color.withOpacity(0.15), borderRadius: BorderRadius.circular(6), border: Border.all(color: _color.withOpacity(0.4))),
      child: Text(level, style: GoogleFonts.nunito(color: _color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

// ─── Score Ring ──────────────────────────────────────────────────────────────
class ScoreRing extends StatelessWidget {
  final double score;
  final double size;
  const ScoreRing({super.key, required this.score, this.size = 72});

  Color get _color {
    if (score >= 85) return AppColors.danger;
    if (score >= 70) return AppColors.warning;
    if (score >= 55) return AppColors.accent;
    return AppColors.success;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size,
      child: Stack(alignment: Alignment.center, children: [
        CircularProgressIndicator(value: score / 100, strokeWidth: 5, backgroundColor: AppColors.border, valueColor: AlwaysStoppedAnimation(_color)),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${score.toInt()}', style: GoogleFonts.nunito(color: _color, fontSize: size * 0.24, fontWeight: FontWeight.w800)),
          Text('SCORE', style: GoogleFonts.nunito(color: AppColors.grey, fontSize: size * 0.1)),
        ]),
      ]),
    );
  }
}

// ─── Complaint Card ──────────────────────────────────────────────────────────
class ComplaintCard extends StatelessWidget {
  final ComplaintModel complaint;
  final VoidCallback? onTap;
  const ComplaintCard({super.key, required this.complaint, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      borderColor: complaint.levelColor,
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Text(complaint.id, style: GoogleFonts.spaceMono(color: AppColors.accent, fontSize: 11, fontWeight: FontWeight.w700))),
          LevelBadge(level: complaint.level),
          if (complaint.corrupt) ...[
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: AppColors.purple.withOpacity(0.2), borderRadius: BorderRadius.circular(4), border: Border.all(color: AppColors.purple.withOpacity(0.5))),
              child: Text('⚠ CORRUPT', style: GoogleFonts.nunito(color: AppColors.purple, fontSize: 9, fontWeight: FontWeight.w700)),
            ),
          ],
        ]),
        const SizedBox(height: 8),
        Text(complaint.issue, maxLines: 2, overflow: TextOverflow.ellipsis, style: GoogleFonts.nunito(color: AppColors.white, fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.business_outlined, size: 12, color: AppColors.grey),
          const SizedBox(width: 4),
          Text(complaint.dept, style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 11)),
          const Spacer(),
          _statusChip(complaint.status),
          const SizedBox(width: 8),
          Text(complaint.timeAgo, style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 11)),
        ]),
      ]),
    );
  }

  Widget _statusChip(String status) {
    Color c;
    switch (status) {
      case 'Resolved': c = AppColors.success; break;
      case 'Escalated': c = AppColors.danger; break;
      case 'Assigned': c = AppColors.accent; break;
      default: c = AppColors.grey;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(4)),
      child: Text(status, style: GoogleFonts.nunito(color: c, fontSize: 10, fontWeight: FontWeight.w600)),
    );
  }
}

// ─── Section Header ───────────────────────────────────────────────────────────
class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;
  const SectionHeader({super.key, required this.title, this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: GoogleFonts.nunito(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w800)),
        if (subtitle != null) Text(subtitle!, style: GoogleFonts.nunito(color: AppColors.grey, fontSize: 12)),
      ])),
      if (action != null) action!,
    ]);
  }
}

// ─── Empty State ─────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final String message;
  final IconData icon;
  const EmptyState({super.key, required this.message, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) {
    return Center(child: Padding(padding: const EdgeInsets.all(32), child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 56, color: AppColors.textDim),
      const SizedBox(height: 16),
      Text(message, textAlign: TextAlign.center, style: GoogleFonts.nunito(color: AppColors.textDim, fontSize: 14)),
    ])));
  }
}
