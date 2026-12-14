import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/database/daos/warga_dao.dart';
import '../../core/models/warga_filter_spec.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/age_calculator.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';
import 'warga_list_providers.dart';

/// Bottom Sheet Filter Multi-Kriteria dengan Draft State, Preset Tersimpan,
/// dan tombol hitung live `Tampilkan (N Warga)`.
class WargaFilterSheet extends ConsumerStatefulWidget {
  const WargaFilterSheet({
    super.key,
    required this.initialSpec,
  });

  final WargaFilterSpec initialSpec;

  @override
  ConsumerState<WargaFilterSheet> createState() => _WargaFilterSheetState();
}

class _WargaFilterSheetState extends ConsumerState<WargaFilterSheet> {
  late WargaFilterSpec _draft;
  late final TextEditingController _minAgeCtrl;
  late final TextEditingController _maxAgeCtrl;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialSpec;
    _minAgeCtrl = TextEditingController(
      text: _draft.minAgeYears?.toString() ?? '',
    );
    _maxAgeCtrl = TextEditingController(
      text: _draft.maxAgeYears?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _minAgeCtrl.dispose();
    _maxAgeCtrl.dispose();
    super.dispose();
  }

  void _syncAgeControllersFromDraft() {
    _minAgeCtrl.text = _draft.minAgeYears?.toString() ?? '';
    _maxAgeCtrl.text = _draft.maxAgeYears?.toString() ?? '';
  }

  Set<T> _toggleSet<T>(Set<T> source, T item) {
    final next = Set<T>.from(source);
    if (!next.remove(item)) {
      next.add(item);
    }
    return next;
  }

  Future<void> _saveCurrentAsPreset() async {
    final nameCtrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Simpan Preset Filter'),
        content: TextField(
          controller: nameCtrl,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            labelText: 'Nama Preset',
            hintText: 'Contoh: Pemilih RT 002, Lansia Bansos',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final v = nameCtrl.text.trim();
              if (v.isNotEmpty) Navigator.of(ctx).pop(v);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (name != null && name.isNotEmpty) {
      await ref.read(savedFilterPresetsProvider.notifier).addPreset(name, _draft);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Preset "$name" disimpan.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final liveCountAsync = ref.watch(draftFilterCountProvider(_draft));
    final optionsAsync = ref.watch(availableFilterOptionsProvider);
    final tagsAsync = ref.watch(allTagsProvider(TagScope.warga));
    final customPresets = ref.watch(savedFilterPresetsProvider);
    final options = optionsAsync.value ?? FilterOptionsDto.empty;

    final liveCountText = liveCountAsync.when(
      data: (n) => 'Tampilkan ($n Warga)',
      loading: () => 'Menghitung...',
      error: (_, _) => 'Terapkan Filter',
    );

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.95,
      builder: (context, scrollCtrl) {
        return Column(
          children: [
            const CozyDragHandle(),
            CozySheetHeader(
              title: 'Filter & Urutkan',
              subtitle: 'Saring daftar warga secara instan',
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CozyIconButton(
                    icon: Icons.bookmark_add_outlined,
                    tooltip: 'Simpan Preset Filter',
                    onPressed: _draft.hasAdvancedFilters
                        ? _saveCurrentAsPreset
                        : null,
                  ),
                  const SizedBox(width: 6),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _draft = _draft.resetAdvanced(keepSearch: true);
                        _syncAgeControllersFromDraft();
                      });
                    },
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      minimumSize: const Size(0, 40),
                    ),
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: c.border),

            // Body scrollable
            Expanded(
              child: ListView(
                controller: scrollCtrl,
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
                children: [
                  // 1. PRESET PINTAR & TERSIMPAN
                  const CozySectionHeader(
                    title: 'PRESET PINTAR',
                    horizontalIndent: 0,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...SavedFilterPreset.builtInPresets.map((preset) {
                        return ActionChip(
                          avatar: Icon(
                            Icons.auto_awesome_rounded,
                            size: 15,
                            color: c.accent,
                          ),
                          label: Text(
                            preset.name,
                            maxLines: 1,
                            softWrap: false,
                          ),
                          onPressed: () {
                            setState(() {
                              _draft = preset.spec.copyWith(
                                searchQuery: _draft.searchQuery,
                              );
                              _syncAgeControllersFromDraft();
                            });
                          },
                        );
                      }),
                      ...customPresets.map((preset) {
                        return InputChip(
                          avatar: Icon(
                            Icons.bookmark_rounded,
                            size: 15,
                            color: c.primary,
                          ),
                          label: Text(
                            preset.name,
                            maxLines: 1,
                            softWrap: false,
                          ),
                          onPressed: () {
                            setState(() {
                              _draft = preset.spec.copyWith(
                                searchQuery: _draft.searchQuery,
                              );
                              _syncAgeControllersFromDraft();
                            });
                          },
                          onDeleted: () {
                            ref
                                .read(savedFilterPresetsProvider.notifier)
                                .deletePreset(preset.id);
                          },
                        );
                      }),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // 2. URUTKAN
                  const CozySectionHeader(
                    title: 'URUTKAN',
                    horizontalIndent: 0,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: WargaSortOption.values.map((opt) {
                      return ChoiceChip(
                        selected: _draft.sortBy == opt,
                        showCheckmark: false,
                        label: Text(
                          WargaFilterSpec.sortLabel(opt),
                          maxLines: 1,
                          softWrap: false,
                        ),
                        onSelected: (_) {
                          setState(() => _draft = _draft.copyWith(sortBy: opt));
                        },
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 22),

                  // 3. KLASIFIKASI & HUNIAN
                  const CozySectionHeader(
                    title: 'JENIS HUNIAN',
                    horizontalIndent: 0,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      JenisHunian.tetap,
                      JenisHunian.kontrak,
                      JenisHunian.kos,
                      JenisHunian.menumpang,
                    ].map((h) {
                      return FilterChip(
                        selected: _draft.jenisHunian.contains(h),
                        label: Text(
                          JenisHunian.labelOf(h),
                          maxLines: 1,
                          softWrap: false,
                        ),
                        onSelected: (_) {
                          setState(
                            () => _draft = _draft.copyWith(
                              jenisHunian: _toggleSet(_draft.jenisHunian, h),
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),

                  // 4. WILAYAH RT / RW (Dinamis dari DB)
                  if (options.rwOptions.isNotEmpty ||
                      options.rtOptions.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    const CozySectionHeader(
                      title: 'WILAYAH RT / RW',
                      horizontalIndent: 0,
                    ),
                    if (options.rwOptions.isNotEmpty) ...[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: options.rwOptions.map((rw) {
                          return FilterChip(
                            selected: _draft.rwList.contains(rw),
                            label: Text('RW $rw', maxLines: 1, softWrap: false),
                            onSelected: (_) {
                              setState(
                                () => _draft = _draft.copyWith(
                                  rwList: _toggleSet(_draft.rwList, rw),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 8),
                    ],
                    if (options.rtOptions.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: options.rtOptions.map((rt) {
                          return FilterChip(
                            selected: _draft.rtList.contains(rt),
                            label: Text('RT $rt', maxLines: 1, softWrap: false),
                            onSelected: (_) {
                              setState(
                                () => _draft = _draft.copyWith(
                                  rtList: _toggleSet(_draft.rtList, rt),
                                ),
                              );
                            },
                          );
                        }).toList(),
                      ),
                  ],

                  const SizedBox(height: 22),

                  // 5. JENIS KELAMIN & USIA
                  const CozySectionHeader(
                    title: 'JENIS KELAMIN & USIA',
                    horizontalIndent: 0,
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ...DukcapilConstants.jenisKelamin.map((jk) {
                        return FilterChip(
                          selected: _draft.jenisKelamin.contains(jk),
                          label: Text(jk, maxLines: 1, softWrap: false),
                          onSelected: (_) {
                            setState(
                              () => _draft = _draft.copyWith(
                                jenisKelamin:
                                    _toggleSet(_draft.jenisKelamin, jk),
                              ),
                            );
                          },
                        );
                      }),
                      FilterChip(
                        selected: _draft.wajibKtpOnly,
                        label: const Text(
                          'Wajib KTP (≥17 Thn)',
                          maxLines: 1,
                          softWrap: false,
                        ),
                        onSelected: (v) {
                          setState(
                            () => _draft = _draft.copyWith(wajibKtpOnly: v),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: AgeCalculator.defaultCategories.map((cat) {
                      final active = _draft.ageCategoryKey == cat.key;
                      return ChoiceChip(
                        selected: active,
                        showCheckmark: false,
                        label: Text(
                          '${cat.label} (${cat.rangeLabel})',
                          maxLines: 1,
                          softWrap: false,
                        ),
                        onSelected: (_) {
                          setState(() {
                            if (active) {
                              _draft = _draft.copyWith(clearAgeCategory: true);
                            } else {
                              _draft = _draft.copyWith(
                                ageCategoryKey: cat.key,
                                clearAgeRange: true,
                              );
                              _syncAgeControllersFromDraft();
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _minAgeCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Usia Min (thn)',
                            isDense: true,
                          ),
                          onChanged: (v) {
                            final parsed = int.tryParse(v.trim());
                            setState(() {
                              _draft = _draft.copyWith(
                                clearAgeCategory: true,
                                clearAgeRange: true,
                              ).copyWith(
                                minAgeYears: parsed,
                                maxAgeYears: int.tryParse(_maxAgeCtrl.text.trim()),
                              );
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _maxAgeCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Usia Maks (thn)',
                            isDense: true,
                          ),
                          onChanged: (v) {
                            final parsed = int.tryParse(v.trim());
                            setState(() {
                              _draft = _draft.copyWith(
                                clearAgeCategory: true,
                                clearAgeRange: true,
                              ).copyWith(
                                minAgeYears: int.tryParse(_minAgeCtrl.text.trim()),
                                maxAgeYears: parsed,
                              );
                            });
                          },
                        ),
                      ),
                    ],
                  ),

                  // 6. TAG KUSTOM (ATAU / DAN)
                  tagsAsync.when(
                    data: (tags) {
                      if (tags.isEmpty) return const SizedBox.shrink();
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 22),
                          Row(
                            children: [
                              const Expanded(
                                child: CozySectionHeader(
                                  title: 'TAG KUSTOM',
                                  horizontalIndent: 0,
                                ),
                              ),
                              if (_draft.tagIds.length > 1)
                                CozySegmentedPill<TagMatchMode>(
                                  selected: _draft.tagMatchMode,
                                  onChanged: (m) => setState(
                                    () => _draft = _draft.copyWith(
                                      tagMatchMode: m,
                                    ),
                                  ),
                                  items: const [
                                    CozySegmentItem(
                                      value: TagMatchMode.any,
                                      label: 'ATAU',
                                    ),
                                    CozySegmentItem(
                                      value: TagMatchMode.all,
                                      label: 'DAN',
                                    ),
                                  ],
                                ),
                            ],
                          ),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: tags.map((tag) {
                              final col = parseHexColor(tag.warna);
                              return FilterChip(
                                selected: _draft.tagIds.contains(tag.id),
                                avatar: CircleAvatar(
                                  radius: 5,
                                  backgroundColor: col,
                                ),
                                label: Text(
                                  tag.nama,
                                  maxLines: 1,
                                  softWrap: false,
                                ),
                                onSelected: (_) {
                                  setState(
                                    () => _draft = _draft.copyWith(
                                      tagIds: _toggleSet(_draft.tagIds, tag.id),
                                    ),
                                  );
                                },
                              );
                            }).toList(),
                          ),
                        ],
                      );
                    },
                    loading: () => const SizedBox.shrink(),
                    error: (_, _) => const SizedBox.shrink(),
                  ),

                  const SizedBox(height: 22),

                  // 7. DEMOGRAFI & SOSIAL (Expandable agar tidak padat)
                  const CozySectionHeader(
                    title: 'DEMOGRAFI & SOSIAL',
                    horizontalIndent: 0,
                  ),
                  CozyGroupedCard(
                    children: [
                      _FilterExpansionSection(
                        title: 'Hubungan Keluarga',
                        selectedCount: _draft.hubunganKeluarga.length,
                        options: DukcapilConstants.hubunganKeluarga,
                        selected: _draft.hubunganKeluarga,
                        onToggle: (v) => setState(
                          () => _draft = _draft.copyWith(
                            hubunganKeluarga:
                                _toggleSet(_draft.hubunganKeluarga, v),
                          ),
                        ),
                      ),
                      _FilterExpansionSection(
                        title: 'Status Perkawinan',
                        selectedCount: _draft.statusPerkawinan.length,
                        options: DukcapilConstants.statusPerkawinan,
                        selected: _draft.statusPerkawinan,
                        onToggle: (v) => setState(
                          () => _draft = _draft.copyWith(
                            statusPerkawinan:
                                _toggleSet(_draft.statusPerkawinan, v),
                          ),
                        ),
                      ),
                      _FilterExpansionSection(
                        title: 'Pendidikan',
                        selectedCount: _draft.pendidikan.length,
                        options: DukcapilConstants.pendidikan,
                        selected: _draft.pendidikan,
                        onToggle: (v) => setState(
                          () => _draft = _draft.copyWith(
                            pendidikan: _toggleSet(_draft.pendidikan, v),
                          ),
                        ),
                      ),
                      _FilterExpansionSection(
                        title: 'Pekerjaan',
                        selectedCount: _draft.pekerjaan.length,
                        options: options.pekerjaanOptions.isNotEmpty
                            ? options.pekerjaanOptions
                            : DukcapilConstants.pekerjaan,
                        selected: _draft.pekerjaan,
                        onToggle: (v) => setState(
                          () => _draft = _draft.copyWith(
                            pekerjaan: _toggleSet(_draft.pekerjaan, v),
                          ),
                        ),
                      ),
                      _FilterExpansionSection(
                        title: 'Agama',
                        selectedCount: _draft.agama.length,
                        options: DukcapilConstants.agama,
                        selected: _draft.agama,
                        onToggle: (v) => setState(
                          () => _draft = _draft.copyWith(
                            agama: _toggleSet(_draft.agama, v),
                          ),
                        ),
                      ),
                      _FilterExpansionSection(
                        title: 'Golongan Darah',
                        selectedCount: _draft.golonganDarah.length,
                        options: DukcapilConstants.golonganDarah,
                        selected: _draft.golonganDarah,
                        onToggle: (v) => setState(
                          () => _draft = _draft.copyWith(
                            golonganDarah: _toggleSet(_draft.golonganDarah, v),
                          ),
                        ),
                      ),
                      _FilterExpansionSection(
                        title: 'Kewarganegaraan',
                        selectedCount: _draft.kewarganegaraan.length,
                        options: DukcapilConstants.kewarganegaraan,
                        selected: _draft.kewarganegaraan,
                        onToggle: (v) => setState(
                          () => _draft = _draft.copyWith(
                            kewarganegaraan:
                                _toggleSet(_draft.kewarganegaraan, v),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Footer tombol live count
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border(top: BorderSide(color: c.border, width: 1)),
              ),
              child: SafeArea(
                top: false,
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(_draft),
                    child: Text(liveCountText),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterExpansionSection extends StatelessWidget {
  const _FilterExpansionSection({
    required this.title,
    required this.selectedCount,
    required this.options,
    required this.selected,
    required this.onToggle,
  });

  final String title;
  final int selectedCount;
  final List<String> options;
  final Set<String> selected;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
        title: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (selectedCount > 0)
              SingleLineBadge(
                label: '$selectedCount dipilih',
                compact: true,
                tone: BadgeTone.terracotta,
              ),
          ],
        ),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((item) {
                return FilterChip(
                  selected: selected.contains(item),
                  label: Text(item, maxLines: 1, softWrap: false),
                  onSelected: (_) => onToggle(item),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
