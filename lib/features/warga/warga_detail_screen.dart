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
                        final details = <String>[
                          DataNormalizer.formatDateId(m.tanggalMutasi),
                          if (m.alamatTerkait.isNotEmpty) m.alamatTerkait,
                          if (m.keterangan.isNotEmpty) m.keterangan,
                          if (m.tempatMeninggal != null &&
                              m.tempatMeninggal!.isNotEmpty)
                            'Tempat wafat: ${m.tempatMeninggal}',
                          if (m.tempatPemakaman != null &&
                              m.tempatPemakaman!.isNotEmpty)
                            'Pemakaman: ${m.tempatPemakaman}',
                        ];
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 14,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
  final _alamatCtrl = TextEditingController();
  final _ketCtrl = TextEditingController();
  final _jamWafatCtrl = TextEditingController();
  final _tempatWafatCtrl = TextEditingController();
  final _metodeMakamCtrl = TextEditingController();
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
    _tempatMakamCtrl.dispose();
    super.dispose();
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
                        decoration: const InputDecoration(
                          labelText: 'Jam Wafat',
                          hintText: '06:30',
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
                      child: TextField(
                        controller: _metodeMakamCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Metode',
                          hintText: 'Dimakamkan',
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
