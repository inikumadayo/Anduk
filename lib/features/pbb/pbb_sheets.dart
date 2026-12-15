import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/models/pbb_models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/data_normalizer.dart';
import '../../core/utils/nop_formatter.dart';
import '../../shared/widgets/cozy_sheet_shell.dart';
import '../../shared/widgets/single_line_badge.dart';

/// Mengembalikan warna semantik BadgeTone untuk status distribusi SPPT.
BadgeTone pbbStatusBadgeTone(PbbStatusDistribusi status) {
  return switch (status) {
    PbbStatusDistribusi.belum => BadgeTone.neutral,
    PbbStatusDistribusi.dibagikan => BadgeTone.success,
    PbbStatusDistribusi.dititipkan => BadgeTone.warning,
    PbbStatusDistribusi.bermasalah => BadgeTone.danger,
  };
}

/// Bottom Sheet untuk mengubah status distribusi 1 lembar SPPT (`Belum` / `Dibagikan` / `Dititipkan` / `Bermasalah`).
Future<bool?> showPbbStatusSheet({
  required BuildContext context,
  required WidgetRef ref,
  required int spptId,
  required String nopFormatted,
  required int tahunPajak,
  required PbbStatusDistribusi initialStatus,
  String initialDiterimaOleh = '',
  String initialKeterangan = '',
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) => _PbbStatusSheet(
      spptId: spptId,
      nopFormatted: nopFormatted,
      tahunPajak: tahunPajak,
      initialStatus: initialStatus,
      initialDiterimaOleh: initialDiterimaOleh,
      initialKeterangan: initialKeterangan,
    ),
  );
}

class _PbbStatusSheet extends ConsumerStatefulWidget {
  const _PbbStatusSheet({
    required this.spptId,
    required this.nopFormatted,
    required this.tahunPajak,
    required this.initialStatus,
    required this.initialDiterimaOleh,
    required this.initialKeterangan,
  });

  final int spptId;
  final String nopFormatted;
  final int tahunPajak;
  final PbbStatusDistribusi initialStatus;
  final String initialDiterimaOleh;
  final String initialKeterangan;

  @override
  ConsumerState<_PbbStatusSheet> createState() => _PbbStatusSheetState();
}

class _PbbStatusSheetState extends ConsumerState<_PbbStatusSheet> {
  late PbbStatusDistribusi _status;
  late final TextEditingController _diterimaCtrl;
  late final TextEditingController _ketCtrl;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
    _diterimaCtrl = TextEditingController(text: widget.initialDiterimaOleh);
    _ketCtrl = TextEditingController(text: widget.initialKeterangan);
  }

  @override
  void dispose() {
    _diterimaCtrl.dispose();
    _ketCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_status == PbbStatusDistribusi.bermasalah &&
        _ketCtrl.text.trim().isEmpty) {
      setState(() {
        _error = 'Tuliskan keterangan kendala untuk status Bermasalah.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(pbbDaoProvider).updateSpptStatus(
            spptId: widget.spptId,
            status: _status,
            diterimaOleh: _diterimaCtrl.text,
            keterangan: _ketCtrl.text,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal menyimpan: $e';
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return CozySheetBody(
      title: 'Status Distribusi SPPT',
      subtitle: 'Tahun ${widget.tahunPajak} · ${widget.nopFormatted}',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: PbbStatusDistribusi.values.map((s) {
              final selected = _status == s;
              return ChoiceChip(
                selected: selected,
                showCheckmark: false,
                label: Text(
                  s.label,
                  maxLines: 1,
                  softWrap: false,
                ),
                onSelected: (_) => setState(() {
                  _status = s;
                  _error = null;
                }),
              );
            }).toList(),
          ),
          if (_status == PbbStatusDistribusi.dititipkan ||
              _status == PbbStatusDistribusi.dibagikan) ...[
            const SizedBox(height: 16),
            TextField(
              controller: _diterimaCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: _status == PbbStatusDistribusi.dititipkan
                    ? 'Dititipkan Kepada (Nama Tetangga / Kerabat)'
                    : 'Diterima Oleh (Opsional)',
                hintText: 'Contoh: Ibu Siti (Tetangga)',
              ),
            ),
          ],
          const SizedBox(height: 14),
          TextField(
            controller: _ketCtrl,
            maxLines: 2,
            decoration: InputDecoration(
              labelText: _status == PbbStatusDistribusi.bermasalah
                  ? 'Keterangan Kendala (Wajib)'
                  : 'Catatan Distribusi (Opsional)',
              hintText: _status == PbbStatusDistribusi.bermasalah
                  ? 'Contoh: Penerima sudah pindah / alamat tidak ditemukan'
                  : 'Catatan tambahan bila perlu',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: c.danger, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _saving ? null : _save,
            child: Text(_saving ? 'Menyimpan...' : 'Simpan Status'),
          ),
        ],
      ),
    );
  }
}

/// Bottom Sheet Pecah NOP (*Split NOP Soft-Archive*): mengarsipkan induk (`dipecah`)
/// dan membuat 2+ bidang anak baru secara atomik.
Future<bool?> showPbbSplitNopSheet({
  required BuildContext context,
  required ObjekPbbRow parent,
  required int activeYear,
}) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PbbSplitNopSheet(parent: parent, activeYear: activeYear),
  );
}

class _ChildNopControllers {
  _ChildNopControllers({
    required String basePrefix,
    required ObjekPbbRow parent,
    required int index,
  })  : nopCtrl = TextEditingController(text: basePrefix),
        luasTanahCtrl = TextEditingController(),
        luasBangunanCtrl = TextEditingController(),
        pemilikCtrl = TextEditingController(text: parent.namaPemilik),
        penerimaCtrl = TextEditingController(
          text: parent.namaPenerima.isNotEmpty
              ? parent.namaPenerima
              : parent.namaPemilik,
        ),
        alamatCtrl = TextEditingController(text: parent.alamatObjek),
        label = 'Bidang Pecahan #${index + 1}';

  final String label;
  final TextEditingController nopCtrl;
  final TextEditingController luasTanahCtrl;
  final TextEditingController luasBangunanCtrl;
  final TextEditingController pemilikCtrl;
  final TextEditingController penerimaCtrl;
  final TextEditingController alamatCtrl;

  void dispose() {
    nopCtrl.dispose();
    luasTanahCtrl.dispose();
    luasBangunanCtrl.dispose();
    pemilikCtrl.dispose();
    penerimaCtrl.dispose();
    alamatCtrl.dispose();
  }
}

class _PbbSplitNopSheet extends ConsumerStatefulWidget {
  const _PbbSplitNopSheet({
    required this.parent,
    required this.activeYear,
  });

  final ObjekPbbRow parent;
  final int activeYear;

  @override
  ConsumerState<_PbbSplitNopSheet> createState() => _PbbSplitNopSheetState();
}

class _PbbSplitNopSheetState extends ConsumerState<_PbbSplitNopSheet> {
  final List<_ChildNopControllers> _children = [];
  String? _error;
  bool _saving = false;

  String get _nopPrefix =>
      widget.parent.nop.length >= 13 ? widget.parent.nop.substring(0, 13) : '';

  @override
  void initState() {
    super.initState();
    _addChild();
    _addChild();
  }

  void _addChild() {
    setState(() {
      _children.add(
        _ChildNopControllers(
          basePrefix: _nopPrefix,
          parent: widget.parent,
          index: _children.length,
        ),
      );
    });
  }

  void _removeChild(int index) {
    if (_children.length <= 2) return;
    setState(() {
      final removed = _children.removeAt(index);
      removed.dispose();
    });
  }

  @override
  void dispose() {
    for (final c in _children) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final drafts = <SplitNopDraft>[];
    for (var i = 0; i < _children.length; i++) {
      final item = _children[i];
      final cleanNop = NopFormatter.clean(item.nopCtrl.text);
      if (cleanNop.length != 18) {
        setState(() {
          _error = 'NOP pada Bidang #${i + 1} harus tepat 18 digit angka.';
        });
        return;
      }
      drafts.add(
        SplitNopDraft(
          nop: cleanNop,
          alamatObjek: item.alamatCtrl.text.trim(),
          rt: widget.parent.rt,
          rw: widget.parent.rw,
          luasTanah:
              double.tryParse(item.luasTanahCtrl.text.replaceAll(',', '.')) ?? 0,
          luasBangunan: double.tryParse(
                item.luasBangunanCtrl.text.replaceAll(',', '.'),
              ) ??
              0,
          jenisTanah: widget.parent.jenisTanah,
          namaPemilik: item.pemilikCtrl.text.trim(),
          alamatPemilik: widget.parent.alamatPemilik,
          namaPenerima: item.penerimaCtrl.text.trim(),
          alamatPenerima: widget.parent.alamatPenerima,
          noTeleponPenerima: widget.parent.noTeleponPenerima,
        ),
      );
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(pbbDaoProvider).splitObjekPbb(
            parentId: widget.parent.id,
            children: drafts,
            activeYear: widget.activeYear,
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Invalid argument(s): ', '');
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return CozySheetBody(
      title: 'Pecah NOP (Split Bidang)',
      subtitle:
          'NOP induk diarsipkan (dipecah) agar riwayat tahun lalu tetap utuh.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.subtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: c.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'NOP INDUK (AKAN DIARSIPKAN)',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  NopFormatter.format(widget.parent.nop),
                  style: AppTheme.monoStyle(
                    context,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                if (widget.parent.namaPemilik.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Pemilik: ${widget.parent.namaPemilik} · Luas ${widget.parent.luasTanah.toStringAsFixed(0)} m²',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < _children.length; i++) ...[
            Container(
              padding: const EdgeInsets.all(14),
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: c.card,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: c.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Bidang Pecahan #${i + 1}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (_children.length > 2)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => _removeChild(i),
                          icon: Icon(Icons.close_rounded, size: 18, color: c.danger),
                          tooltip: 'Hapus bidang',
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _children[i].nopCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(18),
                    ],
                    style: AppTheme.monoStyle(
                      context,
                      fontSize: 13.5,
                      color: c.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'NOP Baru (18 Digit)',
                      hintText: '18 digit tanpa titik/strip',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _children[i].luasTanahCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Luas Tanah (m²)',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _children[i].luasBangunanCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          decoration: const InputDecoration(
                            labelText: 'Bangunan (m²)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _children[i].pemilikCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama Pemilik'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _children[i].penerimaCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama Penerima SPPT'),
                  ),
                ],
              ),
            ),
          ],
          OutlinedButton.icon(
            onPressed: _addChild,
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Tambah Bidang Pecahan'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: c.danger, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _saving ? null : _submit,
            icon: const Icon(Icons.call_split_rounded, size: 18),
            label: Text(
              _saving
                  ? 'Memproses Pecah NOP...'
                  : 'Simpan Pecah NOP (${_children.length} Bidang)',
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom Sheet Filter Lanjutan PBB (RT, RW, Jenis Tanah, & Arsip Dipecah/Nonaktif).
Future<void> showPbbFilterSheet({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final distinct = await ref.read(pbbDaoProvider).getDistinctRtRw();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _PbbFilterSheet(
      rtOptions: distinct.rtList,
      rwOptions: distinct.rwList,
    ),
  );
}

class _PbbFilterSheet extends ConsumerStatefulWidget {
  const _PbbFilterSheet({
    required this.rtOptions,
    required this.rwOptions,
  });

  final List<String> rtOptions;
  final List<String> rwOptions;

  @override
  ConsumerState<_PbbFilterSheet> createState() => _PbbFilterSheetState();
}

class _PbbFilterSheetState extends ConsumerState<_PbbFilterSheet> {
  late PbbFilterSpec _draft;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(pbbFilterSpecProvider);
  }

  @override
  Widget build(BuildContext context) {
    return CozySheetBody(
      title: 'Filter Distribusi PBB',
      subtitle: 'Saring daftar SPPT tahun ${_draft.tahunPajak}',
      trailing: TextButton(
        onPressed: () {
          setState(() {
            _draft = PbbFilterSpec(
              tahunPajak: _draft.tahunPajak,
              searchQuery: _draft.searchQuery,
            );
          });
        },
        child: const Text('Reset'),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: widget.rtOptions.contains(_draft.rt) ? _draft.rt : '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'RT'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Semua RT')),
                    ...widget.rtOptions.map(
                      (rt) => DropdownMenuItem(value: rt, child: Text('RT $rt')),
                    ),
                  ],
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(rt: v ?? ''),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: widget.rwOptions.contains(_draft.rw) ? _draft.rw : '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'RW'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('Semua RW')),
                    ...widget.rwOptions.map(
                      (rw) => DropdownMenuItem(value: rw, child: Text('RW $rw')),
                    ),
                  ],
                  onChanged: (v) => setState(
                    () => _draft = _draft.copyWith(rw: v ?? ''),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: NopFormatter.jenisTanahOptions.contains(_draft.jenisTanah)
                ? _draft.jenisTanah
                : '',
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Jenis Tanah / Lahan'),
            items: [
              const DropdownMenuItem(value: '', child: Text('Semua Jenis')),
              ...NopFormatter.jenisTanahOptions.map(
                (j) => DropdownMenuItem(value: j, child: Text(j)),
              ),
            ],
            onChanged: (v) => setState(
              () => _draft = _draft.copyWith(jenisTanah: v ?? ''),
            ),
          ),
          const SizedBox(height: 10),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Tampilkan Arsip NOP Dipecah / Nonaktif',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              'Termasuk bidang lama hasil Split NOP untuk penelusuran riwayat',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            value: _draft.includeArsipObjek,
            onChanged: (v) => setState(
              () => _draft = _draft.copyWith(includeArsipObjek: v),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () {
              ref.read(pbbFilterSpecProvider.notifier).applySpec(_draft);
              Navigator.of(context).pop();
            },
            child: const Text('Terapkan Filter'),
          ),
        ],
      ),
    );
  }
}

/// Bottom Sheet "Buka Tahun Pajak Baru" (menyalin semua objek aktif ke tahun target).
Future<int?> showBukaTahunPajakSheet({
  required BuildContext context,
  required WidgetRef ref,
  required int suggestedYear,
}) {
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _BukaTahunPajakSheet(suggestedYear: suggestedYear),
  );
}

class _BukaTahunPajakSheet extends ConsumerStatefulWidget {
  const _BukaTahunPajakSheet({required this.suggestedYear});

  final int suggestedYear;

  @override
  ConsumerState<_BukaTahunPajakSheet> createState() =>
      _BukaTahunPajakSheetState();
}

class _BukaTahunPajakSheetState extends ConsumerState<_BukaTahunPajakSheet> {
  late final TextEditingController _yearCtrl;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _yearCtrl = TextEditingController(text: '${widget.suggestedYear}');
  }

  @override
  void dispose() {
    _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final year = int.tryParse(_yearCtrl.text.trim());
    if (year == null || year < 2000 || year > 2100) {
      setState(() => _error = 'Masukkan tahun pajak 4 digit yang valid.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final created = await ref.read(pbbDaoProvider).bukaTahunPajakBaru(year);
      await ref.read(pbbActiveYearProvider.notifier).setYear(year);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              created > 0
                  ? 'Tahun pajak $year dibuka: $created SPPT aktif siap dibagikan.'
                  : 'Tahun pajak $year sudah tersedia (0 SPPT tambahan).',
            ),
          ),
        );
        Navigator.of(context).pop(year);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal membuka tahun pajak: $e';
          _busy = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return CozySheetBody(
      title: 'Buka Tahun Pajak Baru',
      subtitle:
          'Menyalin seluruh NOP berstatus Aktif dengan status awal Belum — riwayat tahun lama tetap aman.',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _yearCtrl,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            decoration: const InputDecoration(
              labelText: 'Tahun Pajak Target',
              hintText: 'Contoh: 2027',
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(
              _error!,
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: c.danger, fontWeight: FontWeight.w600),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy ? null : _submit,
            icon: const Icon(Icons.event_available_rounded, size: 18),
            label: Text(_busy ? 'Menyiapkan...' : 'Buka Tahun Pajak'),
          ),
        ],
      ),
    );
  }
}

/// Utilitas menyusun tautan WhatsApp pengingat SPPT yang sopan & siap kirim.
Uri? buildPbbWhatsappUri({
  required String rawPhone,
  required String namaPenerima,
  required int tahunPajak,
  required List<SpptDetailItem> items,
  required String namaWilayah,
}) {
  final waDigits = DataNormalizer.normalizeWhatsAppNumber(rawPhone);
  if (waDigits == null || waDigits.isEmpty) return null;
  final pending = items.where((e) => !e.statusDistribusi.isSelesai).toList();
  final listToShow = pending.isNotEmpty ? pending : items;
  final nopLines = listToShow
      .take(6)
      .map((e) => '- ${NopFormatter.format(e.nop)} (${e.namaPemilikEfektif.isEmpty ? "SPPT" : e.namaPemilikEfektif})')
      .join('\n');
  final more = listToShow.length > 6 ? '\n...dan ${listToShow.length - 6} lembar lainnya.' : '';
  final message =
      'Assalamualaikum / Selamat pagi Bapak/Ibu $namaPenerima,\n'
      'Menginformasikan bahwa SPPT PBB Tahun $tahunPajak ($namaWilayah) sebanyak ${listToShow.length} lembar sudah tersedia:\n'
      '$nopLines$more\n\n'
      'Mohon konfirmasi waktu pengambilan atau pengantaran. Terima kasih.';

  return Uri.parse(
    'https://wa.me/$waDigits?text=${Uri.encodeComponent(message)}',
  );
}
