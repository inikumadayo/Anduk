import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/database/app_database.dart';
import '../../core/models/pbb_models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/data_normalizer.dart';
import '../../core/utils/nop_formatter.dart';
import '../../shared/widgets/cozy_empty_state.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';
import 'pbb_sheets.dart';

final _objekPbbDetailProvider =
    StreamProvider.autoDispose.family<ObjekPbbRow?, int>((ref, objekId) {
  return ref.watch(pbbDaoProvider).watchObjekById(objekId);
});

final _spptHistoryProvider =
    StreamProvider.autoDispose.family<List<SpptTahunanRow>, int>((ref, objekId) {
  return ref.watch(pbbDaoProvider).watchSpptHistoryForObjek(objekId);
});

final _childrenObjekProvider =
    StreamProvider.autoDispose.family<List<ObjekPbbRow>, String>((ref, nop) {
  return ref.watch(pbbDaoProvider).watchChildrenObjek(nop);
});

/// Layar Detail Master Objek PBB: NOP, Pemilik vs Penerima, Riwayat Multi-Tahun, & Split NOP.
class PbbDetailScreen extends ConsumerWidget {
  const PbbDetailScreen({super.key, required this.objekId});

  final int objekId;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, ObjekPbbRow obj) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Objek PBB?'),
        content: Text(
          'NOP ${NopFormatter.format(obj.nop)} beserta seluruh riwayat distribusi tahunannya akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.cozy.danger,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(pbbDaoProvider).deleteObjekPbb(obj.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Objek PBB dihapus.')),
        );
        context.pop();
      }
    }
  }

  Future<void> _openWhatsApp(BuildContext context, WidgetRef ref, ObjekPbbRow obj) async {
    String phone = obj.noTeleponPenerima;
    if (phone.trim().isEmpty && obj.penerimaWargaId != null) {
      final w = await ref.read(wargaDaoProvider).findById(obj.penerimaWargaId!);
      phone = w?.noTelepon ?? '';
    }
    final wa = DataNormalizer.normalizeWhatsAppNumber(phone);
    if (wa == null || wa.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nomor telepon penerima belum tercatat.')),
        );
      }
      return;
    }
    final tahun = ref.read(pbbActiveYearProvider);
    final profil = ref.read(profilWilayahProvider);
    final msg =
        'Assalamualaikum / Selamat pagi Bapak/Ibu ${obj.namaPenerima.isNotEmpty ? obj.namaPenerima : obj.namaPemilik},\n'
        'SPPT PBB Tahun $tahun (${profil.namaWilayah}) untuk NOP ${NopFormatter.format(obj.nop)} a.n. ${obj.namaPemilik} sudah tersedia. Mohon konfirmasi pengambilan/pengantaran. Terima kasih.';
    final uri = Uri.parse('https://wa.me/$wa?text=${Uri.encodeComponent(msg)}');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.cozy;
    final objAsync = ref.watch(_objekPbbDetailProvider(objekId));
    final historyAsync = ref.watch(_spptHistoryProvider(objekId));
    final activeYear = ref.watch(pbbActiveYearProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Objek PBB'),
        actions: [
          if (objAsync.value != null) ...[
            CozyIconButton(
              icon: Icons.edit_outlined,
              tooltip: 'Edit Objek PBB',
              onPressed: () => context.push('/pbb/$objekId/edit'),
            ),
            const SizedBox(width: 8),
            CozyIconButton(
              icon: Icons.delete_outline_rounded,
              tooltip: 'Hapus Objek PBB',
              onPressed: () => _confirmDelete(context, ref, objAsync.value!),
            ),
          ],
        ],
      ),
      body: objAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => CozyEmptyState(
          icon: Icons.error_outline_rounded,
          title: 'Gagal memuat objek PBB',
          subtitle: '$e',
        ),
        data: (obj) {
          if (obj == null) {
            return const CozyEmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Objek PBB tidak ditemukan',
              subtitle: 'Data mungkin sudah dihapus.',
            );
          }

          final statusObj = PbbStatusObjek.fromDb(obj.statusObjek);
          final statusTone = switch (statusObj) {
            PbbStatusObjek.aktif => BadgeTone.success,
            PbbStatusObjek.dipecah => BadgeTone.warning,
            PbbStatusObjek.nonaktif => BadgeTone.neutral,
          };
          final childrenAsync = ref.watch(_childrenObjekProvider(obj.nop));
          final history = historyAsync.value ?? const [];

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              // Kartu Identitas NOP
              CozyGroupedCard(
                padding: const EdgeInsets.all(20),
                showDividers: false,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'NOMOR OBJEK PAJAK (NOP)',
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                      SingleLineBadge(
                        label: statusObj.label,
                        tone: statusTone,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          NopFormatter.format(obj.nop),
                          style: AppTheme.monoStyle(
                            context,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Salin NOP',
                        icon: Icon(Icons.copy_rounded, size: 18, color: c.textMuted),
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: NopFormatter.format(obj.nop)),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('NOP disalin ke clipboard.')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    [
                      if (obj.alamatObjek.isNotEmpty) obj.alamatObjek,
                      if (obj.rt.isNotEmpty || obj.rw.isNotEmpty)
                        'RT ${obj.rt.isEmpty ? "-" : obj.rt} / RW ${obj.rw.isEmpty ? "-" : obj.rw}',
                    ].join(' · '),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: c.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      SingleLineBadge(
                        label: obj.jenisTanah,
                        tone: BadgeTone.terracotta,
                      ),
                      SingleLineBadge(
                        label: 'Tanah ${obj.luasTanah.toStringAsFixed(0)} m²',
                        tone: BadgeTone.neutral,
                      ),
                      if (obj.luasBangunan > 0)
                        SingleLineBadge(
                          label: 'Bangunan ${obj.luasBangunan.toStringAsFixed(0)} m²',
                          tone: BadgeTone.neutral,
                        ),
                      if (obj.nib.isNotEmpty)
                        SingleLineBadge(
                          label: 'NIB ${obj.nib}',
                          tone: BadgeTone.neutral,
                        ),
                    ],
                  ),
                  if (obj.indukNop != null && obj.indukNop!.isNotEmpty) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.subtle,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.call_split_rounded, size: 16, color: c.accent),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Pecahan dari NOP ${NopFormatter.format(obj.indukNop!)}',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (statusObj == PbbStatusObjek.aktif) ...[
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final splitted = await showPbbSplitNopSheet(
                                context: context,
                                parent: obj,
                                activeYear: activeYear,
                              );
                              if (splitted == true && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'NOP berhasil dipecah. Induk diarsipkan sebagai Dipecah.',
                                    ),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.call_split_rounded, size: 18),
                            label: const Text('Pecah NOP'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: c.sage,
                              foregroundColor: Colors.white,
                            ),
                            onPressed: () => _openWhatsApp(context, ref, obj),
                            icon: const Icon(Icons.chat_outlined, size: 18),
                            label: const Text('Chat WA'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 24),
              const CozySectionHeader(title: 'PEMILIK & PENERIMA SPPT'),
              CozyGroupedCard(
                children: [
                  CozyActionTile(
                    icon: Icons.badge_outlined,
                    title: obj.namaPemilik.isEmpty ? '—' : obj.namaPemilik,
                    subtitle: [
                      'Pemilik tertera di SPPT',
                      if (obj.alamatPemilik.isNotEmpty) obj.alamatPemilik,
                    ].join(' · '),
                    badgeText: obj.pemilikWargaId != null ? 'Warga' : null,
                    badgeTone: BadgeTone.success,
                    showChevron: obj.pemilikWargaId != null,
                    onTap: obj.pemilikWargaId != null
                        ? () => context.push('/warga/${obj.pemilikWargaId}')
                        : null,
                  ),
                  CozyActionTile(
                    icon: Icons.person_pin_circle_outlined,
                    iconBg: c.accentSoft,
                    iconColor: c.accent,
                    title: obj.namaPenerima.isEmpty
                        ? (obj.namaPemilik.isEmpty ? '—' : obj.namaPemilik)
                        : obj.namaPenerima,
                    subtitle: [
                      'Penerima fisik SPPT',
                      if (obj.alamatPenerima.isNotEmpty) obj.alamatPenerima,
                      if (obj.noTeleponPenerima.isNotEmpty) obj.noTeleponPenerima,
                    ].join(' · '),
                    badgeText: obj.penerimaWargaId != null ? 'Warga' : null,
                    badgeTone: BadgeTone.success,
                    showChevron: obj.penerimaWargaId != null,
                    onTap: obj.penerimaWargaId != null
                        ? () => context.push('/warga/${obj.penerimaWargaId}')
                        : null,
                  ),
                  if (obj.catatan.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                      child: Text(
                        'Catatan: ${obj.catatan}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                ],
              ),

              if ((childrenAsync.value ?? const []).isNotEmpty) ...[
                const SizedBox(height: 24),
                const CozySectionHeader(title: 'HASIL PECAHAN NOP'),
                CozyGroupedCard(
                  children: (childrenAsync.value ?? const []).map((child) {
                    return CozyActionTile(
                      icon: Icons.subdirectory_arrow_right_rounded,
                      title: NopFormatter.format(child.nop),
                      subtitle:
                          '${child.namaPemilik} · Tanah ${child.luasTanah.toStringAsFixed(0)} m²',
                      badgeText: PbbStatusObjek.fromDb(child.statusObjek).label,
                      badgeTone: BadgeTone.success,
                      onTap: () => context.push('/pbb/${child.id}'),
                    );
                  }).toList(),
                ),
              ],

              const SizedBox(height: 24),
              const CozySectionHeader(title: 'RIWAYAT DISTRIBUSI MULTI-TAHUN'),
              if (history.isEmpty)
                const CozyGroupedCard(
                  padding: EdgeInsets.all(18),
                  showDividers: false,
                  children: [
                    Text('Belum ada catatan distribusi tahunan untuk objek ini.'),
                  ],
                )
              else
                CozyGroupedCard(
                  children: history.map((h) {
                    final st = PbbStatusDistribusi.fromDb(h.statusDistribusi);
                    final subParts = <String>[
                      if (h.tanggalDibagikan != null &&
                          h.tanggalDibagikan!.isNotEmpty)
                        DataNormalizer.formatDateId(h.tanggalDibagikan!),
                      if (h.diterimaOleh.isNotEmpty) 'Oleh: ${h.diterimaOleh}',
                      if (h.keterangan.isNotEmpty) h.keterangan,
                    ];
                    return CozyActionTile(
                      icon: Icons.calendar_today_outlined,
                      iconBg: st.isSelesai ? c.sageSoft : c.subtle,
                      iconColor: st.isSelesai ? c.sage : c.textMuted,
                      title: 'Tahun Pajak ${h.tahunPajak}',
                      subtitle: subParts.isEmpty
                          ? 'Ketuk untuk ubah status distribusi'
                          : subParts.join(' · '),
                      badgeText: st.label,
                      badgeTone: pbbStatusBadgeTone(st),
                      onTap: () => showPbbStatusSheet(
                        context: context,
                        ref: ref,
                        spptId: h.id,
                        nopFormatted: NopFormatter.format(obj.nop),
                        tahunPajak: h.tahunPajak,
                        initialStatus: st,
                        initialDiterimaOleh: h.diterimaOleh,
                        initialKeterangan: h.keterangan,
                      ),
                    );
                  }).toList(),
                ),
            ],
          );
        },
      ),
    );
  }
}
