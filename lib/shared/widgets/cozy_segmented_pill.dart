import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

class CozySegmentItem<T> {
  const CozySegmentItem({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

/// Toggle pill 1-baris bergaya Cozy Editorial (Single-Line Pill Guard).
class CozySegmentedPill<T> extends StatelessWidget {
  const CozySegmentedPill({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.expand = false,
  });

  final List<CozySegmentItem<T>> items;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: items.map((item) {
          final isSelected = item.value == selected;
          final child = GestureDetector(
            onTap: () => onChanged(item.value),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.symmetric(
                horizontal: expand ? 12 : 14,
                vertical: expand ? 9 : 6,
              ),
              decoration: BoxDecoration(
                color: isSelected ? c.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(100),
                border: isSelected
                    ? Border.all(color: c.border, width: 0.8)
                    : null,
              ),
              alignment: Alignment.center,
              child: Text(
                item.label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: expand ? 13 : 12.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? c.textPrimary : c.textSecondary,
                ),
              ),
            ),
          );
          return expand ? Expanded(child: child) : child;
        }).toList(),
      ),
    );
  }
}
