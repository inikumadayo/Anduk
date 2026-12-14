import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Indikator pegangan (drag handle) halus seragam untuk seluruh Bottom Sheet.
class CozyDragHandle extends StatelessWidget {
  const CozyDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return Center(
      child: Container(
        width: 38,
        height: 4,
        margin: const EdgeInsets.only(top: 10, bottom: 14),
        decoration: BoxDecoration(
          color: c.border,
          borderRadius: BorderRadius.circular(100),
        ),
      ),
    );
  }
}

/// Header standar Bottom Sheet dengan padding simetris 20dp dan jarak title-subtitle lega.
class CozySheetHeader extends StatelessWidget {
  const CozySheetHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Pembungkus standar untuk modal Bottom Sheet:
/// - `SafeArea(top: false)` mencegah celah kosong ganda di atas.
/// - Drag handle + Header konsisten + Divider halus + padding simetris 20dp.
class CozySheetBody extends StatelessWidget {
  const CozySheetBody({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    required this.child,
    this.scrollable = true,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    final bodyContent = Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, bottomInset + 20),
      child: child,
    );

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CozyDragHandle(),
          CozySheetHeader(
            title: title,
            subtitle: subtitle,
            trailing: trailing,
          ),
          Divider(height: 1, thickness: 1, color: c.border),
          if (scrollable)
            Flexible(
              child: SingleChildScrollView(child: bodyContent),
            )
          else
            bodyContent,
        ],
      ),
    );
  }
}

/// Tombol ikon tonal seragam (`40×40 dp`, radius `12 dp`) untuk aksi Print, Upload, Edit, dsb.
/// Mencegah ikon melayang polos atau menempel ke tepi layar.
class CozyIconButton extends StatelessWidget {
  const CozyIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.accent = false,
    this.size = 40,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final bg = accent ? c.accentSoft : c.subtle;
    final fg = accent ? c.accent : c.textPrimary;

    final btn = Material(
      color: onPressed == null ? c.subtle.withValues(alpha: 0.5) : bg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            size: 20,
            color: onPressed == null ? c.textTertiary : fg,
          ),
        ),
      ),
    );

    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: btn);
    }
    return btn;
  }
}
