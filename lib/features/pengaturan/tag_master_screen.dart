import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';

/// Halaman Kelola Master Tag untuk Warga & Kartu Keluarga.
class TagMasterScreen extends ConsumerStatefulWidget {
  const TagMasterScreen({super.key});

  @override
  ConsumerState<TagMasterScreen> createState() => _TagMasterScreenState();
}

class _TagMasterScreenState extends ConsumerState<TagMasterScreen> {
  String _scope = TagScope.warga;

  Future<void> _openEditor({TagRow? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.nama ?? '');
    var selectedHex = existing?.warna ?? DukcapilConstants.tagColorPalette.first;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(existing == null ? 'Buat Tag Baru' : 'Edit Tag'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                autofocus: true,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Nama Tag',
                  hintText: 'Contoh: Lansia, Penerima Bansos',
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Pilih Warna',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: DukcapilConstants.tagColorPalette.map((hex) {
                  final col = parseHexColor(hex);
                  final isPicked = hex == selectedHex;
                  return GestureDetector(
                    onTap: () => setState(() => selectedHex = hex),
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: col,
                        shape: BoxShape.circle,
                        border: isPicked
                            ? Border.all(
                                color: ctx.cozy.textPrimary,
                                width: 2.5,
                              )
                            : null,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  Navigator.of(ctx).pop(true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      try {
        if (existing == null) {
          await ref.read(tagDaoProvider).createTag(
                nama: nameCtrl.text.trim(),
                warna: selectedHex,
                scope: _scope,
              );
        } else {
          await ref.read(tagDaoProvider).updateTag(
                id: existing.id,
                nama: nameCtrl.text.trim(),
                warna: selectedHex,
              );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menyimpan tag: $e')),
          );
        }
      }
    }
  }

  Future<void> _confirmDelete(TagRow tag) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tag?'),
        content: Text(
          'Tag "${tag.nama}" akan dilepas dari semua data yang menggunakannya.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: context.cozy.danger),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(tagDaoProvider).deleteTag(tag.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tagsAsync = ref.watch(allTagsProvider(_scope));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Master Tag'),
        actions: [
          CozyIconButton(
            onPressed: () => _openEditor(),
            icon: Icons.add_rounded,
            tooltip: 'Buat Tag',
            accent: true,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: CozySegmentedPill<String>(
              expand: true,
              selected: _scope,
              onChanged: (v) => setState(() => _scope = v),
              items: const [
                CozySegmentItem(value: TagScope.warga, label: 'Tag Warga'),
                CozySegmentItem(value: TagScope.kk, label: 'Tag KK'),
              ],
            ),
          ),
          Expanded(
            child: tagsAsync.when(
              loading: () => const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (err, _) => CozyEmptyState(
                icon: Icons.error_outline_rounded,
                title: 'Gagal memuat tag',
                subtitle: '$err',
              ),
              data: (tags) {
                if (tags.isEmpty) {
                  return CozyEmptyState(
                    icon: Icons.label_outline_rounded,
                    title: 'Belum ada tag',
                    subtitle:
                        'Buat tag untuk memudahkan pengelompokan warga atau keluarga seperti Lansia, Bansos, atau Pengurus RT.',
                    actionLabel: 'Buat Tag Pertama',
                    onAction: () => _openEditor(),
                  );
                }

                return ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  children: [
                    CozyGroupedCard(
                      children: tags.map((tag) {
                        final col = parseHexColor(tag.warna);
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            radius: 10,
                            backgroundColor: col,
                          ),
                          title: Text(
                            tag.nama,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: () => _openEditor(existing: tag),
                                icon: const Icon(Icons.edit_outlined, size: 19),
                              ),
                              IconButton(
                                onPressed: () => _confirmDelete(tag),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 19,
                                  color: context.cozy.danger,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
