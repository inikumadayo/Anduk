import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/database/app_database.dart';
import '../../core/database/daos/surat_dao.dart';
import '../../core/database/daos/warga_dao.dart';
import '../../core/providers/app_providers.dart';
import '../../core/services/docx_template_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/single_line_badge.dart';

final _templatesStreamProvider =
    StreamProvider.autoDispose<List<DocxTemplateRow>>((ref) {
  return ref.watch(suratDaoProvider).watchTemplates();
});

final _registerSearchProvider =
    NotifierProvider<_RegisterSearchNotifier, String>(
  _RegisterSearchNotifier.new,
);

class _RegisterSearchNotifier extends Notifier<String> {
  @override
  String build() => '';
  void set(String v) => state = v;
}

final _logSuratStreamProvider =
    StreamProvider.autoDispose<List<LogSuratRow>>((ref) {
  final q = ref.watch(_registerSearchProvider);
  return ref.watch(suratDaoProvider).watchLogSurat(searchQuery: q);
});

/// Halaman Pusat Multi-Template Word (`.docx`) & Buku Register Surat Keluar.
class SuratCenterScreen extends ConsumerStatefulWidget {
  const SuratCenterScreen({super.key});

  @override
  ConsumerState<SuratCenterScreen> createState() => _SuratCenterScreenState();
}

class _SuratCenterScreenState extends ConsumerState<SuratCenterScreen> {
  int _tab = 0;

  Future<void> _uploadTemplate() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['docx'],
    );
    if (file == null) return;
    final bytes = await file.readAsBytes();

    try {
      final placeholders = await DocxTemplateService.scanPlaceholders(bytes);
      final nameCtrl = TextEditingController(
        text: file.name.replaceAll(RegExp(r'\.docx$', caseSensitive: false), ''),
      );
      var kategori = 'umum';

      if (!mounted) return;
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setState) => AlertDialog(
            title: const Text('Simpan Template Surat'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nama Template',
                      hintText: 'Contoh: Surat Pengantar RT',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: kategori,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: const [
                      DropdownMenuItem(value: 'umum', child: Text('Umum / Pengantar')),
                      DropdownMenuItem(value: 'domisili', child: Text('Domisili')),
                      DropdownMenuItem(value: 'kematian', child: Text('Kematian')),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => kategori = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Terdeteksi ${placeholders.length} placeholder:',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: placeholders
                        .take(12)
                        .map(
                          (ph) => SingleLineBadge(
                            label: '{$ph}',
                            compact: true,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Simpan Template'),
              ),
            ],
          ),
        ),
      );

      if (confirmed == true) {
        final savedPath = await DocxTemplateService.saveTemplateToLocalStorage(
          bytes,
          file.name,
        );
        await ref.read(suratDaoProvider).insertTemplate(
              namaTemplate: nameCtrl.text.trim().isEmpty
                  ? file.name
                  : nameCtrl.text.trim(),
              kategori: kategori,
              filePath: savedPath,
              placeholdersJson: jsonEncode(placeholders),
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Template .docx berhasil disimpan.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memindai template .docx: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Surat & Register'),
        actions: [
          if (_tab == 0)
            IconButton(
              onPressed: _uploadTemplate,
              icon: const Icon(Icons.upload_file_outlined),
              tooltip: 'Unggah Template .docx',
            )
          else
            IconButton(
              onPressed: () => context.push('/report?type=registerSurat'),
              icon: const Icon(Icons.print_outlined),
              tooltip: 'Cetak Register Surat',
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
            child: CozySegmentedPill<int>(
              expand: true,
              selected: _tab,
              onChanged: (v) => setState(() => _tab = v),
              items: const [
                CozySegmentItem(value: 0, label: 'Template .docx'),
                CozySegmentItem(value: 1, label: 'Register Surat'),
              ],
            ),
          ),
          Expanded(
            child: _tab == 0
                ? _TemplateListTab(onUpload: _uploadTemplate)
                : const _RegisterSuratTab(),
          ),
        ],
      ),
    );
  }
}

class _TemplateListTab extends ConsumerWidget {
  const _TemplateListTab({required this.onUpload});

  final VoidCallback onUpload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final async = ref.watch(_templatesStreamProvider);

    return async.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (e, _) => CozyEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'Gagal memuat template',
        subtitle: '$e',
      ),
      data: (templates) {
        if (templates.isEmpty) {
          return CozyEmptyState(
            icon: Icons.description_outlined,
            title: 'Belum ada template surat .docx',
            subtitle:
                'Unggah template Word berisi placeholder seperti {nomor_surat}, {nama}, {nik}, {alamat}, {tgl_hari_ini}, atau {custom1}.',
            actionLabel: 'Unggah Template .docx',
            onAction: onUpload,
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            CozyGroupedCard(
              children: templates.map((tpl) {
                List<String> phs;
                try {
                  phs = (jsonDecode(tpl.placeholdersJson) as List)
                      .map((e) => e.toString())
                      .toList();
                } catch (_) {
                  phs = const [];
                }
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  leading: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: c.accentSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.description_outlined,
                      color: c.accent,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    tpl.namaTemplate,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    'Kategori: ${tpl.kategori} · ${phs.length} placeholder',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  trailing: IconButton(
                    icon: Icon(Icons.delete_outline_rounded, color: c.danger),
                    onPressed: () async {
                      await ref.read(suratDaoProvider).deleteTemplate(tpl.id);
                      final f = File(tpl.filePath);
                      if (await f.exists()) await f.delete();
                    },
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            Text(
              'Tips: Buka profil warga mana saja lalu ketuk "Buat Surat" untuk menerbitkan surat dengan nomor otomatis & tercatat ke Buku Register.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        );
      },
    );
  }
}

class _RegisterSuratTab extends ConsumerWidget {
  const _RegisterSuratTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final async = ref.watch(_logSuratStreamProvider);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: TextField(
            onChanged: (v) => ref.read(_registerSearchProvider.notifier).set(v),
            decoration: InputDecoration(
              hintText: 'Cari nomor surat, pemohon, keperluan...',
              prefixIcon:
                  Icon(Icons.search_rounded, size: 20, color: c.textSecondary),
            ),
          ),
        ),
        Expanded(
          child: async.when(
            loading: () =>
                const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            error: (e, _) => CozyEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'Gagal memuat register surat',
              subtitle: '$e',
            ),
            data: (logs) {
              if (logs.isEmpty) {
                return const CozyEmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: 'Buku Register masih kosong',
                  subtitle:
                      'Setiap surat yang dibuat dari profil warga akan otomatis terarsip di sini.',
                );
              }
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                children: [
                  CozyGroupedCard(
                    children: logs.map((log) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 13,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    log.nomorSurat,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTheme.monoStyle(
                                      context,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: c.primary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                SingleLineBadge(
                                  label: DataNormalizer.formatDateId(
                                    log.tanggalTerbit,
                                  ),
                                  compact: true,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${log.namaJenisSurat} · ${log.namaWargaSnapshot}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (log.keperluan.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                log.keperluan,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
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
    );
  }
}

/// Bottom Sheet penerbitan surat `.docx` langsung dari Profil Warga dengan Auto-Nomor Surat.
class BuatSuratSheet extends ConsumerStatefulWidget {
  const BuatSuratSheet({super.key, required this.detail});

  final WargaDetailDto detail;

  @override
  ConsumerState<BuatSuratSheet> createState() => _BuatSuratSheetState();
}

class _BuatSuratSheetState extends ConsumerState<BuatSuratSheet> {
  DocxTemplateRow? _selectedTpl;
  final _nomorCtrl = TextEditingController();
  final _keperluanCtrl = TextEditingController();
  final Map<String, TextEditingController> _customCtrls = {};
  int _nextUrut = 1;
  bool _loading = true;
  bool _generating = false;

  @override
  void initState() {
    super.initState();
    _initNomor();
  }

  @override
  void dispose() {
    _nomorCtrl.dispose();
    _keperluanCtrl.dispose();
    for (final ctrl in _customCtrls.values) {
      ctrl.dispose();
    }
    super.dispose();
  }

  Future<void> _initNomor() async {
    final now = DateTime.now();
    final urut = await ref.read(suratDaoProvider).getNextNoUrut(now.year);
    final profil = ref.read(profilWilayahProvider);
    final rt = widget.detail.rtEfektif.isNotEmpty
        ? widget.detail.rtEfektif
        : profil.defaultRt;
    final rw = widget.detail.rwEfektif.isNotEmpty
        ? widget.detail.rwEfektif
        : profil.defaultRw;

    _nextUrut = urut;
    _nomorCtrl.text = SuratDao.formatNomorSurat(
      pattern: profil.formatNomorSurat,
      noUrut: urut,
      rt: rt,
      rw: rw,
      tanggal: now,
    );
    if (mounted) setState(() => _loading = false);
  }

  void _selectTemplate(DocxTemplateRow tpl) {
    for (final ctrl in _customCtrls.values) {
      ctrl.dispose();
    }
    _customCtrls.clear();

    List<String> phs;
    try {
      phs = (jsonDecode(tpl.placeholdersJson) as List)
          .map((e) => e.toString())
          .toList();
    } catch (_) {
      phs = const [];
    }

    for (final ph in phs) {
      if (ph.toLowerCase().startsWith('custom')) {
        _customCtrls[ph] = TextEditingController();
      }
    }
    setState(() => _selectedTpl = tpl);
  }

  Future<void> _generateAndShare() async {
    final tpl = _selectedTpl;
    if (tpl == null) return;

    setState(() => _generating = true);
    try {
      final tplFile = File(tpl.filePath);
      if (!await tplFile.exists()) {
        throw const FormatException('File fisik template .docx tidak ditemukan.');
      }
      final templateBytes = await tplFile.readAsBytes();
      final profil = ref.read(profilWilayahProvider);
      final now = DateTime.now();

      final customMap = {
        for (final e in _customCtrls.entries) e.key: e.value.text.trim(),
      };
      final fields = DocxTemplateService.buildFieldMap(
        detail: widget.detail,
        profil: profil,
        nomorSurat: _nomorCtrl.text.trim(),
        keperluan: _keperluanCtrl.text.trim(),
        customFields: customMap,
        now: now,
      );

      final renderedBytes = await DocxTemplateService.renderDocxBytes(
        templateBytes: templateBytes,
        values: fields,
      );

      await ref.read(suratDaoProvider).insertLogSurat(
            nomorSurat: _nomorCtrl.text.trim(),
            noUrut: _nextUrut,
            tahunBuku: now.year,
            templateId: tpl.id,
            namaJenisSurat: tpl.namaTemplate,
            wargaId: widget.detail.warga.id,
            namaWargaSnapshot: widget.detail.warga.nama,
            nikWargaSnapshot: widget.detail.warga.nik,
            keperluan: _keperluanCtrl.text.trim(),
            tanggalTerbit: DataNormalizer.toIsoDate(now),
          );

      final tempDir = await getTemporaryDirectory();
      final safeNama = widget.detail.warga.nama
          .replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_');
      final outPath = p.join(
        tempDir.path,
        '${tpl.namaTemplate.replaceAll(RegExp(r'[^a-zA-Z0-9]+'), '_')}_$safeNama.docx',
      );
      final outFile = File(outPath);
      await outFile.writeAsBytes(renderedBytes, flush: true);

      if (mounted) Navigator.of(context).pop();

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(outFile.path)],
          text: '${tpl.namaTemplate} - ${widget.detail.warga.nama}',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat surat: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _generating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(_templatesStreamProvider);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          10,
          20,
          MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Buat Surat · ${widget.detail.warga.nama}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 14),
              if (_loading)
                const Center(child: CircularProgressIndicator(strokeWidth: 2))
              else
                templatesAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  error: (e, _) => Text('Gagal memuat template: $e'),
                  data: (templates) {
                    if (templates.isEmpty) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Belum ada template surat .docx. Unggah template terlebih dahulu melalui Pengaturan → Surat & Register.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 14),
                          FilledButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              context.push('/surat');
                            },
                            child: const Text('Buka Pengelola Template'),
                          ),
                        ],
                      );
                    }

                    if (_selectedTpl == null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted && _selectedTpl == null) {
                          _selectTemplate(templates.first);
                        }
                      });
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<int>(
                          initialValue: _selectedTpl?.id ?? templates.first.id,
                          decoration: const InputDecoration(
                            labelText: 'Template Surat (.docx)',
                          ),
                          items: templates
                              .map(
                                (t) => DropdownMenuItem(
                                  value: t.id,
                                  child: Text(t.namaTemplate),
                                ),
                              )
                              .toList(),
                          onChanged: (id) {
                            final picked =
                                templates.where((t) => t.id == id).firstOrNull;
                            if (picked != null) _selectTemplate(picked);
                          },
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _nomorCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nomor Surat (Otomatis · Dapat Diedit)',
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _keperluanCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Keperluan / Keterangan',
                            hintText: 'Contoh: Pengurusan KTP / SKCK / Domisili',
                          ),
                        ),
                        for (final entry in _customCtrls.entries) ...[
                          const SizedBox(height: 12),
                          TextField(
                            controller: entry.value,
                            decoration: InputDecoration(
                              labelText: 'Isian Tambahan ({${entry.key}})',
                            ),
                          ),
                        ],
                        const SizedBox(height: 20),
                        FilledButton.icon(
                          onPressed:
                              _generating || _selectedTpl == null
                                  ? null
                                  : _generateAndShare,
                          icon: const Icon(Icons.description_outlined, size: 18),
                          label: Text(
                            _generating
                                ? 'Memproses...'
                                : 'Terbitkan & Bagikan .docx',
                          ),
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
