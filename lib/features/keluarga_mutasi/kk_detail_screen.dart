import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/database/daos/kk_dao.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/age_calculator.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/single_line_badge.dart';
import '../../shared/widgets/tag_manager_sheet.dart';

final _kkDetailProvider =
    StreamProvider.autoDispose.family<KkDetailDto?, String>((ref, noKk) {
  return ref.watch(kkDaoProvider).watchKkDetail(noKk);
});

/// Halaman Detail Kartu Keluarga: alamat terpusat, hierarki anggota Dukcapil,
/// Tambah Anggota, Edit Alamat, Ubah No. KK (Cascade), Pecah KK, dan Pindah 1 KK.
class KkDetailScreen extends ConsumerWidget {
  const KkDetailScreen({super.key, required this.noKk});

  final String noKk;

  Future<void> _openEditAlamat(
    BuildContext context,
    WidgetRef ref,
    KartuKeluargaRow kk,
  ) async {
    final alamatCtrl = TextEditingController(text: kk.alamat);
    final rtCtrl = TextEditingController(text: kk.rt);
    final rwCtrl = TextEditingController(text: kk.rw);
    final kelCtrl = TextEditingController(text: kk.kelurahan);
    final kecCtrl = TextEditingController(text: kk.kecamatan);
    final kabCtrl = TextEditingController(text: kk.kabupaten);
    final provCtrl = TextEditingController(text: kk.provinsi);
    final catCtrl = TextEditingController(text: kk.catatan);
    var jenisKk = kk.jenisKk;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Edit Alamat Kartu Keluarga',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<String>(
                    initialValue: jenisKk,
                    decoration: const InputDecoration(labelText: 'Jenis KK'),
                    items: const [
                      DropdownMenuItem(
                        value: JenisKk.tetap,
                        child: Text('KK Tetap'),
                      ),
                      DropdownMenuItem(
                        value: JenisKk.pendatang,
                        child: Text('KK Pendatang / Kontrak'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => jenisKk = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: alamatCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alamat Rumah / Gang',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: rtCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: const InputDecoration(labelText: 'RT'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: rwCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(3),
                          ],
                          decoration: const InputDecoration(labelText: 'RW'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: kelCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Kelurahan / Desa',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: kecCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Kecamatan',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: kabCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Kabupaten / Kota',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: provCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Provinsi',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: catCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Catatan (Opsional)',
                    ),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    child: const Text('Simpan Alamat KK'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (saved == true) {
      await ref.read(kkDaoProvider).updateKkAddress(
            noKk: kk.noKk,
            jenisKk: jenisKk,
            alamat: alamatCtrl.text.trim(),
            rt: DataNormalizer.normalizeRtRw(rtCtrl.text),
            rw: DataNormalizer.normalizeRtRw(rwCtrl.text),
            kelurahan: kelCtrl.text.trim(),
            kecamatan: kecCtrl.text.trim(),
            kabupaten: kabCtrl.text.trim(),
            provinsi: provCtrl.text.trim(),
            catatan: catCtrl.text.trim(),
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alamat KK diperbarui untuk seluruh anggota.'),
          ),
        );
      }
    }
  }

  Future<void> _openEditNoKk(
    BuildContext context,
    WidgetRef ref,
    String currentNoKk,
  ) async {
    final ctrl = TextEditingController(text: currentNoKk);
    final newNoKk = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah Nomor KK'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Perubahan nomor KK akan otomatis memperbarui nomor KK seluruh anggota di dalamnya.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(16),
              ],
              decoration: const InputDecoration(labelText: 'No. KK Baru (16 digit)'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final cleaned = DataNormalizer.cleanDigits16(ctrl.text);
              if (cleaned.length == 16) Navigator.of(ctx).pop(cleaned);
            },
            child: const Text('Perbarui'),
          ),
        ],
      ),
    );

    if (newNoKk != null && newNoKk != currentNoKk) {
      try {
        await ref.read(kkDaoProvider).updateNoKkCascade(
              oldNoKk: currentNoKk,
              newNoKk: newNoKk,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nomor KK berhasil diperbarui.')),
          );
          context.pushReplacement('/kk/$newNoKk');
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memperbarui No. KK: $e')),
          );
        }
      }
    }
  }

  Future<void> _openPindahSatuKk(
    BuildContext context,
    WidgetRef ref,
    KkDetailDto detail,
  ) async {
    final alamatCtrl = TextEditingController();
    final ketCtrl = TextEditingController();
    var tanggal = DateTime.now();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Pindah Keluar 1 KK',
                  style: Theme.of(ctx).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Seluruh ${detail.anggotaAktif.length} anggota aktif pada KK ini akan dicatat pindah keluar sekaligus.',
                  style: Theme.of(ctx).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: () async {
                    final d = await showDatePicker(
                      context: ctx,
                      initialDate: tanggal,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                    );
                    if (d != null) setState(() => tanggal = d);
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Pindah',
                      suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(
                      DataNormalizer.formatDateId(
                        DataNormalizer.toIsoDate(tanggal),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: alamatCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Alamat Tujuan Pindah',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ketCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan (Opsional)',
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  style: FilledButton.styleFrom(
                    backgroundColor: context.cozy.danger,
                  ),
                  child: const Text('Catat Pindah 1 KK'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (ok == true) {
      final count = await ref.read(mutasiDaoProvider).mutasiPindahSatuKk(
            noKk: detail.kk.noKk,
            tanggalMutasi: DataNormalizer.toIsoDate(tanggal),
            alamatTujuan: alamatCtrl.text,
            keterangan: ketCtrl.text,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$count anggota dicatat pindah keluar.')),
        );
      }
    }
  }

  Future<void> _openPecahKk(
    BuildContext context,
    WidgetRef ref,
    KkDetailDto detail,
  ) async {
    if (detail.anggotaAktif.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimal 2 anggota aktif diperlukan untuk Pecah KK.'),
        ),
      );
      return;
    }

    final noKkBaruCtrl = TextEditingController();
    final alamatBaruCtrl = TextEditingController(text: detail.kk.alamat);
    final selectedIds = <int>{};
    int? newHeadId;

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              8,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Pecah Kartu Keluarga',
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Pilih anggota yang pindah ke KK baru beserta Kepala Keluarga barunya.',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: noKkBaruCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(16),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'No. KK Baru (16 digit)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: alamatBaruCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alamat KK Baru',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Anggota yang dipindahkan:',
                    style: Theme.of(ctx).textTheme.titleMedium,
                  ),
                  ...detail.anggotaAktif.map((m) {
                    final checked = selectedIds.contains(m.id);
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: checked,
                      title: Text(m.nama),
                      subtitle: Text(m.hubunganKeluarga),
                      onChanged: (v) {
                        setState(() {
                          if (v == true) {
                            selectedIds.add(m.id);
                            newHeadId ??= m.id;
                          } else {
                            selectedIds.remove(m.id);
                            if (newHeadId == m.id) {
                              newHeadId = selectedIds.isEmpty
                                  ? null
                                  : selectedIds.first;
                            }
                          }
                        });
                      },
                    );
                  }),
                  if (selectedIds.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      initialValue: newHeadId,
                      decoration: const InputDecoration(
                        labelText: 'Kepala Keluarga di KK Baru',
                      ),
                      items: detail.anggotaAktif
                          .where((m) => selectedIds.contains(m.id))
                          .map(
                            (m) => DropdownMenuItem(
                              value: m.id,
                              child: Text(m.nama),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => newHeadId = v),
                    ),
                  ],
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: (DataNormalizer.cleanDigits16(noKkBaruCtrl.text)
                                    .length ==
                                16 &&
                            selectedIds.isNotEmpty &&
                            newHeadId != null)
                        ? () => Navigator.of(ctx).pop(true)
                        : null,
                    child: const Text('Proses Pecah KK'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (ok == true && newHeadId != null) {
      final newNoKk = DataNormalizer.cleanDigits16(noKkBaruCtrl.text);
      try {
        await ref.read(kkDaoProvider).pecahKk(
              memberIds: selectedIds.toList(),
              newHeadWargaId: newHeadId!,
              newKk: KartuKeluargaTableCompanion.insert(
                noKk: newNoKk,
                jenisKk: Value(detail.kk.jenisKk),
                alamat: Value(alamatBaruCtrl.text.trim()),
                rt: Value(detail.kk.rt),
                rw: Value(detail.kk.rw),
                kelurahan: Value(detail.kk.kelurahan),
                kecamatan: Value(detail.kk.kecamatan),
                kabupaten: Value(detail.kk.kabupaten),
                provinsi: Value(detail.kk.provinsi),
              ),
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Pecah KK berhasil diproses.')),
          );
          context.push('/kk/$newNoKk');
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal memecah KK: $e')),
          );
        }
      }
    }
  }

  Future<void> _pickKepalaKeluarga(
    BuildContext context,
    WidgetRef ref,
    List<WargaRow> members,
  ) async {
    int selectedId = members.first.id;
    final picked = await showDialog<int>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Pilih Kepala Keluarga'),
          content: RadioGroup<int>(
            groupValue: selectedId,
            onChanged: (v) {
              if (v != null) setState(() => selectedId = v);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: members
                  .map(
                    (m) => RadioListTile<int>(
                      contentPadding: EdgeInsets.zero,
                      value: m.id,
                      title: Text(m.nama),
                      subtitle: Text(m.hubunganKeluarga),
                    ),
                  )
                  .toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(selectedId),
              child: const Text('Tetapkan'),
            ),
          ],
        ),
      ),
    );

    if (picked != null) {
      await ref
          .read(mutasiDaoProvider)
          .tunjukKepalaKeluargaBaru(newHeadWargaId: picked);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final detailAsync = ref.watch(_kkDetailProvider(noKk));

    return detailAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: CozyEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Gagal memuat Kartu Keluarga',
          subtitle: '$err',
        ),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const CozyEmptyState(
              icon: Icons.home_outlined,
              title: 'Kartu Keluarga tidak ditemukan',
              subtitle: 'Nomor KK tidak terdaftar pada database.',
            ),
          );
        }

        final kk = detail.kk;
        final wilayahParts = <String>[
          if (kk.rt.isNotEmpty || kk.rw.isNotEmpty)
            'RT ${kk.rt.isEmpty ? "-" : kk.rt} / RW ${kk.rw.isEmpty ? "-" : kk.rw}',
          if (kk.kelurahan.isNotEmpty) 'Kel. ${kk.kelurahan}',
          if (kk.kecamatan.isNotEmpty) 'Kec. ${kk.kecamatan}',
          if (kk.kabupaten.isNotEmpty) kk.kabupaten,
          if (kk.provinsi.isNotEmpty) kk.provinsi,
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Kartu Keluarga'),
            actions: [
              PopupMenuButton<String>(
                onSelected: (value) {
                  switch (value) {
                    case 'edit_no_kk':
                      _openEditNoKk(context, ref, kk.noKk);
                      break;
                    case 'pecah_kk':
                      _openPecahKk(context, ref, detail);
                      break;
                    case 'pindah_kk':
                      _openPindahSatuKk(context, ref, detail);
                      break;
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit_no_kk',
                    child: Text('Ubah Nomor KK (Cascade)'),
                  ),
                  PopupMenuItem(
                    value: 'pecah_kk',
                    child: Text('Pecah Kartu Keluarga'),
                  ),
                  PopupMenuItem(
                    value: 'pindah_kk',
                    child: Text('Catat Pindah 1 KK'),
                  ),
                ],
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              // Header Kartu Keluarga
              CozyGroupedCard(
                padding: const EdgeInsets.all(20),
                showDividers: false,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Nomor Kartu Keluarga',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DataNormalizer.formatIdSpaced(kk.noKk),
                              style: AppTheme.monoStyle(
                                context,
                                color: c.textPrimary,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: kk.noKk));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('No. KK disalin.')),
                          );
                        },
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 18,
                          color: c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SingleLineBadge(
                        label: kk.jenisKk == JenisKk.pendatang
                            ? 'KK Pendatang / Kontrak'
                            : 'KK Tetap',
                        tone: kk.jenisKk == JenisKk.pendatang
                            ? BadgeTone.terracotta
                            : BadgeTone.neutral,
                      ),
                      SingleLineBadge(
                        label: '${detail.anggotaAktif.length} anggota aktif',
                        tone: BadgeTone.success,
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: c.border),
                  const SizedBox(height: 14),
                  Text(
                    kk.alamat.isEmpty ? 'Alamat rumah belum diisi' : kk.alamat,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  if (wilayahParts.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      wilayahParts.join(' · '),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () =>
                              context.push('/warga/add?noKk=${kk.noKk}'),
                          icon: const Icon(Icons.person_add_alt_1_rounded,
                              size: 18),
                          label: const Text(
                            'Tambah Anggota',
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        onPressed: () => _openEditAlamat(context, ref, kk),
                        icon: const Icon(Icons.edit_location_alt_outlined,
                            size: 18),
                        label: const Text(
                          'Alamat',
                          maxLines: 1,
                          softWrap: false,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              if (!detail.hasKepalaKeluarga &&
                  detail.anggotaAktif.isNotEmpty) ...[
                const SizedBox(height: 16),
                CozyGroupedCard(
                  backgroundColor: c.warningSoft,
                  borderColor: c.warning.withValues(alpha: 0.35),
                  children: [
                    CozyActionTile(
                      icon: Icons.warning_amber_rounded,
                      iconBg: c.warning.withValues(alpha: 0.16),
                      iconColor: c.warning,
                      title: 'Belum ada Kepala Keluarga',
                      subtitle: 'Ketuk untuk menunjuk kepala dari anggota aktif',
                      onTap: () => _pickKepalaKeluarga(
                        context,
                        ref,
                        detail.anggotaAktif,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 24),
              const CozySectionHeader(title: 'SUSUNAN ANGGOTA KELUARGA'),
              CozyGroupedCard(
                children: detail.anggotaAktif.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            'Tidak ada anggota aktif pada KK ini.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ]
                    : detail.anggotaAktif.map((m) {
                        final age = AgeCalculator.calculateFromIso(m.tanggalLahir);
                        final sub = [
                          m.hubunganKeluarga,
                          if (age != null) age.toShortString(),
                        ].join(' · ');

                        final badge = m.statusDomisili ==
                                StatusDomisili.nonDomisili
                            ? 'Rantau'
                            : null;

                        return CozyActionTile(
                          title: m.nama,
                          subtitle: sub,
                          badgeText: badge,
                          badgeTone: BadgeTone.warning,
                          onTap: () => context.push('/warga/${m.id}'),
                        );
                      }).toList(),
              ),

              const SizedBox(height: 24),
              CozySectionHeader(
                title: 'TAG KARTU KELUARGA',
                trailing: TextButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => TagAssignSheet(
                        scope: TagScope.kk,
                        title: 'Kelola Tag Kartu Keluarga',
                        initialTagIds: detail.tags.map((t) => t.id).toSet(),
                        onSave: (ids) => ref
                            .read(tagDaoProvider)
                            .setTagsForKk(kk.noKk, ids),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Kelola'),
                ),
              ),
              CozyGroupedCard(
                padding: const EdgeInsets.all(16),
                showDividers: false,
                children: [
                  if (detail.tags.isEmpty)
                    Text(
                      'Belum ada tag KK (contoh: Keluarga Prasejahtera, Rumah Kontrak).',
                      style: Theme.of(context).textTheme.bodySmall,
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: detail.tags
                          .map(
                            (tag) => SingleLineBadge(
                              label: tag.nama,
                              customColor: parseHexColor(tag.warna),
                            ),
                          )
                          .toList(),
                    ),
                ],
              ),

              if (detail.anggotaRiwayat.isNotEmpty) ...[
                const SizedBox(height: 24),
                const CozySectionHeader(
                  title: 'RIWAYAT ANGGOTA (PINDAH / WAFAT)',
                ),
                CozyGroupedCard(
                  children: detail.anggotaRiwayat.map((m) {
                    return CozyActionTile(
                      title: m.nama,
                      subtitle: m.hubunganKeluarga,
                      badgeText: m.statusAktif == StatusAktif.meninggal
                          ? 'Wafat'
                          : 'Pindah',
                      badgeTone: BadgeTone.danger,
                      onTap: () => context.push('/warga/${m.id}'),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
