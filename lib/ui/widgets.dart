import 'package:flutter/material.dart';
import '../core/app_colors.dart';

// ── Section header label ───────────────────────────────────────────────────────
class SectionLabel extends StatelessWidget {
  final String text;
  final EdgeInsetsGeometry padding;
  const SectionLabel(this.text,
      {super.key, this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 8)});

  @override
  Widget build(BuildContext context) => Padding(
    padding: padding,
    child: Text(text.toUpperCase(),
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        )),
  );
}

// ── Dark card container ────────────────────────────────────────────────────────
class DarkCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  const DarkCard({
    super.key,
    required this.child,
    this.margin = const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) => Container(
    margin: margin,
    padding: padding,
    decoration: BoxDecoration(
      color: AppColors.bgCard,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border, width: 0.5),
    ),
    child: child,
  );
}

// ── Gradient accent card (e.g. attendance hero) ───────────────────────────────
class AccentCard extends StatelessWidget {
  final Widget child;
  const AccentCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xFF0F6E56), Color(0xFF1D9E75)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );
}

// ── Status chip ───────────────────────────────────────────────────────────────
enum ChipStatus { green, amber, red, purple, blue }

class StatusChip extends StatelessWidget {
  final String label;
  final ChipStatus status;
  const StatusChip(this.label, {super.key, this.status = ChipStatus.green});

  @override
  Widget build(BuildContext context) {
    final colors = {
      ChipStatus.green:  [AppColors.bgAccent,  AppColors.light],
      ChipStatus.amber:  [AppColors.warningBg, AppColors.warning],
      ChipStatus.red:    [AppColors.dangerBg,  AppColors.danger],
      ChipStatus.purple: [AppColors.purpleBg,  AppColors.purple],
      ChipStatus.blue:   [AppColors.infoBg,    AppColors.info],
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors[status]![0] as Color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: TextStyle(
            color: colors[status]![1] as Color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          )),
    );
  }
}

// ── Progress bar ─────────────────────────────────────────────────────────────
class AttendanceBar extends StatelessWidget {
  final double percent; // 0–1
  const AttendanceBar(this.percent, {super.key});

  Color get _color {
    if (percent >= 0.80) return AppColors.primary;
    if (percent >= 0.70) return AppColors.warning;
    return AppColors.dangerMid;
  }

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(8),
    child: LinearProgressIndicator(
      value: percent,
      backgroundColor: AppColors.border,
      valueColor: AlwaysStoppedAnimation(_color),
      minHeight: 6,
    ),
  );
}

// ── Avatar ────────────────────────────────────────────────────────────────────
class UserAvatar extends StatelessWidget {
  final String? photoUrl;
  final String initials;
  final double radius;
  const UserAvatar({
    super.key,
    this.photoUrl,
    required this.initials,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: AppColors.accent,
    backgroundImage: photoUrl != null ? NetworkImage(photoUrl!) : null,
    child: photoUrl == null
        ? Text(initials,
        style: TextStyle(
          color: AppColors.lighter,
          fontSize: radius * 0.6,
          fontWeight: FontWeight.w500,
        ))
        : null,
  );
}

// ── Loading overlay ────────────────────────────────────────────────────────────
class LoadingOverlay extends StatelessWidget {
  final String? message;
  const LoadingOverlay({super.key, this.message});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(color: AppColors.primary),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(message!,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
        ],
      ],
    ),
  );
}

// ── Empty state ────────────────────────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 52, color: AppColors.textMuted),
        const SizedBox(height: 16),
        Text(title,
            style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500)),
        if (subtitle != null) ...[
          const SizedBox(height: 6),
          Text(subtitle!,
              style: const TextStyle(color: AppColors.textMuted, fontSize: 13),
              textAlign: TextAlign.center),
        ],
      ],
    ),
  );
}