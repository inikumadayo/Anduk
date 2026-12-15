import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/pbb_models.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/data_normalizer.dart';
import '../../core/utils/nop_formatter.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/single_line_badge.dart';

/// Layar Form Tambah / Edit Master Objek Pajak PBB dengan Cross-Database Autocomplete.
class PbbFormScreen extends ConsumerStatefulWidget {
  const PbbFormScreen({super.key, this.objekId});

  final int? objekId;

  @override
  ConsumerState<PbbFormScreen> createState() => _PbbFormScreenState();
}

class _PbbFormScreenState extends ConsumerState<PbbFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nopCtrl = TextEditingController();
  final _nibCtrl = TextEditingController();
  final _alamatObjekCtrl = TextEditingController();
  final _rtCtrl = TextEditingController();
  final _rwCtrl = TextEditingController();
  final _luasTanahCtrl = TextEditingController();
  final _luasBangunanCtrl = TextEditingController();

  final _namaPemilikCtrl = TextEditingController();
  final _alamatPemilikCtrl = TextEditingController();
  int? _pemilikWargaId;

  final _namaPenerimaCtrl = TextEditingController();
  final _alamatPenerimaCtrl = TextEditingController();
  final _telpPenerimaCtrl = TextEditingController();
  int? _penerimaWargaId;

  final _catatanCtrl = TextEditingController();

  String _jenisTanah = 'Pekarangan';
  PbbStatusObjek _statusObjek = PbbStatusObjek.aktif;

  List<PbbPersonSuggestion> _pemilikSuggestions = const [];
  List<PbbPersonSuggestion> _penerimaSuggestions = const [];
  Timer? _suggestDebounce;

  bool _loading = false;
  bool _saving = false;

  bool get _isEdit => widget.objekId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _loadExisting();
    } else {
      final profil = ref.read(profilWilayahProvider);
      _rtCtrl.text = profil.defaultRt;
      _rwCtrl.text = profil.defaultRw;
    }
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    final row = await ref.read(pbbDaoProvider).findObjekById(widget.objekId!);
    if (!mounted) return;
    if (row != null) {
      _nopCtrl.text = row.nop;
      _nibCtrl.text = row.nib;
      _alamatObjekCtrl.text = row.alamatObjek;
      _rtCtrl.text = row.rt;
      _rwCtrl.text = row.rw;
      _luasTanahCtrl.text = row.luasTanah > 0 ? row.luasTanah.toString() : '';
      _luasBangunanCtrl.text =
          row.luasBangunan > 0 ? row.luasBangunan.toString() : '';
      _jenisTanah = NopFormatter.jenisTanahOptions.contains(row.jenisTanah)
          ? row.jenisTanah
          : 'Lainnya';
      _statusObjek = PbbStatusObjek.fromDb(row.statusObjek);

      _pemilikWargaId = row.pemilikWargaId;
      _namaPemilikCtrl.text = row.namaPemilik;
      _alamatPemilikCtrl.text = row.alamatPemilik;

      _penerimaWargaId = row.penerimaWargaId;
      _namaPenerimaCtrl.text = row.namaPenerima;
      _alamatPenerimaCtrl.text = row.alamatPenerima;
      _telpPenerimaCtrl.text = row.noTeleponPenerima;

      _catatanCtrl.text = row.catatan;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _suggestDebounce?.cancel();
    _nopCtrl.dispose();
    _nibCtrl.dispose();
    _alamatObjekCtrl.dispose();
    _rtCtrl.dispose();
    _rwCtrl.dispose();
    _luasTanahCtrl.dispose();
    _luasBangunanCtrl.dispose();
    _namaPemilikCtrl.dispose();
    _alamatPemilikCtrl.dispose();
    _namaPenerimaCtrl.dispose();
    _alamatPenerimaCtrl.dispose();
    _telpPenerimaCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  void _querySuggestions(String query, {required bool forPemilik}) {
    _suggestDebounce?.cancel();
    if (query.trim().length < 2) {
      setState(() {
        if (forPemilik) {
          _pemilikSuggestions = const [];
        } else {
          _penerimaSuggestions = const [];
        }
      });
      return;
    }

    _suggestDebounce = Timer(const Duration(milliseconds: 220), () async {
      final list = await ref.read(pbbDaoProvider).suggestOrangPbb(query);
      if (!mounted) return;
      setState(() {
        if (forPemilik) {
          _pemilikSuggestions = list;
        } else {
          _penerimaSuggestions = list;
        }
      });
    });
  }

  void _applySuggestion(PbbPersonSuggestion s, {required bool forPemilik}) {
    setState(() {
      if (forPemilik) {
        _pemilikWargaId = s.wargaId;
        _namaPemilikCtrl.text = s.nama;
        if (s.alamat.isNotEmpty) _alamatPemilikCtrl.text = s.alamat;
        _pemilikSuggestions = const [];
      } else {
        _penerimaWargaId = s.wargaId;
        _namaPenerimaCtrl.text = s.nama;
        if (s.alamat.isNotEmpty) _alamatPenerimaCtrl.text = s.alamat;
        if (s.noTelepon.isNotEmpty) _telpPenerimaCtrl.text = s.noTelepon;
        if (_rtCtrl.text.trim().isEmpty && s.rt.isNotEmpty) _rtCtrl.text = s.rt;
        if (_rwCtrl.text.trim().isEmpty && s.rw.isNotEmpty) _rwCtrl.text = s.rw;
        _penerimaSuggestions = const [];
      }
    });
  }

  void _copyPemilikKePenerima() {
    setState(() {
      _penerimaWargaId = _pemilikWargaId;
      _namaPenerimaCtrl.text = _namaPemilikCtrl.text;
      _alamatPenerimaCtrl.text = _alamatPemilikCtrl.text;
      _penerimaSuggestions = const [];
    });
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      final activeYear = ref.read(pbbActiveYearProvider);
      final cleanNop = NopFormatter.clean(_nopCtrl.text);

      // Cek duplikasi NOP sebelum menyimpan
      final dup = await ref.read(pbbDaoProvider).findObjekByNop(cleanNop);
      if (dup != null && dup.id != widget.objekId) {
        if (mounted) {
          setState(() => _saving = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'NOP ${NopFormatter.format(cleanNop)} sudah terdaftar pada data PBB.',
              ),
            ),
          );
        }
        return;
      }

      await ref.read(pbbDaoProvider).saveObjekWithSppt(
            objekId: widget.objekId,
            rawNop: cleanNop,
            nib: _nibCtrl.text,
            alamatObjek: _alamatObjekCtrl.text,
            rt: DataNormalizer.normalizeRtRw(_rtCtrl.text),
            rw: DataNormalizer.normalizeRtRw(_rwCtrl.text),
            luasTanah:
                double.tryParse(_luasTanahCtrl.text.replaceAll(',', '.')) ?? 0,
            luasBangunan:
                double.tryParse(_luasBangunanCtrl.text.replaceAll(',', '.')) ??
                    0,
            jenisTanah: _jenisTanah,
            pemilikWargaId: _pemilikWargaId,
            namaPemilik: _namaPemilikCtrl.text,
            alamatPemilik: _alamatPemilikCtrl.text,
            penerimaWargaId: _penerimaWargaId,
            namaPenerima: _namaPenerimaCtrl.text.trim().isNotEmpty
                ? _namaPenerimaCtrl.text
                : _namaPemilikCtrl.text,
            alamatPenerima: _alamatPenerimaCtrl.text,
            noTeleponPenerima: _telpPenerimaCtrl.text,
            statusObjek: _statusObjek,
            catatan: _catatanCtrl.text,
            tahunPajak: activeYear,
          );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit
                  ? 'Data objek PBB berhasil diperbarui.'
                  : 'Objek PBB & SPPT $activeYear berhasil ditambahkan.',
            ),
          ),
        );
        context.pop(true);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan objek PBB: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final cleanNop = NopFormatter.clean(_nopCtrl.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Objek PBB' : 'Tambah SPPT PBB'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                children: [
                  const CozySectionHeader(title: 'IDENTITAS OBJEK PAJAK (NOP)'),
                  CozyGroupedCard(
                    padding: const EdgeInsets.all(16),
                    showDividers: false,
                    children: [
                      TextFormField(
                        controller: _nopCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(18),
                        ],
                        style: AppTheme.monoStyle(
                          context,
                          fontSize: 14,
                          color: c.textPrimary,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: 'NOP (18 Digit Angka) *',
                          hintText: 'Contoh: 340201000100100010',
                          helperText: cleanNop.length == 18
                              ? 'Format resmi: ${NopFormatter.format(cleanNop)}'
                              : '${cleanNop.length}/18 digit',
                        ),
                        validator: (v) {
                          if (!NopFormatter.isValid(v ?? '')) {
                            return 'NOP wajib diisi tepat 18 digit angka.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _nibCtrl,
                        decoration: const InputDecoration(
                          labelText: 'NIB (Opsional)',
                          hintText: 'Nomor Identifikasi Bidang',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _alamatObjekCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          labelText: 'Alamat / Lokasi Objek Pajak',
                          hintText: 'Contoh: Blok A / Jl. Melati No. 12',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _rtCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'RT',
                                hintText: '001',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _rwCtrl,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(3),
                              ],
                              decoration: const InputDecoration(
                                labelText: 'RW',
                                hintText: '005',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _luasTanahCtrl,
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
                            child: TextFormField(
                              controller: _luasBangunanCtrl,
                              keyboardType: const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Luas Bangunan (m²)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _jenisTanah,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Tanah / Lahan',
                        ),
                        items: NopFormatter.jenisTanahOptions
                            .map(
                              (j) => DropdownMenuItem(value: j, child: Text(j)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _jenisTanah = v);
                        },
                      ),
                      if (_isEdit) ...[
                        const SizedBox(height: 12),
                        DropdownButtonFormField<PbbStatusObjek>(
                          initialValue: _statusObjek,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Status Bidang Objek',
                          ),
                          items: PbbStatusObjek.values
                              .map(
                                (s) => DropdownMenuItem(
                                  value: s,
                                  child: Text(s.label),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _statusObjek = v);
                          },
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 24),
                  const CozySectionHeader(title: 'PEMILIK TERTERA DI SPPT'),
                  CozyGroupedCard(
                    padding: const EdgeInsets.all(16),
                    showDividers: false,
                    children: [
                      TextFormField(
                        controller: _namaPemilikCtrl,
                        textCapitalization: TextCapitalization.words,
                        onChanged: (v) {
                          if (_pemilikWargaId != null) {
                            setState(() => _pemilikWargaId = null);
                          }
                          _querySuggestions(v, forPemilik: true);
                        },
                        decoration: InputDecoration(
                          labelText: 'Nama Pemilik SPPT *',
                          hintText: 'Ketik untuk saran dari data Warga / PBB',
                          suffixIcon: _pemilikWargaId != null
                              ? IconButton(
                                  icon: Icon(
                                    Icons.link_off_rounded,
                                    size: 18,
                                    color: c.textMuted,
                                  ),
                                  tooltip: 'Lepas tautan warga',
                                  onPressed: () =>
                                      setState(() => _pemilikWargaId = null),
                                )
                              : null,
                        ),
                        validator: (v) {
                          if ((v ?? '').trim().isEmpty) {
                            return 'Nama pemilik SPPT wajib diisi.';
                          }
                          return null;
                        },
                      ),
                      if (_pemilikWargaId != null) ...[
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: SingleLineBadge(
                            label: 'Terhubung ke Data Warga',
                            tone: BadgeTone.success,
                          ),
                        ),
                      ],
                      if (_pemilikSuggestions.isNotEmpty)
                        _SuggestionList(
                          suggestions: _pemilikSuggestions,
                          onSelect: (s) => _applySuggestion(s, forPemilik: true),
                        ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _alamatPemilikCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Alamat Pemilik (Opsional)',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  Row(
                    children: [
                      const Expanded(
                        child: CozySectionHeader(
                          title: 'PENERIMA FISIK SPPT',
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _copyPemilikKePenerima,
                        icon: const Icon(Icons.content_copy_rounded, size: 15),
                        label: const Text('Sama dg Pemilik'),
                      ),
                    ],
                  ),
                  CozyGroupedCard(
                    padding: const EdgeInsets.all(16),
                    showDividers: false,
                    children: [
                      TextFormField(
                        controller: _namaPenerimaCtrl,
                        textCapitalization: TextCapitalization.words,
                        onChanged: (v) {
                          if (_penerimaWargaId != null) {
                            setState(() => _penerimaWargaId = null);
                          }
                          _querySuggestions(v, forPemilik: false);
                        },
                        decoration: InputDecoration(
                          labelText: 'Nama Penerima SPPT',
                          hintText:
                              'Orang yang menerima fisik SPPT (kosong = sama pemilik)',
                          suffixIcon: _penerimaWargaId != null
                              ? IconButton(
                                  icon: Icon(
                                    Icons.link_off_rounded,
                                    size: 18,
                                    color: c.textMuted,
                                  ),
                                  tooltip: 'Lepas tautan warga',
                                  onPressed: () =>
                                      setState(() => _penerimaWargaId = null),
                                )
                              : null,
                        ),
                      ),
                      if (_penerimaWargaId != null) ...[
                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: SingleLineBadge(
                            label: 'Terhubung ke Warga · WA Otomatis Aktif',
                            tone: BadgeTone.success,
                          ),
                        ),
                      ],
                      if (_penerimaSuggestions.isNotEmpty)
                        _SuggestionList(
                          suggestions: _penerimaSuggestions,
                          onSelect: (s) =>
                              _applySuggestion(s, forPemilik: false),
                        ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _alamatPenerimaCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Alamat Penerima (Opsional)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _telpPenerimaCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'No. HP / WhatsApp Penerima (Opsional)',
                          hintText: 'Contoh: 081234567890',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),
                  const CozySectionHeader(title: 'CATATAN TAMBAHAN'),
                  CozyGroupedCard(
                    padding: const EdgeInsets.all(16),
                    showDividers: false,
                    children: [
                      TextFormField(
                        controller: _catatanCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Catatan Objek / Penjelas (Opsional)',
                          hintText: 'Contoh: Lahan waris, dititipkan ke anak',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),
                  FilledButton.icon(
                    onPressed: _saving ? null : _save,
                    icon: const Icon(Icons.check_rounded),
                    label: Text(
                      _saving
                          ? 'Menyimpan...'
                          : (_isEdit ? 'Simpan Perubahan' : 'Simpan Objek PBB'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _SuggestionList extends StatelessWidget {
  const _SuggestionList({
    required this.suggestions,
    required this.onSelect,
  });

  final List<PbbPersonSuggestion> suggestions;
  final ValueChanged<PbbPersonSuggestion> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: c.subtle,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < suggestions.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: c.border),
            InkWell(
              onTap: () => onSelect(suggestions[i]),
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            suggestions[i].nama,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          if (suggestions[i].alamat.isNotEmpty)
                            Text(
                              suggestions[i].alamat,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SingleLineBadge(
                      label: suggestions[i].isFromWarga ? 'Warga' : 'PBB',
                      tone: suggestions[i].isFromWarga
                          ? BadgeTone.success
                          : BadgeTone.neutral,
                      compact: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
