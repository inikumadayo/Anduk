import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../shared/widgets/cozy_dropdown_field.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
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
                  CozyDropdownField<String>(
                    label: 'Kategori',
                    value: kategori,
                    options: const [
                      CozyDropdownOption(
                        value: 'umum',
                        label: 'Umum / Pengantar',
                      ),
                      CozyDropdownOption(
                        value: 'domisili',
                        label: 'Domisili',
                      ),
                      CozyDropdownOption(
                        value: 'kematian',
                        label: 'Kematian',
                      ),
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
          if (_tab == 0) ...[
            CozyIconButton(
              onPressed: () => showDocxCommandGuideSheet(context),
              icon: Icons.help_outline_rounded,
              tooltip: 'Panduan Command .docx',
            ),
            const SizedBox(width: 8),
            CozyIconButton(
              onPressed: _uploadTemplate,
              icon: Icons.upload_file_outlined,
              tooltip: 'Unggah Template .docx',
              accent: true,
            ),
          ] else
            CozyIconButton(
              onPressed: () => context.push('/report?type=registerSurat'),
              icon: Icons.print_outlined,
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
                ? _TemplateListTab(
                    onUpload: _uploadTemplate,
                    onShowGuide: () => showDocxCommandGuideSheet(context),
                  )
                : const _RegisterSuratTab(),
          ),
        ],
      ),
    );
  }
}

class _TemplateListTab extends ConsumerWidget {
  const _TemplateListTab({
    required this.onUpload,
    required this.onShowGuide,
  });

  final VoidCallback onUpload;
  final VoidCallback onShowGuide;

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
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CozyEmptyState(
                    icon: Icons.description_outlined,
                    title: 'Belum ada template surat .docx',
                    subtitle:
                        'Unggah template Word berisi placeholder seperti {nomor_surat}, {nama}, {nik}, {hari_pemakaman}, atau {\$nama_pelapor}.',
                    actionLabel: 'Unggah Template .docx',
                    onAction: onUpload,
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: onShowGuide,
                    icon: const Icon(Icons.menu_book_outlined, size: 18),
                    label: const Text('Lihat Panduan Command'),
                  ),
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          children: [
            CozyGroupedCard(
              children: [
                CozyActionTile(
                  icon: Icons.menu_book_outlined,
                  iconBg: c.tealSoft,
                  iconColor: c.teal,
                  title: 'Panduan Command Template (.docx)',
                  subtitle: 'Lihat & salin daftar {nama}, {nik}, {custom1}, dll.',
                  onTap: onShowGuide,
                ),
              ],
            ),
            const SizedBox(height: 16),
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

  Future<void> _selectTemplate(DocxTemplateRow tpl) async {
    for (final ctrl in _customCtrls.values) {
      ctrl.dispose();
    }
    _customCtrls.clear();

    List<String> phs;
    try {
      // Pindai langsung file .docx bila ada agar placeholder {$nama_field} / header-footer selalu akurat
      final f = File(tpl.filePath);
      if (await f.exists()) {
        final bytes = await f.readAsBytes();
        phs = await DocxTemplateService.scanPlaceholders(bytes);
      } else {
        phs = (jsonDecode(tpl.placeholdersJson) as List)
            .map((e) => e.toString())
            .toList();
      }
    } catch (_) {
      try {
        phs = (jsonDecode(tpl.placeholdersJson) as List)
            .map((e) => e.toString())
            .toList();
      } catch (_) {
        phs = const [];
      }
    }

    if (!mounted) return;
    for (final ph in phs) {
      if (DocxTemplateService.isCustomPlaceholder(ph)) {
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

    return CozySheetBody(
      title: 'Buat Surat',
      subtitle: widget.detail.warga.nama,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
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
                        CozyDropdownField<int>(
                          label: 'Template Surat (.docx)',
                          value: _selectedTpl?.id ?? templates.first.id,
                          options: templates
                              .map(
                                (t) => CozyDropdownOption(
                                  value: t.id,
                                  label: t.namaTemplate,
                                  subtitle: 'Kategori: ${t.kategori}',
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
                              labelText: DocxTemplateService.formatCustomLabel(
                                entry.key,
                              ),
                              hintText: 'Isi untuk {${entry.key}}',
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
    );
  }
}

class _CommandDocItem {
  const _CommandDocItem(this.token, this.desc);

  final String token;
  final String desc;
}

class _CommandDocGroup {
  const _CommandDocGroup(this.title, this.items);

  final String title;
  final List<_CommandDocItem> items;
}

const List<_CommandDocGroup> _docxCommandGroups = [
  _CommandDocGroup(
    'NOMOR & TANGGAL SURAT',
    [
      _CommandDocItem('{nomor_surat}', 'Nomor surat otomatis (alias: {no_surat})'),
      _CommandDocItem('{keperluan}', 'Keperluan / keterangan saat buat surat'),
      _CommandDocItem('{hari_ini}', 'Nama hari saat ini (mis. Selasa)'),
      _CommandDocItem(
        '{tgl_hari_ini}',
        'Tanggal surat (alias: {tanggal_hari_ini}, {tanggal_surat})',
      ),
    ],
  ),
  _CommandDocGroup(
    'BIODATA WARGA',
    [
      _CommandDocItem('{nama}', 'Nama lengkap warga'),
      _CommandDocItem('{nik}', 'NIK 16 digit (atau {nik_spasi} untuk format 6-6-4)'),
      _CommandDocItem(
        '{no_kk}',
        'Nomor KK 16 digit (atau {no_kk_spasi} untuk format 6-6-4)',
      ),
      _CommandDocItem('{jenis_kelamin}', 'Laki-laki / Perempuan'),
      _CommandDocItem('{tempat_lahir}', 'Tempat lahir'),
      _CommandDocItem('{tgl_lahir}', 'Tanggal lahir (alias: {tanggal_lahir})'),
      _CommandDocItem('{ttl}', 'Tempat, Tanggal Lahir'),
      _CommandDocItem('{umur}', 'Usia ringkas (otomatis pada tgl wafat jika meninggal)'),
      _CommandDocItem('{umur_lengkap}', 'Usia lengkap tahun, bulan, hari'),
      _CommandDocItem('{golongan_darah}', 'Golongan darah'),
      _CommandDocItem('{agama}', 'Agama'),
      _CommandDocItem('{status_perkawinan}', 'Status perkawinan'),
      _CommandDocItem('{hubungan_keluarga}', 'Hubungan dalam keluarga (SHDK)'),
      _CommandDocItem('{pendidikan}', 'Pendidikan terakhir'),
      _CommandDocItem('{pekerjaan}', 'Pekerjaan'),
      _CommandDocItem('{kewarganegaraan}', 'WNI / WNA'),
      _CommandDocItem('{no_telepon}', 'Nomor telepon / WhatsApp'),
      _CommandDocItem('{nama_ayah}', 'Nama ayah'),
      _CommandDocItem('{nama_ibu}', 'Nama ibu'),
      _CommandDocItem('{status_domisili}', 'Domisili / Non-Domisili (Merantau)'),
      _CommandDocItem('{jenis_hunian}', 'Rumah Tetap / Kontrak / Kos / Menumpang'),
    ],
  ),
  _CommandDocGroup(
    'ALAMAT & WILAYAH',
    [
      _CommandDocItem('{alamat}', 'Alamat domisili efektif (jalan / gang)'),
      _CommandDocItem(
        '{alamat_lengkap}',
        'Alamat gabungan lengkap (Alamat, RT/RW, Kel, Kec, Kab, Prov)',
      ),
      _CommandDocItem('{rt}', 'RT 3 digit (mis. 001)'),
      _CommandDocItem('{rw}', 'RW 3 digit (mis. 005)'),
      _CommandDocItem('{kelurahan}', 'Kelurahan / Desa'),
      _CommandDocItem('{kecamatan}', 'Kecamatan'),
      _CommandDocItem('{kabupaten}', 'Kabupaten / Kota'),
      _CommandDocItem('{provinsi}', 'Provinsi'),
      _CommandDocItem('{alamat_luar}', 'Alamat KTP asal / alamat rantau'),
      _CommandDocItem('{nama_wilayah}', 'Nama wilayah dari Profil Wilayah'),
    ],
  ),
  _CommandDocGroup(
    'KEMATIAN & PEMAKAMAN',
    [
      _CommandDocItem('{hari_meninggal}', 'Hari wafat (otomatis dari tgl meninggal)'),
      _CommandDocItem('{tgl_meninggal}', 'Tanggal wafat (alias: {tanggal_meninggal})'),
      _CommandDocItem('{jam_meninggal}', 'Jam meninggal'),
      _CommandDocItem('{tempat_meninggal}', 'Tempat meninggal'),
      _CommandDocItem('{metode_pemakaman}', 'Metode pemakaman (Dimakamkan/Dikremasi)'),
      _CommandDocItem(
        '{hari_pemakaman}',
        'Hari pemakaman (otomatis dari tgl pemakaman)',
      ),
      _CommandDocItem(
        '{tgl_pemakaman}',
        'Tanggal pemakaman (alias: {tanggal_pemakaman})',
      ),
      _CommandDocItem('{jam_pemakaman}', 'Jam pemakaman'),
      _CommandDocItem('{tempat_pemakaman}', 'Tempat / TPU pemakaman'),
    ],
  ),
  _CommandDocGroup(
    'INPUT KUSTOM (PREFIX \$) & PERATAAN',
    [
      _CommandDocItem(
        '{\$nama_field}',
        'Input bebas bernama kustom (mis. {\$nama_pelapor}, {\$Tujuan Surat}) -> otomatis jadi label form rapi',
      ),
      _CommandDocItem(
        '{\$hubungan_pelapor}',
        'Contoh input kustom lainnya (pakai garis bawah atau spasi)',
      ),
      _CommandDocItem(
        '{custom1}',
        'Format kustom lama tetap didukung ({custom1}, {custom2}, dll.)',
      ),
      _CommandDocItem('{<nama}', 'Perataan paragraf rata kiri (left)'),
      _CommandDocItem('{>tgl_hari_ini}', 'Perataan paragraf rata kanan (right)'),
      _CommandDocItem('{<>nomor_surat}', 'Perataan paragraf rata tengah (center)'),
    ],
  ),
];

/// Menampilkan Bottom Sheet Panduan Command Template `.docx` dengan salin 1-ketuk.
Future<void> showDocxCommandGuideSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => const _DocxCommandGuideSheet(),
  );
}

class _DocxCommandGuideSheet extends StatefulWidget {
  const _DocxCommandGuideSheet();

  @override
  State<_DocxCommandGuideSheet> createState() => _DocxCommandGuideSheetState();
}

class _DocxCommandGuideSheetState extends State<_DocxCommandGuideSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _copyToken(String token) async {
    await Clipboard.setData(ClipboardData(text: token));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Disalin: $token'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final q = _query.trim().toLowerCase();

    final filteredGroups = _docxCommandGroups
        .map((g) {
          final items = q.isEmpty
              ? g.items
              : g.items
                  .where(
                    (it) =>
                        it.token.toLowerCase().contains(q) ||
                        it.desc.toLowerCase().contains(q),
                  )
                  .toList();
          return _CommandDocGroup(g.title, items);
        })
        .where((g) => g.items.isNotEmpty)
        .toList();

    return CozySheetBody(
      title: 'Panduan Command .docx',
      subtitle:
          'Ketuk command untuk menyalin ke clipboard lalu tempel di Microsoft Word.',
      scrollable: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.68,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari command, misal nik, alamat, custom...',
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
            const SizedBox(height: 14),
            if (filteredGroups.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Text(
                  'Tidak ada command yang cocok dengan "$_query".',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: filteredGroups.length,
                  itemBuilder: (ctx, idx) {
                    final group = filteredGroups[idx];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: idx == filteredGroups.length - 1 ? 4 : 18,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CozySectionHeader(title: group.title),
                          CozyGroupedCard(
                            children: group.items.map((item) {
                              return InkWell(
                                onTap: () => _copyToken(item.token),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 11,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.token,
                                              style: AppTheme.monoStyle(
                                                ctx,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w700,
                                                color: c.accent,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              item.desc,
                                              style: Theme.of(ctx)
                                                  .textTheme
                                                  .bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Icon(
                                        Icons.copy_rounded,
                                        size: 16,
                                        color: c.textTertiary,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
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
