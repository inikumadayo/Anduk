import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

enum BadgeTone {
  neutral,
  terracotta,
  success,
  danger,
  warning,
}

/// Pill / Badge yang menerapkan **Single-Line Pill Guard**:
/// teks dijamin selalu 1 baris rapi (`maxLines: 1, softWrap: false`).
class SingleLineBadge extends StatelessWidget {
  const SingleLineBadge({
    super.key,
    required this.label,
    this.tone = BadgeTone.neutral,
    this.customColor,
    this.compact = false,
  });

  final String label;
  final BadgeTone tone;
  final Color? customColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final (Color bg, Color fg) = switch (customColor) {
      final Color col => (col.withValues(alpha: 0.14), col),
      null => switch (tone) {
          BadgeTone.neutral => (c.surfaceMuted, c.textSecondary),
          BadgeTone.terracotta => (c.accentSoft, c.accent),
          BadgeTone.success => (c.successSoft, c.success),
          BadgeTone.danger => (c.dangerSoft, c.danger),
          BadgeTone.warning => (c.warningSoft, c.warning),
        },
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.visible,
        style: TextStyle(
          color: fg,
          fontSize: compact ? 11 : 11.5,
          fontWeight: FontWeight.w600,
          height: 1.15,
          letterSpacing: 0.1,
        ),
      ),
    );
  }
}

/// Mengonversi kode hex warna (`#B85D43`) menjadi `Color` dengan fallback aman.
Color parseHexColor(String hex, {Color fallback = const Color(0xFFB85D43)}) {
  final cleaned = hex.trim().replaceFirst('#', '');
  if (cleaned.length == 6) {
    final val = int.tryParse('FF$cleaned', radix: 16);
    if (val != null) return Color(val);
  } else if (cleaned.length == 8) {
    final val = int.tryParse(cleaned, radix: 16);
    if (val != null) return Color(val);
  }
  return fallback;
}
