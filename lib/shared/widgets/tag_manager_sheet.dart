import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import 'cozy_sheet_shell.dart';
import 'single_line_badge.dart';

/// Bottom sheet untuk memilih / menetapkan Tag pada Warga atau Kartu Keluarga,
/// sekaligus membuat Tag baru secara cepat.
class TagAssignSheet extends ConsumerStatefulWidget {
  const TagAssignSheet({
    super.key,
    required this.scope,
    required this.initialTagIds,
    required this.title,
    required this.onSave,
    this.subtitle = 'Ketuk tag untuk menandai atau buat tag baru.',
    this.confirmLabel = 'Simpan Tag',
    this.allowQuickCreate = true,
    this.requireNonEmpty = false,
  });

  final String scope; // 'warga' | 'kk'
  final Set<int> initialTagIds;
  final String title;
  final Future<void> Function(List<int> selectedIds) onSave;
  final String subtitle;
  final String confirmLabel;
  final bool allowQuickCreate;
  final bool requireNonEmpty;

  @override
  ConsumerState<TagAssignSheet> createState() => _TagAssignSheetState();
}

class _TagAssignSheetState extends ConsumerState<TagAssignSheet> {
  late Set<int> _selectedIds;
  final _newTagCtrl = TextEditingController();
  String _selectedColorHex = DukcapilConstants.tagColorPalette.first;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedIds = Set<int>.from(widget.initialTagIds);
  }

  @override
  void dispose() {
    _newTagCtrl.dispose();
    super.dispose();
  }

  Future<void> _createQuickTag() async {
    final name = _newTagCtrl.text.trim();
    if (name.isEmpty) return;
    try {
      final id = await ref.read(tagDaoProvider).createTag(
            nama: name,
            warna: _selectedColorHex,
            scope: widget.scope,
          );
      _newTagCtrl.clear();
      setState(() => _selectedIds.add(id));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Tag "$name" sudah ada atau gagal dibuat.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final tagsAsync = ref.watch(allTagsProvider(widget.scope));

    return CozySheetBody(
      title: widget.title,
      subtitle: widget.subtitle,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          tagsAsync.when(
              data: (tags) {
                if (tags.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(
                      'Belum ada tag untuk ${widget.scope == TagScope.kk ? "Kartu Keluarga" : "Warga"}.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  );
                }
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: tags.map((tag) {
                    final active = _selectedIds.contains(tag.id);
                    final col = parseHexColor(tag.warna);
                    return FilterChip(
                      selected: active,
                      onSelected: (v) {
                        setState(() {
                          if (v) {
                            _selectedIds.add(tag.id);
                          } else {
                            _selectedIds.remove(tag.id);
                          }
                        });
                      },
                      avatar: CircleAvatar(
                        radius: 5,
                        backgroundColor: col,
                      ),
                      label: Text(
                        tag.nama,
                        maxLines: 1,
                        softWrap: false,
                      ),
                    );
                  }).toList(),
                );
              },
              loading: () => const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
              error: (err, _) => Text('Gagal memuat tag: $err'),
            ),
            if (widget.allowQuickCreate) ...[
              const SizedBox(height: 18),
              Divider(color: c.border, height: 1),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newTagCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Tambah tag baru (mis. Lansia, Bansos)',
                        isDense: true,
                      ),
                      textCapitalization: TextCapitalization.words,
                      onSubmitted: (_) => _createQuickTag(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    onPressed: _createQuickTag,
                    icon: const Icon(Icons.add_rounded),
                    tooltip: 'Buat Tag',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: DukcapilConstants.tagColorPalette.map((hex) {
                    final col = parseHexColor(hex);
                    final isPicked = hex == _selectedColorHex;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedColorHex = hex),
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: col,
                            shape: BoxShape.circle,
                            border: isPicked
                                ? Border.all(color: c.textPrimary, width: 2.5)
                                : null,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
            const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving || (widget.requireNonEmpty && _selectedIds.isEmpty)
                ? null
                : () async {
                    setState(() => _saving = true);
                    await widget.onSave(_selectedIds.toList());
                    if (context.mounted) Navigator.of(context).pop();
                  },
            child: Text(_saving ? 'Menyimpan...' : widget.confirmLabel),
          ),
        ],
      ),
    );
  }
}
