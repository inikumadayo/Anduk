import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/database/daos/mutasi_dao.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/age_calculator.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_dropdown_field.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';
import '../../shared/widgets/tag_manager_sheet.dart';
import '../surat/surat_center_screen.dart';
import 'warga_list_providers.dart';

/// Halaman Profil Warga lengkap dengan format NIK 6-6-4, WhatsApp 1-tap,
/// Tag Manager, Riwayat Mutasi, Undo Mutasi, dan Suksesi Kepala Keluarga.
class WargaDetailScreen extends ConsumerWidget {
  const WargaDetailScreen({super.key, required this.wargaId});

  final int wargaId;

  Future<void> _copyText(BuildContext context, String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label disalin ke clipboard.')),
    );
  }

  Future<void> _openWhatsApp(BuildContext context, String rawPhone) async {
    final normalized = DataNormalizer.normalizeWhatsAppNumber(rawPhone);
    if (normalized == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nomor telepon belum valid.')),
      );
      return;
    }
    final uri = Uri.parse('https://wa.me/$normalized');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka WhatsApp.')),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    WargaRow warga,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Data Warga?'),
        content: Text(
          'Data ${warga.nama} beserta riwayat mutasinya akan dihapus permanen. '
          'Jika warga pindah atau wafat, sebaiknya gunakan Catat Mutasi agar arsip tetap tersimpan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: context.cozy.danger,
            ),
            child: const Text('Hapus Permanen'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(wargaDaoProvider).deleteWarga(warga.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Data ${warga.nama} telah dihapus.')),
        );
        context.pop();
      }
    }
  }

  Future<void> _undoMutasi(BuildContext context, WidgetRef ref, int id) async {
    final ok = await ref.read(mutasiDaoProvider).undoLastMutasi(id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Mutasi terakhir dibatalkan & status warga dipulihkan.'
              : 'Mutasi terakhir tidak memiliki snapshot pemulihan.',
        ),
      ),
    );
  }

  Future<void> _openMutasiSheet(
    BuildContext context,
    WidgetRef ref,
    WargaRow warga,
  ) async {
    final result = await showModalBottomSheet<MutasiResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _MutasiActionSheet(warga: warga),
    );

    if (result == null || !context.mounted) return;

    if (result.needsNewHeadOfFamily && result.candidateNewHeads.isNotEmpty) {
      await _showSuccessionDialog(context, ref, result);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kejadian mutasi berhasil dicatat.')),
      );
    }
  }

  Future<void> _showSuccessionDialog(
    BuildContext context,
    WidgetRef ref,
    MutasiResult result,
  ) async {
    int selectedId = result.candidateNewHeads.first.id;
    final picked = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Tunjuk Kepala Keluarga Baru'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Kepala Keluarga sebelumnya telah keluar/wafat. Pilih anggota aktif berikut sebagai Kepala Keluarga pengganti:',
              ),
              const SizedBox(height: 12),
              RadioGroup<int>(
                groupValue: selectedId,
                onChanged: (v) {
                  if (v != null) setState(() => selectedId = v);
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: result.candidateNewHeads.map((member) {
                    return RadioListTile<int>(
                      contentPadding: EdgeInsets.zero,
                      value: member.id,
                      title: Text(member.nama),
                      subtitle: Text(member.hubunganKeluarga),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text('Nanti Saja'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(selectedId),
              child: const Text('Tetapkan Kepala'),
            ),
          ],
        ),
      ),
    );

    if (picked != null) {
      await ref
          .read(mutasiDaoProvider)
          .tunjukKepalaKeluargaBaru(newHeadWargaId: picked);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kepala Keluarga baru berhasil ditetapkan.'),
          ),
        );
      }
    }
  }

  bool _canUndoLatest(List<LogMutasiRow> history) {
    if (history.isEmpty) return false;
    try {
      final map = jsonDecode(history.first.snapshotSebelum) as Map<String, dynamic>;
      return map.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final detailAsync = ref.watch(wargaDetailProvider(wargaId));

    return detailAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(),
        body: CozyEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Gagal memuat profil',
          subtitle: '$err',
        ),
      ),
      data: (detail) {
        if (detail == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const CozyEmptyState(
              icon: Icons.person_off_outlined,
              title: 'Data warga tidak ditemukan',
              subtitle: 'Warga mungkin sudah dihapus dari perangkat.',
            ),
          );
        }

        final w = detail.warga;
        final age = AgeCalculator.calculateFromIso(w.tanggalLahir);
        final isFemale = w.jenisKelamin == 'Perempuan';
        final hasPhone =
            DataNormalizer.normalizeWhatsAppNumber(w.noTelepon) != null;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Profil Warga'),
            actions: [
              CozyIconButton(
                onPressed: () => context.push('/warga/${w.id}/edit'),
                icon: Icons.edit_outlined,
                tooltip: 'Edit',
              ),
              const SizedBox(width: 8),
              CozyIconButton(
                icon: Icons.more_horiz_rounded,
                tooltip: 'Opsi Lainnya',
                onPressed: () {
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    builder: (ctx) => CozySheetBody(
                      title: 'Opsi Profil Warga',
                      subtitle: w.nama,
                      child: CozyGroupedCard(
                        children: [
                          CozyActionTile(
                            icon: Icons.edit_outlined,
                            iconBg: c.accentSoft,
                            iconColor: c.accent,
                            title: 'Edit Biodata Warga',
                            subtitle: 'Perbarui informasi identitas & domisili',
                            onTap: () {
                              Navigator.of(ctx).pop();
                              context.push('/warga/${w.id}/edit');
                            },
                          ),
                          CozyActionTile(
                            icon: Icons.delete_outline_rounded,
                            iconBg: c.dangerSoft,
                            iconColor: c.danger,
                            title: 'Hapus Permanen',
                            subtitle:
                                'Hapus warga ini beserta riwayat mutasinya',
                            onTap: () {
                              Navigator.of(ctx).pop();
                              _confirmDelete(context, ref, w);
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              // Header Profil Hangat
              CozyGroupedCard(
                padding: const EdgeInsets.all(20),
                showDividers: false,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: isFemale ? c.accentSoft : c.surfaceMuted,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          DataNormalizer.initials(w.nama),
                          style: TextStyle(
                            color: isFemale ? c.accent : c.primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.nama,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              [
                                w.jenisKelamin,
                                if (age != null) age.toLongString(),
                              ].join(' · '),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SingleLineBadge(
                        label: w.statusKtp == StatusKtp.setempat
                            ? 'KTP Setempat'
                            : 'KTP Luar',
                        tone: w.statusKtp == StatusKtp.setempat
                            ? BadgeTone.neutral
                            : BadgeTone.terracotta,
                      ),
                      SingleLineBadge(
                        label: w.statusDomisili == StatusDomisili.domisili
                            ? 'Domisili'
                            : 'Non-Domisili',
                        tone: w.statusDomisili == StatusDomisili.domisili
                            ? BadgeTone.success
                            : BadgeTone.warning,
                      ),
                      SingleLineBadge(
                        label: _hunianLabel(w.jenisHunian),
                        tone: w.jenisHunian == JenisHunian.tetap
                            ? BadgeTone.neutral
                            : BadgeTone.terracotta,
                      ),
                      if (w.statusAktif != StatusAktif.aktif)
                        SingleLineBadge(
                          label: w.statusAktif == StatusAktif.meninggal
                              ? 'Meninggal'
                              : 'Pindah Keluar',
                          tone: BadgeTone.danger,
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () => _openMutasiSheet(context, ref, w),
                          icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                          label: const Text(
                            'Mutasi',
                            maxLines: 1,
                            softWrap: false,
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 46),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              useSafeArea: true,
                              builder: (_) => BuatSuratSheet(detail: detail),
                            );
                          },
                          icon: const Icon(
                            Icons.description_outlined,
                            size: 18,
                          ),
                          label: const Text(
                            'Surat',
                            maxLines: 1,
                            softWrap: false,
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 46),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                        ),
                      ),
                      if (hasPhone) ...[
                        const SizedBox(width: 8),
                        CozyIconButton(
                          onPressed: () => _openWhatsApp(context, w.noTelepon),
                          icon: Icons.chat_outlined,
                          tooltip: 'WhatsApp',
                          accent: true,
                          size: 46,
                        ),
                      ],
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),
              const CozySectionHeader(title: 'IDENTITAS & ALAMAT'),
              CozyGroupedCard(
                children: [
                  _MonoInfoRow(
                    label: 'NIK',
                    value: DataNormalizer.formatIdSpaced(w.nik),
                    onCopy: () => _copyText(context, 'NIK', w.nik),
                  ),
                  if (w.noKk != null && w.noKk!.isNotEmpty)
                    _MonoInfoRow(
                      label: 'No. Kartu Keluarga',
                      value: DataNormalizer.formatIdSpaced(w.noKk!),
                      onCopy: () => _copyText(context, 'No. KK', w.noKk!),
                      onTap: () => context.push('/kk/${w.noKk}'),
                      showChevron: true,
                    )
                  else
                    const _KeyValueRow(
                      label: 'Kartu Keluarga',
                      value: 'Individu tanpa KK',
                    ),
                  _KeyValueRow(
                    label: 'Alamat Domisili',
                    value: [
                      if (detail.alamatEfektif.isNotEmpty) detail.alamatEfektif,
                      if (detail.rtEfektif.isNotEmpty ||
                          detail.rwEfektif.isNotEmpty)
                        'RT ${detail.rtEfektif.isEmpty ? "-" : detail.rtEfektif} / RW ${detail.rwEfektif.isEmpty ? "-" : detail.rwEfektif}',
                      if (detail.kelurahanEfektif.isNotEmpty)
                        'Kel. ${detail.kelurahanEfektif}',
                    ].where((e) => e.isNotEmpty).join(', '),
                  ),
                  if (w.alamatLuar.isNotEmpty)
                    _KeyValueRow(
                      label: w.statusKtp == StatusKtp.luar
                          ? 'Alamat KTP Asal'
                          : 'Alamat Luar / Rantau',
                      value: w.alamatLuar,
                    ),
                  if (w.penanggungJawab.isNotEmpty)
                    _KeyValueRow(
                      label: 'Penanggung Jawab',
                      value: w.penanggungJawab,
                    ),
                ],
              ),

              const SizedBox(height: 24),
              const CozySectionHeader(title: 'DATA KEPENDUDUKAN'),
              CozyGroupedCard(
                children: [
                  _KeyValueRow(
                    label: 'Tempat, Tanggal Lahir',
                    value: [
                      if (w.tempatLahir.isNotEmpty) w.tempatLahir,
                      DataNormalizer.formatDateId(w.tanggalLahir),
                    ].join(', '),
                  ),
                  _KeyValueRow(
                    label: 'Hubungan Keluarga',
                    value: w.hubunganKeluarga,
                  ),
                  _KeyValueRow(
                    label: 'Status Perkawinan',
                    value: w.statusPerkawinan,
                  ),
                  _KeyValueRow(label: 'Agama', value: w.agama),
                  _KeyValueRow(
                    label: 'Golongan Darah',
                    value: w.golonganDarah,
                  ),
                  _KeyValueRow(label: 'Pendidikan', value: w.pendidikan),
                  _KeyValueRow(label: 'Pekerjaan', value: w.pekerjaan),
                  _KeyValueRow(
                    label: 'Kewarganegaraan',
                    value: w.kewarganegaraan,
                  ),
                  if (w.noTelepon.isNotEmpty)
                    _KeyValueRow(label: 'Telepon / WA', value: w.noTelepon),
                  if (w.namaAyah.isNotEmpty || w.namaIbu.isNotEmpty)
                    _KeyValueRow(
                      label: 'Orang Tua',
                      value:
                          'Ayah: ${w.namaAyah.isEmpty ? "-" : w.namaAyah}\nIbu: ${w.namaIbu.isEmpty ? "-" : w.namaIbu}',
                    ),
                ],
              ),

              const SizedBox(height: 24),
              CozySectionHeader(
                title: 'TAG & LABEL',
                trailing: TextButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => TagAssignSheet(
                        scope: TagScope.warga,
                        title: 'Kelola Tag Warga',
                        initialTagIds: detail.tags.map((t) => t.id).toSet(),
                        onSave: (ids) => ref
                            .read(tagDaoProvider)
                            .setTagsForWarga(w.id, ids),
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
                      'Belum ada tag. Ketuk "Kelola" untuk memberi label seperti Lansia atau Penerima Bansos.',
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

              const SizedBox(height: 24),
              CozySectionHeader(
                title: 'RIWAYAT MUTASI',
                trailing: _canUndoLatest(detail.mutasiHistory)
                    ? TextButton.icon(
                        onPressed: () => _undoMutasi(context, ref, w.id),
                        icon: const Icon(Icons.undo_rounded, size: 16),
                        label: const Text('Undo Terakhir'),
                        style: TextButton.styleFrom(
                          foregroundColor: c.accent,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      )
                    : null,
              ),
              CozyGroupedCard(
                children: detail.mutasiHistory.isEmpty
                    ? [
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            'Belum ada riwayat mutasi tercatat.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ]
                    : detail.mutasiHistory.map((m) {
                        final isMeninggalLog =
                            m.jenisMutasi == JenisMutasi.meninggal;
                        final details = <String>[
                          DataNormalizer.formatDateId(m.tanggalMutasi),
                          if (m.jamMeninggal != null &&
                              m.jamMeninggal!.isNotEmpty)
                            'Pukul ${m.jamMeninggal}',
                          if (m.alamatTerkait.isNotEmpty) m.alamatTerkait,
                          if (m.tempatMeninggal != null &&
                              m.tempatMeninggal!.isNotEmpty)
                            'Tempat wafat: ${m.tempatMeninggal}',
                          if (m.metodePemakaman != null &&
                              m.metodePemakaman!.isNotEmpty)
                            m.metodePemakaman!,
                          if (m.tanggalPemakaman != null &&
                              m.tanggalPemakaman!.isNotEmpty)
                            'Makam: ${DataNormalizer.formatDateId(m.tanggalPemakaman!)}'
                            '${(m.jamPemakaman != null && m.jamPemakaman!.isNotEmpty) ? " (${m.jamPemakaman})" : ""}',
                          if ((m.tanggalPemakaman == null ||
                                  m.tanggalPemakaman!.isEmpty) &&
                              m.jamPemakaman != null &&
                              m.jamPemakaman!.isNotEmpty)
                            'Jam makam: ${m.jamPemakaman}',
                          if (m.tempatPemakaman != null &&
                              m.tempatPemakaman!.isNotEmpty)
                            'Lokasi: ${m.tempatPemakaman}',
                          if (m.keterangan.isNotEmpty) m.keterangan,
                        ];
                        return InkWell(
                          onTap: isMeninggalLog
                              ? () => showModalBottomSheet<void>(
                                    context: context,
                                    isScrollControlled: true,
                                    useSafeArea: true,
                                    builder: (_) => _EditDetailKematianSheet(
                                      log: m,
                                      namaWarga: w.nama,
                                    ),
                                  )
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _mutasiFullLabel(m.jenisMutasi),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        details.join(' · '),
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                      if (isMeninggalLog) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          'Ketuk untuk melengkapi / edit detail wafat & pemakaman',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                                color: c.accent,
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SingleLineBadge(
                                  label: _mutasiShortBadge(m.jenisMutasi),
                                  compact: true,
                                  tone: _mutasiTone(m.jenisMutasi),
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
    );
  }
}

class _MonoInfoRow extends StatelessWidget {
  const _MonoInfoRow({
    required this.label,
    required this.value,
    required this.onCopy,
    this.onTap,
    this.showChevron = false,
  });

  final String label;
  final String value;
  final VoidCallback onCopy;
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
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 3),
                  Text(
                    value,
                    style: AppTheme.monoStyle(
                      context,
                      color: c.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onCopy,
              icon: Icon(Icons.copy_rounded, size: 18, color: c.textSecondary),
              tooltip: 'Salin',
            ),
            if (showChevron)
              Icon(Icons.chevron_right_rounded, size: 20, color: c.textTertiary),
          ],
        ),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 3),
          Text(
            value.trim().isEmpty ? '—' : value.trim(),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet pencatatan kejadian mutasi penduduk.
class _MutasiActionSheet extends ConsumerStatefulWidget {
  const _MutasiActionSheet({required this.warga});

  final WargaRow warga;

  @override
  ConsumerState<_MutasiActionSheet> createState() => _MutasiActionSheetState();
}

class _MutasiActionSheetState extends ConsumerState<_MutasiActionSheet> {
  String _selectedJenis = JenisMutasi.merantau;
  DateTime _tanggal = DateTime.now();
  DateTime? _tanggalPemakaman = DateTime.now();
  final _alamatCtrl = TextEditingController();
  final _ketCtrl = TextEditingController();
  final _jamWafatCtrl = TextEditingController();
  final _tempatWafatCtrl = TextEditingController();
  final _metodeMakamCtrl = TextEditingController();
  final _jamMakamCtrl = TextEditingController();
  final _tempatMakamCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Pilih default paling relevan berdasarkan status warga saat ini
    if (widget.warga.statusDomisili == StatusDomisili.nonDomisili &&
        widget.warga.statusAktif == StatusAktif.aktif) {
      _selectedJenis = JenisMutasi.kembaliDomisili;
    } else if (widget.warga.statusKtp == StatusKtp.luar) {
      _selectedJenis = JenisMutasi.alihKtp;
    }
  }

  @override
  void dispose() {
    _alamatCtrl.dispose();
    _ketCtrl.dispose();
    _jamWafatCtrl.dispose();
    _tempatWafatCtrl.dispose();
    _metodeMakamCtrl.dispose();
    _jamMakamCtrl.dispose();
    _tempatMakamCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseInitialTime(ctrl.text),
      helpText: 'PILIH JAM (24 JAM)',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      ctrl.text = '$hh:$mm';
    }
  }

  TimeOfDay _parseInitialTime(String raw) {
    final match = RegExp(r'^(\d{1,2})[:.](\d{2})$').firstMatch(raw.trim());
    if (match != null) {
      final h = int.tryParse(match.group(1)!);
      final m = int.tryParse(match.group(2)!);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        return TimeOfDay(hour: h, minute: m);
      }
    }
    return TimeOfDay.now();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    try {
      final isWafat = _selectedJenis == JenisMutasi.meninggal;
      final res = await ref.read(mutasiDaoProvider).catatMutasiWarga(
            wargaId: widget.warga.id,
            jenisMutasi: _selectedJenis,
            tanggalMutasi: DataNormalizer.toIsoDate(_tanggal),
            alamatTerkait: _alamatCtrl.text,
            keterangan: _ketCtrl.text,
            jamMeninggal: isWafat && _jamWafatCtrl.text.trim().isNotEmpty
                ? _jamWafatCtrl.text.trim()
                : null,
            tempatMeninggal: isWafat && _tempatWafatCtrl.text.trim().isNotEmpty
                ? _tempatWafatCtrl.text.trim()
                : null,
            metodePemakaman: isWafat && _metodeMakamCtrl.text.trim().isNotEmpty
                ? _metodeMakamCtrl.text.trim()
                : null,
            tanggalPemakaman: isWafat && _tanggalPemakaman != null
                ? DataNormalizer.toIsoDate(_tanggalPemakaman!)
                : null,
            jamPemakaman: isWafat && _jamMakamCtrl.text.trim().isNotEmpty
                ? _jamMakamCtrl.text.trim()
                : null,
            tempatPemakaman: isWafat && _tempatMakamCtrl.text.trim().isNotEmpty
                ? _tempatMakamCtrl.text.trim()
                : null,
          );
      if (mounted) Navigator.of(context).pop(res);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mencatat mutasi: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isWafat = _selectedJenis == JenisMutasi.meninggal;
    final needsAlamat = _selectedJenis == JenisMutasi.merantau ||
        _selectedJenis == JenisMutasi.pindahKeluar;

    return CozySheetBody(
      title: 'Catat Mutasi',
      subtitle: widget.warga.nama,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CozyDropdownField<String>(
            label: 'Jenis Mutasi',
            value: _selectedJenis,
            options: const [
              CozyDropdownOption(
                value: JenisMutasi.merantau,
                label: 'Merantau (Non-Domisili)',
                subtitle: 'KTP masih setempat, fisik tinggal di luar wilayah',
              ),
              CozyDropdownOption(
                value: JenisMutasi.kembaliDomisili,
                label: 'Kembali Tinggal di Sini',
                subtitle: 'Mengembalikan status ke Domisili aktif',
              ),
              CozyDropdownOption(
                value: JenisMutasi.alihKtp,
                label: 'Alih KTP Jadi Warga Tetap',
                subtitle: 'Pendatang yang sudah mengurus KTP/KK setempat',
              ),
              CozyDropdownOption(
                value: JenisMutasi.pindahKeluar,
                label: 'Pindah Keluar Permanen',
                subtitle: 'Cabut berkas atau selesai kos/kontrak',
              ),
              CozyDropdownOption(
                value: JenisMutasi.meninggal,
                label: 'Meninggal Dunia',
                subtitle: 'Catat data wafat & pemakaman untuk arsip/surat',
              ),
            ],
            onChanged: (v) {
              if (v != null) setState(() => _selectedJenis = v);
            },
          ),
              const SizedBox(height: 12),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _tanggal,
                    firstDate: DateTime(2000),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (picked != null) setState(() => _tanggal = picked);
                },
                borderRadius: BorderRadius.circular(14),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Kejadian',
                    suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
                  ),
                  child: Text(
                    DataNormalizer.formatDateId(
                      DataNormalizer.toIsoDate(_tanggal),
                    ),
                  ),
                ),
              ),
              if (needsAlamat) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: _alamatCtrl,
                  decoration: InputDecoration(
                    labelText: _selectedJenis == JenisMutasi.merantau
                        ? 'Kota / Alamat Rantau'
                        : 'Alamat Tujuan Pindah',
                    hintText: 'Contoh: Jakarta Selatan',
                  ),
                ),
              ],
              if (isWafat) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _jamWafatCtrl,
                        decoration: InputDecoration(
                          labelText: 'Jam Wafat',
                          hintText: '06:30',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.access_time_rounded, size: 18),
                            tooltip: 'Pilih jam',
                            onPressed: () => _pickTime(_jamWafatCtrl),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _tempatWafatCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tempat Wafat',
                          hintText: 'RS / Rumah',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _tanggalPemakaman ?? _tanggal,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now().add(const Duration(days: 60)),
                          );
                          if (picked != null) {
                            setState(() => _tanggalPemakaman = picked);
                          }
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: 'Tanggal Pemakaman',
                            suffixIcon: _tanggalPemakaman != null
                                ? IconButton(
                                    icon: const Icon(Icons.close_rounded, size: 16),
                                    tooltip: 'Kosongkan',
                                    onPressed: () =>
                                        setState(() => _tanggalPemakaman = null),
                                  )
                                : const Icon(Icons.calendar_today_outlined, size: 18),
                          ),
                          child: Text(
                            _tanggalPemakaman == null
                                ? 'Belum ditentukan'
                                : DataNormalizer.formatDateId(
                                    DataNormalizer.toIsoDate(_tanggalPemakaman!),
                                  ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _jamMakamCtrl,
                        decoration: InputDecoration(
                          labelText: 'Jam Pemakaman',
                          hintText: '14:00',
                          suffixIcon: IconButton(
                            icon: const Icon(Icons.access_time_rounded, size: 18),
                            tooltip: 'Pilih jam',
                            onPressed: () => _pickTime(_jamMakamCtrl),
                          ),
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
                        controller: _metodeMakamCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Metode',
                          hintText: 'Dimakamkan / Dikremasi',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _tempatMakamCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi Pemakaman',
                          hintText: 'TPU Setempat',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 12),
              TextField(
                controller: _ketCtrl,
                decoration: const InputDecoration(
                  labelText: 'Keterangan (Opsional)',
                  hintText: 'Catatan tambahan untuk Buku Mutasi',
                ),
              ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? 'Menyimpan...' : 'Simpan Mutasi'),
          ),
        ],
      ),
    );
  }
}

/// Bottom Sheet untuk mengedit / melengkapi detail wafat & pemakaman
/// pada warga yang sudah tercatat meninggal (untuk kebutuhan Surat Kematian).
class _EditDetailKematianSheet extends ConsumerStatefulWidget {
  const _EditDetailKematianSheet({
    required this.log,
    required this.namaWarga,
  });

  final LogMutasiRow log;
  final String namaWarga;

  @override
  ConsumerState<_EditDetailKematianSheet> createState() =>
      _EditDetailKematianSheetState();
}

class _EditDetailKematianSheetState
    extends ConsumerState<_EditDetailKematianSheet> {
  late DateTime _tglWafat;
  DateTime? _tglMakam;
  late final TextEditingController _jamWafatCtrl;
  late final TextEditingController _tempatWafatCtrl;
  late final TextEditingController _metodeMakamCtrl;
  late final TextEditingController _jamMakamCtrl;
  late final TextEditingController _tempatMakamCtrl;
  late final TextEditingController _ketCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tglWafat = DateTime.tryParse(widget.log.tanggalMutasi) ?? DateTime.now();
    _tglMakam = widget.log.tanggalPemakaman != null
        ? DateTime.tryParse(widget.log.tanggalPemakaman!)
        : null;
    _jamWafatCtrl = TextEditingController(text: widget.log.jamMeninggal ?? '');
    _tempatWafatCtrl =
        TextEditingController(text: widget.log.tempatMeninggal ?? '');
    _metodeMakamCtrl =
        TextEditingController(text: widget.log.metodePemakaman ?? '');
    _jamMakamCtrl = TextEditingController(text: widget.log.jamPemakaman ?? '');
    _tempatMakamCtrl =
        TextEditingController(text: widget.log.tempatPemakaman ?? '');
    _ketCtrl = TextEditingController(text: widget.log.keterangan);
  }

  @override
  void dispose() {
    _jamWafatCtrl.dispose();
    _tempatWafatCtrl.dispose();
    _metodeMakamCtrl.dispose();
    _jamMakamCtrl.dispose();
    _tempatMakamCtrl.dispose();
    _ketCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime(TextEditingController ctrl) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _parseInitialTime(ctrl.text),
      helpText: 'PILIH JAM (24 JAM)',
      cancelText: 'Batal',
      confirmText: 'Pilih',
      builder: (ctx, child) => MediaQuery(
        data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (picked != null) {
      final hh = picked.hour.toString().padLeft(2, '0');
      final mm = picked.minute.toString().padLeft(2, '0');
      ctrl.text = '$hh:$mm';
    }
  }

  TimeOfDay _parseInitialTime(String raw) {
    final match = RegExp(r'^(\d{1,2})[:.](\d{2})$').firstMatch(raw.trim());
    if (match != null) {
      final h = int.tryParse(match.group(1)!);
      final m = int.tryParse(match.group(2)!);
      if (h != null && m != null && h >= 0 && h < 24 && m >= 0 && m < 60) {
        return TimeOfDay(hour: h, minute: m);
      }
    }
    return TimeOfDay.now();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(mutasiDaoProvider).updateDetailKematian(
            mutasiId: widget.log.id,
            tanggalMutasi: DataNormalizer.toIsoDate(_tglWafat),
            jamMeninggal: _jamWafatCtrl.text.trim().isNotEmpty
                ? _jamWafatCtrl.text.trim()
                : null,
            tempatMeninggal: _tempatWafatCtrl.text.trim().isNotEmpty
                ? _tempatWafatCtrl.text.trim()
                : null,
            metodePemakaman: _metodeMakamCtrl.text.trim().isNotEmpty
                ? _metodeMakamCtrl.text.trim()
                : null,
            tanggalPemakaman: _tglMakam != null
                ? DataNormalizer.toIsoDate(_tglMakam!)
                : null,
            jamPemakaman: _jamMakamCtrl.text.trim().isNotEmpty
                ? _jamMakamCtrl.text.trim()
                : null,
            tempatPemakaman: _tempatMakamCtrl.text.trim().isNotEmpty
                ? _tempatMakamCtrl.text.trim()
                : null,
            keterangan: _ketCtrl.text,
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Detail wafat & pemakaman diperbarui.')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return CozySheetBody(
      title: 'Edit Detail Wafat & Pemakaman',
      subtitle: widget.namaWarga,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: _tglWafat,
                firstDate: DateTime(1950),
                lastDate: DateTime.now().add(const Duration(days: 30)),
              );
              if (picked != null) setState(() => _tglWafat = picked);
            },
            borderRadius: BorderRadius.circular(14),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Tanggal Meninggal',
                suffixIcon: Icon(Icons.calendar_today_outlined, size: 18),
              ),
              child: Text(
                DataNormalizer.formatDateId(DataNormalizer.toIsoDate(_tglWafat)),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _jamWafatCtrl,
                  decoration: InputDecoration(
                    labelText: 'Jam Wafat',
                    hintText: '06:30',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.access_time_rounded, size: 18),
                      tooltip: 'Pilih jam',
                      onPressed: () => _pickTime(_jamWafatCtrl),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _tempatWafatCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Tempat Wafat',
                    hintText: 'RS / Rumah',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _tglMakam ?? _tglWafat,
                      firstDate: DateTime(1950),
                      lastDate: DateTime.now().add(const Duration(days: 60)),
                    );
                    if (picked != null) setState(() => _tglMakam = picked);
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Tanggal Pemakaman',
                      suffixIcon: _tglMakam != null
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded, size: 16),
                              tooltip: 'Kosongkan',
                              onPressed: () => setState(() => _tglMakam = null),
                            )
                          : const Icon(Icons.calendar_today_outlined, size: 18),
                    ),
                    child: Text(
                      _tglMakam == null
                          ? 'Belum ditentukan'
                          : DataNormalizer.formatDateId(
                              DataNormalizer.toIsoDate(_tglMakam!),
                            ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _jamMakamCtrl,
                  decoration: InputDecoration(
                    labelText: 'Jam Pemakaman',
                    hintText: '14:00',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.access_time_rounded, size: 18),
                      tooltip: 'Pilih jam',
                      onPressed: () => _pickTime(_jamMakamCtrl),
                    ),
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
                  controller: _metodeMakamCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Metode',
                    hintText: 'Dimakamkan / Dikremasi',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _tempatMakamCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi Pemakaman',
                    hintText: 'TPU Setempat',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ketCtrl,
            decoration: const InputDecoration(
              labelText: 'Keterangan (Opsional)',
            ),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Menyimpan...' : 'Simpan Perubahan'),
          ),
        ],
      ),
    );
  }
}

String _hunianLabel(String hunian) {
  return switch (hunian) {
    JenisHunian.kontrak => 'Kontrak',
    JenisHunian.kos => 'Kos',
    JenisHunian.menumpang => 'Menumpang',
    _ => 'Hunian Tetap',
  };
}

String _mutasiFullLabel(String jenis) {
  return switch (jenis) {
    JenisMutasi.lahir => 'Kelahiran Baru',
    JenisMutasi.masuk => 'Pendatang Masuk',
    JenisMutasi.merantau => 'Merantau (Non-Domisili)',
    JenisMutasi.kembaliDomisili => 'Kembali Domisili',
    JenisMutasi.alihKtp => 'Alih KTP Setempat',
    JenisMutasi.pindahKeluar => 'Pindah Keluar',
    JenisMutasi.meninggal => 'Meninggal Dunia',
    _ => jenis,
  };
}

String _mutasiShortBadge(String jenis) {
  return switch (jenis) {
    JenisMutasi.lahir => '+ Lahir',
    JenisMutasi.masuk => '+ Masuk',
    JenisMutasi.merantau => 'Rantau',
    JenisMutasi.kembaliDomisili => '+ Kembali',
    JenisMutasi.alihKtp => 'Alih KTP',
    JenisMutasi.pindahKeluar => '− Pindah',
    JenisMutasi.meninggal => 'Wafat',
    _ => jenis,
  };
}

BadgeTone _mutasiTone(String jenis) {
  return switch (jenis) {
    JenisMutasi.lahir ||
    JenisMutasi.masuk ||
    JenisMutasi.kembaliDomisili =>
      BadgeTone.success,
    JenisMutasi.pindahKeluar || JenisMutasi.meninggal => BadgeTone.danger,
    JenisMutasi.merantau => BadgeTone.warning,
    _ => BadgeTone.terracotta,
  };
}
