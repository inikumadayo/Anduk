import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'single_line_badge.dart';

/// Kartu terkelompok bergaya Cozy Editorial: radius 24dp, border tipis 1px, tanpa bayangan.
class CozyGroupedCard extends StatelessWidget {
  const CozyGroupedCard({
    super.key,
    required this.children,
    this.padding = EdgeInsets.zero,
    this.showDividers = true,
    this.dividerIndent = 20,
    this.backgroundColor,
    this.borderColor,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry padding;
  final bool showDividers;
  final double dividerIndent;
  final Color? backgroundColor;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final items = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (showDividers && i < children.length - 1) {
        items.add(
          Divider(
            height: 1,
            thickness: 1,
            indent: dividerIndent,
            endIndent: 0,
            color: c.border,
          ),
        );
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? c.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor ?? c.border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: items,
        ),
      ),
    );
  }
}

/// Judul seksi lembut dengan jarak bernapas editorial.
class CozySectionHeader extends StatelessWidget {
  const CozySectionHeader({
    super.key,
    required this.title,
    this.trailing,
    this.horizontalIndent = 4,
  });

  final String title;
  final Widget? trailing;
  final double horizontalIndent;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return Padding(
      padding: EdgeInsets.only(
        left: horizontalIndent,
        right: horizontalIndent,
        bottom: 10,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: c.textSecondary,
                    letterSpacing: 0.4,
                  ),
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Baris menu / informasi bersih di dalam `CozyGroupedCard`.
class CozyActionTile extends StatelessWidget {
  const CozyActionTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconBg,
    this.iconColor,
    this.badgeText,
    this.badgeTone = BadgeTone.neutral,
    this.trailingText,
    this.onTap,
    this.showChevron = true,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconBg;
  final Color? iconColor;
  final String? badgeText;
  final BadgeTone badgeTone;
  final String? trailingText;
  final VoidCallback? onTap;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Row(
          children: [
            if (icon != null) ...[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg ?? c.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 20,
                  color: iconColor ?? c.primary,
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: onTap == null ? c.textSecondary : c.textPrimary,
                        ),
                  ),
                  if (subtitle != null && subtitle!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ],
              ),
            ),
            if (badgeText != null) ...[
              const SizedBox(width: 10),
              SingleLineBadge(label: badgeText!, tone: badgeTone),
            ],
            if (trailingText != null) ...[
              const SizedBox(width: 10),
              Text(
                trailingText!,
                maxLines: 1,
                softWrap: false,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: c.textPrimary,
                    ),
              ),
            ],
            if (showChevron && onTap != null) ...[
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: c.textTertiary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
