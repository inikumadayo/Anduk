import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'cozy_sheet_shell.dart';

/// Satu opsi untuk [CozyDropdownField].
class CozyDropdownOption<T> {
  const CozyDropdownOption({
    required this.value,
    required this.label,
    this.subtitle,
  });

  final T value;
  final String label;
  final String? subtitle;
}

/// Pengganti `DropdownButtonFormField` bawaan dengan gaya Palet C (*Sand & Warm Ink*):
/// - Tampilan field selaras `InputDecorationTheme` (fill `subtle`, radius `14dp`, chevron lembut).
/// - Membuka pemilih `CozySheetBody` yang lapang, bebas potongan teks, dan otomatis
///   menyertakan kolom cari cepat ketika jumlah pilihan banyak (>= 8 item).
class CozyDropdownField<T> extends StatelessWidget {
  const CozyDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
    this.sheetSubtitle,
    this.validator,
    this.searchable,
    this.enabled = true,
  });

  final String label;
  final T? value;
  final List<CozyDropdownOption<T>> options;
  final ValueChanged<T?>? onChanged;
  final String? hint;
  final String? sheetSubtitle;
  final FormFieldValidator<T>? validator;
  final bool? searchable;
  final bool enabled;

  CozyDropdownOption<T>? get _selectedOption {
    for (final opt in options) {
      if (opt.value == value) return opt;
    }
    return null;
  }

  Future<void> _openPicker(
    BuildContext context,
    FormFieldState<T> fieldState,
  ) async {
    if (!enabled || onChanged == null) return;
    FocusScope.of(context).unfocus();

    final result = await showModalBottomSheet<_PickerSelection<T>>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _CozyDropdownPickerSheet<T>(
        title: label,
        subtitle: sheetSubtitle,
        selectedValue: value,
        options: options,
        searchable: searchable ?? options.length >= 8,
      ),
    );

    if (result != null) {
      fieldState.didChange(result.value);
      onChanged?.call(result.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final selected = _selectedOption;
    final hasValue = selected != null;

    return FormField<T>(
      initialValue: value,
      validator: validator,
      builder: (fieldState) {
        return InkWell(
          onTap: enabled && onChanged != null
              ? () => _openPicker(context, fieldState)
              : null,
          borderRadius: BorderRadius.circular(14),
          child: InputDecorator(
            isEmpty: !hasValue,
            decoration: InputDecoration(
              labelText: label,
              hintText: hint,
              errorText: fieldState.errorText,
              suffixIcon: Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 22,
                color: enabled ? c.textMuted : c.textTertiary,
              ),
              contentPadding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            ),
            child: Text(
              selected?.label ?? (hint ?? ''),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: hasValue
                        ? (enabled ? c.textPrimary : c.textMuted)
                        : c.textMuted,
                    fontWeight: hasValue ? FontWeight.w500 : FontWeight.w400,
                  ),
            ),
          ),
        );
      },
    );
  }
}

class _PickerSelection<T> {
  const _PickerSelection(this.value);
  final T value;
}

class _CozyDropdownPickerSheet<T> extends StatefulWidget {
  const _CozyDropdownPickerSheet({
    required this.title,
    required this.subtitle,
    required this.selectedValue,
    required this.options,
    required this.searchable,
  });

  final String title;
  final String? subtitle;
  final T? selectedValue;
  final List<CozyDropdownOption<T>> options;
  final bool searchable;

  @override
  State<_CozyDropdownPickerSheet<T>> createState() =>
      _CozyDropdownPickerSheetState<T>();
}

class _CozyDropdownPickerSheetState<T>
    extends State<_CozyDropdownPickerSheet<T>> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.options
        : widget.options
            .where(
              (o) =>
                  o.label.toLowerCase().contains(q) ||
                  (o.subtitle?.toLowerCase().contains(q) ?? false),
            )
            .toList();

    return CozySheetBody(
      title: widget.title,
      subtitle: widget.subtitle,
      scrollable: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.62,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.searchable) ...[
              TextField(
                controller: _searchCtrl,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Cari ${widget.title.toLowerCase()}...',
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: c.textMuted,
                  ),
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (filtered.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  'Tidak ada pilihan yang cocok.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 4),
                  itemBuilder: (ctx, index) {
                    final opt = filtered[index];
                    final selected = opt.value == widget.selectedValue;
                    return Material(
                      color: selected ? c.accentSoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => Navigator.of(ctx)
                            .pop(_PickerSelection<T>(opt.value)),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      opt.label,
                                      style: Theme.of(ctx)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            color: selected
                                                ? c.accent
                                                : c.textPrimary,
                                            fontWeight: selected
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                          ),
                                    ),
                                    if (opt.subtitle != null &&
                                        opt.subtitle!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        opt.subtitle!,
                                        style: Theme.of(ctx).textTheme.bodySmall,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (selected) ...[
                                const SizedBox(width: 10),
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: c.accent,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
