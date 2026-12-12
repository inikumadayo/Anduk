import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/dukcapil_constants.dart';
import '../../core/database/app_database.dart';
import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/data_normalizer.dart';
import '../../core/utils/nik_parser.dart';
import '../../shared/widgets/cozy_grouped_card.dart';
import '../../shared/widgets/cozy_segmented_pill.dart';

enum WargaInputMode { reguler, lahir, masuk }

/// Form Tambah / Edit Warga lengkap dengan Smart NIK Autofill,
/// Auto-Link Kartu Keluarga, opsi Tanpa KK (Anak Kos), dan Mutasi Awal.
class WargaFormScreen extends ConsumerStatefulWidget {
  const WargaFormScreen({
    super.key,
    this.wargaId,
    this.initialMode = WargaInputMode.reguler,
    this.preFilledNoKk,
  });

  final int? wargaId;
  final WargaInputMode initialMode;
  final String? preFilledNoKk;

  bool get isEdit => wargaId != null;

  @override
  ConsumerState<WargaFormScreen> createState() => _WargaFormScreenState();
}

class _WargaFormScreenState extends ConsumerState<WargaFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late WargaInputMode _mode;
  bool _loadingExisting = false;
  bool _saving = false;

  // Identitas
  final _nikCtrl = TextEditingController();
  final _noKkCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _tempatLahirCtrl = TextEditingController();
  final _pekerjaanCtrl = TextEditingController();
  final _teleponCtrl = TextEditingController();
  final _ayahCtrl = TextEditingController();
  final _ibuCtrl = TextEditingController();
  final _alamatLuarCtrl = TextEditingController();
  final _penanggungJawabCtrl = TextEditingController();

  // Alamat KK baru (bila No. KK belum ada)
  final _kkAlamatCtrl = TextEditingController();
  final _kkRtCtrl = TextEditingController();
  final _kkRwCtrl = TextEditingController();
  final _kkKelurahanCtrl = TextEditingController();
  final _kkKecamatanCtrl = TextEditingController();
  final _kkKabupatenCtrl = TextEditingController();
  final _kkProvinsiCtrl = TextEditingController();

  // Alamat domisili individu (bila Tanpa KK)
  final _domisiliAlamatCtrl = TextEditingController();
  final _domisiliRtCtrl = TextEditingController();
  final _domisiliRwCtrl = TextEditingController();

  // Mutasi awal
  final _mutasiAsalCtrl = TextEditingController();
  final _mutasiKetCtrl = TextEditingController();

  // Dropdown & state pilihan
  String _jenisKelamin = 'Laki-laki';
  DateTime? _tanggalLahir;
  String _golonganDarah = 'Tidak Tahu';
  String _agama = 'Islam';
  String _statusPerkawinan = 'Belum Kawin';
  String _hubunganKeluarga = 'Kepala Keluarga';
  String _pendidikan = 'SLTA/Sederajat';
  String _kewarganegaraan = 'WNI';

  String _statusKtp = StatusKtp.setempat;
  String _statusDomisili = StatusDomisili.domisili;
  String _jenisHunian = JenisHunian.tetap;
  String _jenisKkBaru = JenisKk.tetap;
  bool _tanpaKk = false;

  DateTime _tanggalMutasiAwal = DateTime.now();

  // Smart detection states
  ParsedNikInfo? _nikSuggestion;
  KartuKeluargaRow? _matchedKk;
  bool _checkingKk = false;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;

    // Pre-fill default wilayah dari Pengaturan
    final profil = ref.read(profilWilayahProvider);
    _kkRtCtrl.text = profil.defaultRt;
    _kkRwCtrl.text = profil.defaultRw;
    _kkKelurahanCtrl.text = profil.defaultKelurahan;
    _kkKecamatanCtrl.text = profil.defaultKecamatan;
    _kkKabupatenCtrl.text = profil.defaultKabupaten;
    _kkProvinsiCtrl.text = profil.defaultProvinsi;
    _domisiliRtCtrl.text = profil.defaultRt;
    _domisiliRwCtrl.text = profil.defaultRw;

    if (!widget.isEdit) {
      _applyModeDefaults(_mode);
      if (widget.preFilledNoKk != null && widget.preFilledNoKk!.length == 16) {
        _noKkCtrl.text = widget.preFilledNoKk!;
        _hubunganKeluarga = 'Anak';
        _lookupKk(widget.preFilledNoKk!);
      }
    } else {
      _loadExistingWarga(widget.wargaId!);
    }
  }

  @override
  void dispose() {
    _nikCtrl.dispose();
    _noKkCtrl.dispose();
    _namaCtrl.dispose();
    _tempatLahirCtrl.dispose();
    _pekerjaanCtrl.dispose();
    _teleponCtrl.dispose();
    _ayahCtrl.dispose();
    _ibuCtrl.dispose();
    _alamatLuarCtrl.dispose();
    _penanggungJawabCtrl.dispose();
    _kkAlamatCtrl.dispose();
    _kkRtCtrl.dispose();
    _kkRwCtrl.dispose();
    _kkKelurahanCtrl.dispose();
    _kkKecamatanCtrl.dispose();
    _kkKabupatenCtrl.dispose();
    _kkProvinsiCtrl.dispose();
    _domisiliAlamatCtrl.dispose();
    _domisiliRtCtrl.dispose();
    _domisiliRwCtrl.dispose();
    _mutasiAsalCtrl.dispose();
    _mutasiKetCtrl.dispose();
    super.dispose();
  }

  void _applyModeDefaults(WargaInputMode mode) {
    switch (mode) {
      case WargaInputMode.reguler:
        _statusKtp = StatusKtp.setempat;
        _statusDomisili = StatusDomisili.domisili;
        _jenisHunian = JenisHunian.tetap;
        _jenisKkBaru = JenisKk.tetap;
        break;
      case WargaInputMode.lahir:
        _statusKtp = StatusKtp.setempat;
        _statusDomisili = StatusDomisili.domisili;
        _jenisHunian = JenisHunian.tetap;
        _hubunganKeluarga = 'Anak';
        _statusPerkawinan = 'Belum Kawin';
        _pendidikan = 'Tidak/Belum Sekolah';
        _pekerjaanCtrl.text = 'Belum/Tidak Bekerja';
        _tanpaKk = false;
        break;
      case WargaInputMode.masuk:
        _statusKtp = StatusKtp.luar;
        _statusDomisili = StatusDomisili.domisili;
        _jenisHunian = JenisHunian.kos;
        _jenisKkBaru = JenisKk.pendatang;
        break;
    }
  }

  Future<void> _loadExistingWarga(int id) async {
    setState(() => _loadingExisting = true);
    final w = await ref.read(wargaDaoProvider).findById(id);
    if (!mounted) return;
    if (w == null) {
      setState(() => _loadingExisting = false);
      return;
    }

    _nikCtrl.text = w.nik;
    _namaCtrl.text = w.nama;
    _jenisKelamin = w.jenisKelamin;
    _tempatLahirCtrl.text = w.tempatLahir;
    _tanggalLahir = DateTime.tryParse(w.tanggalLahir);
    _golonganDarah = DukcapilConstants.golonganDarah.contains(w.golonganDarah)
        ? w.golonganDarah
        : 'Tidak Tahu';
    _agama = DukcapilConstants.agama.contains(w.agama) ? w.agama : 'Islam';
    _statusPerkawinan =
        DukcapilConstants.statusPerkawinan.contains(w.statusPerkawinan)
            ? w.statusPerkawinan
            : 'Belum Kawin';
    _hubunganKeluarga =
        DukcapilConstants.hubunganKeluarga.contains(w.hubunganKeluarga)
            ? w.hubunganKeluarga
            : 'Lainnya';
    _pendidikan = DukcapilConstants.pendidikan.contains(w.pendidikan)
        ? w.pendidikan
        : 'SLTA/Sederajat';
    _pekerjaanCtrl.text = w.pekerjaan;
    _kewarganegaraan =
        DukcapilConstants.kewarganegaraan.contains(w.kewarganegaraan)
            ? w.kewarganegaraan
            : 'WNI';
    _teleponCtrl.text = w.noTelepon;
    _ayahCtrl.text = w.namaAyah;
    _ibuCtrl.text = w.namaIbu;

    _statusKtp = w.statusKtp;
    _statusDomisili = w.statusDomisili;
    _jenisHunian = w.jenisHunian;
    _alamatLuarCtrl.text = w.alamatLuar;
    _penanggungJawabCtrl.text = w.penanggungJawab;

    if (w.noKk == null || w.noKk!.isEmpty) {
      _tanpaKk = true;
      _domisiliAlamatCtrl.text = w.domisiliAlamat;
      _domisiliRtCtrl.text = w.domisiliRt;
      _domisiliRwCtrl.text = w.domisiliRw;
    } else {
      _tanpaKk = false;
      _noKkCtrl.text = w.noKk!;
      await _lookupKk(w.noKk!);
    }

    if (mounted) setState(() => _loadingExisting = false);
  }

  void _onNikChanged(String raw) {
    final cleaned = DataNormalizer.cleanDigits16(raw);
    if (cleaned.length == 16) {
      final parsed = NikParser.tryParse(cleaned);
      setState(() {
        _nikSuggestion = parsed;
        if (parsed != null && !widget.isEdit && _tanggalLahir == null) {
          _tanggalLahir = parsed.birthDate;
          _jenisKelamin = parsed.jenisKelamin;
        }
      });
    } else if (_nikSuggestion != null) {
      setState(() => _nikSuggestion = null);
    }
  }

  Future<void> _lookupKk(String raw) async {
    final cleaned = DataNormalizer.cleanDigits16(raw);
    if (cleaned.length != 16) {
      if (_matchedKk != null) setState(() => _matchedKk = null);
      return;
    }
    setState(() => _checkingKk = true);
    final found = await ref.read(kkDaoProvider).findByNoKk(cleaned);
    if (!mounted) return;
    setState(() {
      _matchedKk = found;
      _checkingKk = false;
    });
  }

  Future<void> _pickDate({
    required DateTime? initial,
    required DateTime firstDate,
    required DateTime lastDate,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime(1995, 1, 1),
      firstDate: firstDate,
      lastDate: lastDate,
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_tanggalLahir == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal lahir wajib diisi.')),
      );
      return;
    }

    final nik = DataNormalizer.cleanDigits16(_nikCtrl.text);
    final noKk = _tanpaKk ? null : DataNormalizer.cleanDigits16(_noKkCtrl.text);

    // Validasi NIK unik
    final existingNik = await ref.read(wargaDaoProvider).findByNik(nik);
    if (existingNik != null && existingNik.id != widget.wargaId) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'NIK sudah terdaftar atas nama ${existingNik.nama}.',
          ),
        ),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      KartuKeluargaTableCompanion? newKkCompanion;
      if (!_tanpaKk && noKk != null && noKk.length == 16 && _matchedKk == null) {
        newKkCompanion = KartuKeluargaTableCompanion.insert(
          noKk: noKk,
          jenisKk: Value(_jenisKkBaru),
          alamat: Value(_kkAlamatCtrl.text.trim()),
          rt: Value(DataNormalizer.normalizeRtRw(_kkRtCtrl.text)),
          rw: Value(DataNormalizer.normalizeRtRw(_kkRwCtrl.text)),
          kelurahan: Value(_kkKelurahanCtrl.text.trim()),
          kecamatan: Value(_kkKecamatanCtrl.text.trim()),
          kabupaten: Value(_kkKabupatenCtrl.text.trim()),
          provinsi: Value(_kkProvinsiCtrl.text.trim()),
        );
      }

      final tglLahirIso = DataNormalizer.toIsoDate(_tanggalLahir!);
      final namaClean = DataNormalizer.toTitleCase(_namaCtrl.text);
      final tempatLahirClean = DataNormalizer.toTitleCase(_tempatLahirCtrl.text);

      if (widget.isEdit) {
        await ref.read(wargaDaoProvider).updateWargaTransactional(
              wargaId: widget.wargaId!,
              kartuKeluarga: newKkCompanion,
              warga: WargaTableCompanion(
                nik: Value(nik),
                noKk: Value(noKk),
                nama: Value(namaClean),
                jenisKelamin: Value(_jenisKelamin),
                tempatLahir: Value(tempatLahirClean),
                tanggalLahir: Value(tglLahirIso),
                golonganDarah: Value(_golonganDarah),
                agama: Value(_agama),
                statusPerkawinan: Value(_statusPerkawinan),
                hubunganKeluarga: Value(_hubunganKeluarga),
                pendidikan: Value(_pendidikan),
                pekerjaan: Value(_pekerjaanCtrl.text.trim()),
                kewarganegaraan: Value(_kewarganegaraan),
                noTelepon: Value(_teleponCtrl.text.trim()),
                namaAyah: Value(DataNormalizer.toTitleCase(_ayahCtrl.text)),
                namaIbu: Value(DataNormalizer.toTitleCase(_ibuCtrl.text)),
                statusKtp: Value(_statusKtp),
                statusDomisili: Value(_statusDomisili),
                jenisHunian: Value(_jenisHunian),
                domisiliAlamat: Value(
                  _tanpaKk ? _domisiliAlamatCtrl.text.trim() : '',
                ),
                domisiliRt: Value(
                  _tanpaKk
                      ? DataNormalizer.normalizeRtRw(_domisiliRtCtrl.text)
                      : '',
                ),
                domisiliRw: Value(
                  _tanpaKk
                      ? DataNormalizer.normalizeRtRw(_domisiliRwCtrl.text)
                      : '',
                ),
                alamatLuar: Value(_alamatLuarCtrl.text.trim()),
                penanggungJawab: Value(_penanggungJawabCtrl.text.trim()),
              ),
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Perubahan data warga disimpan.')),
          );
          context.pop(true);
        }
      } else {
        final initialMutasi = switch (_mode) {
          WargaInputMode.lahir => JenisMutasi.lahir,
          WargaInputMode.masuk => JenisMutasi.masuk,
          WargaInputMode.reguler => null,
        };

        final newId = await ref.read(wargaDaoProvider).insertWargaTransactional(
              kartuKeluarga: newKkCompanion,
              warga: WargaTableCompanion.insert(
                nik: nik,
                noKk: Value(noKk),
                nama: namaClean,
                jenisKelamin: _jenisKelamin,
                tempatLahir: Value(tempatLahirClean),
                tanggalLahir: tglLahirIso,
                golonganDarah: Value(_golonganDarah),
                agama: Value(_agama),
                statusPerkawinan: Value(_statusPerkawinan),
                hubunganKeluarga: Value(_hubunganKeluarga),
                pendidikan: Value(_pendidikan),
                pekerjaan: Value(_pekerjaanCtrl.text.trim()),
                kewarganegaraan: Value(_kewarganegaraan),
                noTelepon: Value(_teleponCtrl.text.trim()),
                namaAyah: Value(DataNormalizer.toTitleCase(_ayahCtrl.text)),
                namaIbu: Value(DataNormalizer.toTitleCase(_ibuCtrl.text)),
                statusKtp: Value(_statusKtp),
                statusDomisili: Value(_statusDomisili),
                jenisHunian: Value(_jenisHunian),
                domisiliAlamat: Value(
                  _tanpaKk ? _domisiliAlamatCtrl.text.trim() : '',
                ),
                domisiliRt: Value(
                  _tanpaKk
                      ? DataNormalizer.normalizeRtRw(_domisiliRtCtrl.text)
                      : '',
                ),
                domisiliRw: Value(
                  _tanpaKk
                      ? DataNormalizer.normalizeRtRw(_domisiliRwCtrl.text)
                      : '',
                ),
                alamatLuar: Value(
                  _alamatLuarCtrl.text.trim().isNotEmpty
                      ? _alamatLuarCtrl.text.trim()
                      : _mutasiAsalCtrl.text.trim(),
                ),
                penanggungJawab: Value(_penanggungJawabCtrl.text.trim()),
              ),
              initialMutasiJenis: initialMutasi,
              initialMutasiTanggal: initialMutasi != null
                  ? DataNormalizer.toIsoDate(
                      _mode == WargaInputMode.lahir
                          ? _tanggalLahir!
                          : _tanggalMutasiAwal,
                    )
                  : null,
              initialMutasiAlamatTerkait: _mutasiAsalCtrl.text.trim(),
              initialMutasiKeterangan: _mutasiKetCtrl.text.trim(),
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$namaClean berhasil ditambahkan.')),
          );
          context.pop(newId);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyimpan data: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final title = widget.isEdit ? 'Edit Data Warga' : 'Tambah Warga';

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          TextButton(
            onPressed: _saving ? null : _submit,
            child: Text(_saving ? 'Menyimpan...' : 'Simpan'),
          ),
        ],
      ),
      body: _loadingExisting
          ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
                children: [
                  if (!widget.isEdit) ...[
                    CozySegmentedPill<WargaInputMode>(
                      expand: true,
                      selected: _mode,
                      onChanged: (next) {
                        setState(() {
                          _mode = next;
                          _applyModeDefaults(next);
                        });
                      },
                      items: const [
                        CozySegmentItem(
                          value: WargaInputMode.reguler,
                          label: 'Reguler',
                        ),
                        CozySegmentItem(
                          value: WargaInputMode.lahir,
                          label: 'Kelahiran',
                        ),
                        CozySegmentItem(
                          value: WargaInputMode.masuk,
                          label: 'Pendatang',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],

                  // 1. IDENTITAS UTAMA & SMART NIK
                  const CozySectionHeader(title: 'IDENTITAS UTAMA'),
                  CozyGroupedCard(
                    padding: const EdgeInsets.all(18),
                    showDividers: false,
                    children: [
                      TextFormField(
                        controller: _nikCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                        ],
                        style: AppTheme.monoStyle(
                          context,
                          color: c.textPrimary,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'NIK (16 digit) *',
                          hintText: 'Contoh: 3201151708950001',
                        ),
                        onChanged: _onNikChanged,
                        validator: (v) {
                          final digits = DataNormalizer.cleanDigits16(v ?? '');
                          if (digits.length != 16) {
                            return 'NIK harus tepat 16 digit angka';
                          }
                          return null;
                        },
                      ),
                      if (_nikSuggestion != null) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: c.accentSoft,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.auto_awesome_rounded,
                                size: 16,
                                color: c.accent,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'NIK valid: ${_nikSuggestion!.jenisKelamin} · ${DataNormalizer.formatDateId(DataNormalizer.toIsoDate(_nikSuggestion!.birthDate))}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: c.accent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _tanggalLahir = _nikSuggestion!.birthDate;
                                    _jenisKelamin =
                                        _nikSuggestion!.jenisKelamin;
                                  });
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: c.accent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('Terapkan'),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _namaCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Nama Lengkap *',
                          hintText: 'Sesuai KTP / Akta Lahir',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Nama lengkap wajib diisi'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _jenisKelamin,
                              decoration: const InputDecoration(
                                labelText: 'Jenis Kelamin *',
                              ),
                              items: DukcapilConstants.jenisKelamin
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _jenisKelamin = v);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: InkWell(
                              onTap: () => _pickDate(
                                initial: _tanggalLahir,
                                firstDate: DateTime(1900),
                                lastDate: DateTime.now(),
                                onPicked: (d) =>
                                    setState(() => _tanggalLahir = d),
                              ),
                              borderRadius: BorderRadius.circular(14),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Tanggal Lahir *',
                                  suffixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                  ),
                                ),
                                child: Text(
                                  _tanggalLahir == null
                                      ? 'Pilih tanggal'
                                      : DataNormalizer.formatDateId(
                                          DataNormalizer.toIsoDate(
                                            _tanggalLahir!,
                                          ),
                                        ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: _tanggalLahir == null
                                        ? c.textTertiary
                                        : c.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _tempatLahirCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Tempat Lahir',
                          hintText: 'Contoh: Bandung',
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 2. KARTU KELUARGA & ALAMAT DOMISILI
                  const CozySectionHeader(title: 'KARTU KELUARGA & ALAMAT'),
                  CozyGroupedCard(
                    padding: const EdgeInsets.all(18),
                    showDividers: false,
                    children: [
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                          'Individu tanpa Kartu Keluarga',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Cocok untuk anak kos / pekerja lajang sementara',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        value: _tanpaKk,
                        onChanged: (v) => setState(() => _tanpaKk = v),
                      ),
                      const SizedBox(height: 10),
                      if (!_tanpaKk) ...[
                        TextFormField(
                          controller: _noKkCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(16),
                          ],
                          style: AppTheme.monoStyle(
                            context,
                            color: c.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            labelText: 'No. Kartu Keluarga (16 digit) *',
                            hintText: 'Masukkan 16 digit No. KK',
                            suffixIcon: _checkingKk
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          onChanged: _lookupKk,
                          validator: (v) {
                            if (_tanpaKk) return null;
                            final digits =
                                DataNormalizer.cleanDigits16(v ?? '');
                            if (digits.length != 16) {
                              return 'No. KK harus 16 digit atau aktifkan Tanpa KK';
                            }
                            return null;
                          },
                        ),
                        if (_matchedKk != null) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: c.successSoft,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: c.success,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Terhubung ke KK yang sudah terdaftar',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: c.success,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${_matchedKk!.alamat.isEmpty ? "Alamat belum diisi" : _matchedKk!.alamat} · RT ${_matchedKk!.rt}/${_matchedKk!.rw}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: _jenisKkBaru,
                            decoration: const InputDecoration(
                              labelText: 'Jenis Kartu Keluarga Baru',
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: JenisKk.tetap,
                                child: Text('KK Tetap (Warga Setempat)'),
                              ),
                              DropdownMenuItem(
                                value: JenisKk.pendatang,
                                child: Text('KK Pendatang / Kontrak'),
                              ),
                            ],
                            onChanged: (v) {
                              if (v != null) setState(() => _jenisKkBaru = v);
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _kkAlamatCtrl,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Alamat Rumah / Gang',
                              hintText: 'Contoh: Jl. Melati No. 12',
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: _kkRtCtrl,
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
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _kkRwCtrl,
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
                                  controller: _kkKelurahanCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Kelurahan / Desa',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  controller: _kkKecamatanCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Kecamatan',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ] else ...[
                        TextFormField(
                          controller: _domisiliAlamatCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Alamat Domisili / Nama Kos',
                            hintText: 'Contoh: Kos Melati Kamar 4',
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _domisiliRtCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(3),
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'RT Domisili',
                                  hintText: '001',
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextFormField(
                                controller: _domisiliRwCtrl,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(3),
                                ],
                                decoration: const InputDecoration(
                                  labelText: 'RW Domisili',
                                  hintText: '005',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _penanggungJawabCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Penanggung Jawab / Pemilik Kos',
                            hintText: 'Opsional',
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 3. MATRIKS STATUS KTP x DOMISILI x HUNIAN
                  const CozySectionHeader(title: 'STATUS DOMISILI & HUNIAN'),
                  CozyGroupedCard(
                    padding: const EdgeInsets.all(18),
                    showDividers: false,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _statusKtp,
                              decoration: const InputDecoration(
                                labelText: 'Status KTP',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: StatusKtp.setempat,
                                  child: Text('KTP Setempat'),
                                ),
                                DropdownMenuItem(
                                  value: StatusKtp.luar,
                                  child: Text('KTP Luar'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _statusKtp = v);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _statusDomisili,
                              decoration: const InputDecoration(
                                labelText: 'Domisili Fisik',
                              ),
                              items: const [
                                DropdownMenuItem(
                                  value: StatusDomisili.domisili,
                                  child: Text('Tinggal di Sini'),
                                ),
                                DropdownMenuItem(
                                  value: StatusDomisili.nonDomisili,
                                  child: Text('Merantau'),
                                ),
                              ],
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _statusDomisili = v);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _jenisHunian,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Hunian',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: JenisHunian.tetap,
                            child: Text('Rumah Tetap / Milik Sendiri'),
                          ),
                          DropdownMenuItem(
                            value: JenisHunian.kontrak,
                            child: Text('Kontrak / Sewa'),
                          ),
                          DropdownMenuItem(
                            value: JenisHunian.kos,
                            child: Text('Indekos / Kos'),
                          ),
                          DropdownMenuItem(
                            value: JenisHunian.menumpang,
                            child: Text('Menumpang Keluarga'),
                          ),
                        ],
                        onChanged: (v) {
                          if (v != null) setState(() => _jenisHunian = v);
                        },
                      ),
                      if (_statusKtp == StatusKtp.luar ||
                          _statusDomisili == StatusDomisili.nonDomisili) ...[
                        const SizedBox(height: 12),
                        TextFormField(
                          controller: _alamatLuarCtrl,
                          decoration: InputDecoration(
                            labelText: _statusKtp == StatusKtp.luar
                                ? 'Alamat KTP Asal'
                                : 'Alamat Rantau Sekarang',
                            hintText: 'Kota / Kabupaten / Alamat luar',
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 24),

                  // 4. DATA KEPENDUDUKAN (DUKCAPIL)
                  const CozySectionHeader(title: 'DATA KEPENDUDUKAN'),
                  CozyGroupedCard(
                    padding: const EdgeInsets.all(18),
                    showDividers: false,
                    children: [
                      DropdownButtonFormField<String>(
                        initialValue: _hubunganKeluarga,
                        decoration: const InputDecoration(
                          labelText: 'Hubungan dalam Keluarga',
                        ),
                        items: DukcapilConstants.hubunganKeluarga
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _hubunganKeluarga = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _statusPerkawinan,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Status Kawin',
                              ),
                              items: DukcapilConstants.statusPerkawinan
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(
                                        e,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _statusPerkawinan = v);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _agama,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                labelText: 'Agama',
                              ),
                              items: DukcapilConstants.agama
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(
                                        e,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) setState(() => _agama = v);
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _golonganDarah,
                              decoration: const InputDecoration(
                                labelText: 'Gol. Darah',
                              ),
                              items: DukcapilConstants.golonganDarah
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _golonganDarah = v);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              initialValue: _kewarganegaraan,
                              decoration: const InputDecoration(
                                labelText: 'Kewarganegaraan',
                              ),
                              items: DukcapilConstants.kewarganegaraan
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(e),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _kewarganegaraan = v);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _pendidikan,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Pendidikan Terakhir',
                        ),
                        items: DukcapilConstants.pendidikan
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(e, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _pendidikan = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _pekerjaanCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Pekerjaan',
                          hintText: 'Contoh: Karyawan Swasta, Pelajar',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _teleponCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'No. Telepon / WhatsApp',
                          hintText: 'Contoh: 08123456789',
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _ayahCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Nama Ayah',
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _ibuCtrl,
                              textCapitalization: TextCapitalization.words,
                              decoration: const InputDecoration(
                                labelText: 'Nama Ibu',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // 5. CATATAN MUTASI AWAL (Kelahiran / Pendatang)
                  if (!widget.isEdit && _mode != WargaInputMode.reguler) ...[
                    const SizedBox(height: 24),
                    CozySectionHeader(
                      title: _mode == WargaInputMode.lahir
                          ? 'CATATAN MUTASI KELAHIRAN'
                          : 'CATATAN MUTASI PENDATANG MASUK',
                    ),
                    CozyGroupedCard(
                      padding: const EdgeInsets.all(18),
                      showDividers: false,
                      children: [
                        if (_mode == WargaInputMode.masuk) ...[
                          InkWell(
                            onTap: () => _pickDate(
                              initial: _tanggalMutasiAwal,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now().add(
                                const Duration(days: 30),
                              ),
                              onPicked: (d) =>
                                  setState(() => _tanggalMutasiAwal = d),
                            ),
                            borderRadius: BorderRadius.circular(14),
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Tanggal Datang / Masuk',
                                suffixIcon: Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18,
                                ),
                              ),
                              child: Text(
                                DataNormalizer.formatDateId(
                                  DataNormalizer.toIsoDate(_tanggalMutasiAwal),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _mutasiAsalCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Daerah Asal Kedatangan',
                              hintText: 'Contoh: Kab. Garut',
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        TextFormField(
                          controller: _mutasiKetCtrl,
                          decoration: InputDecoration(
                            labelText: 'Keterangan Mutasi',
                            hintText: _mode == WargaInputMode.lahir
                                ? 'Contoh: Kelahiran anak kedua'
                                : 'Contoh: Bekerja / kuliah di sekitar sini',
                          ),
                        ),
                      ],
                    ),
                  ],

                  const SizedBox(height: 28),
                  FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: Text(
                      _saving
                          ? 'Menyimpan...'
                          : (widget.isEdit
                              ? 'Simpan Perubahan'
                              : 'Simpan Data Warga'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
