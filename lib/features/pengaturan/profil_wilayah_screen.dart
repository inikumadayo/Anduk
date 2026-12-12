import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/app_providers.dart';
import '../../core/services/preferences_service.dart';
import '../../core/utils/data_normalizer.dart';
import '../../shared/widgets/cozy_grouped_card.dart';

/// Halaman pengaturan Profil Wilayah & Default Alamat KK.
class ProfilWilayahScreen extends ConsumerStatefulWidget {
  const ProfilWilayahScreen({super.key});

  @override
  ConsumerState<ProfilWilayahScreen> createState() =>
      _ProfilWilayahScreenState();
}

class _ProfilWilayahScreenState extends ConsumerState<ProfilWilayahScreen> {
  late final TextEditingController _namaCtrl;
  late final TextEditingController _rtCtrl;
  late final TextEditingController _rwCtrl;
  late final TextEditingController _kelCtrl;
  late final TextEditingController _kecCtrl;
  late final TextEditingController _kabCtrl;
  late final TextEditingController _provCtrl;
  late final TextEditingController _formatSuratCtrl;

  @override
  void initState() {
    super.initState();
    final p = ref.read(profilWilayahProvider);
    _namaCtrl = TextEditingController(text: p.namaWilayah);
    _rtCtrl = TextEditingController(text: p.defaultRt);
    _rwCtrl = TextEditingController(text: p.defaultRw);
    _kelCtrl = TextEditingController(text: p.defaultKelurahan);
    _kecCtrl = TextEditingController(text: p.defaultKecamatan);
    _kabCtrl = TextEditingController(text: p.defaultKabupaten);
    _provCtrl = TextEditingController(text: p.defaultProvinsi);
    _formatSuratCtrl = TextEditingController(text: p.formatNomorSurat);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _rtCtrl.dispose();
    _rwCtrl.dispose();
    _kelCtrl.dispose();
    _kecCtrl.dispose();
    _kabCtrl.dispose();
    _provCtrl.dispose();
    _formatSuratCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final next = ProfilWilayah(
      namaWilayah: _namaCtrl.text.trim().isEmpty
          ? 'Wilayah RT/RW'
          : _namaCtrl.text.trim(),
      defaultRt: DataNormalizer.normalizeRtRw(_rtCtrl.text),
      defaultRw: DataNormalizer.normalizeRtRw(_rwCtrl.text),
      defaultKelurahan: _kelCtrl.text.trim(),
      defaultKecamatan: _kecCtrl.text.trim(),
      defaultKabupaten: _kabCtrl.text.trim(),
      defaultProvinsi: _provCtrl.text.trim(),
      formatNomorSurat: _formatSuratCtrl.text.trim().isEmpty
          ? '{NO}/RT.{RT}-RW.{RW}/{BULAN_ROMAWI}/{TAHUN}'
          : _formatSuratCtrl.text.trim(),
    );

    await ref.read(profilWilayahProvider.notifier).updateProfil(next);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil wilayah disimpan.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Wilayah'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Simpan'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          const CozySectionHeader(title: 'IDENTITAS WILAYAH'),
          CozyGroupedCard(
            padding: const EdgeInsets.all(18),
            showDividers: false,
            children: [
              TextField(
                controller: _namaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Wilayah (Header Beranda)',
                  hintText: 'Contoh: RT 002 / RW 005 Sukamaju',
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _rtCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Default RT',
                        hintText: '002',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _rwCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Default RW',
                        hintText: '005',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _kelCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Kelurahan / Desa',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _kecCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Kecamatan',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _kabCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Kabupaten / Kota',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _provCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Provinsi',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const CozySectionHeader(title: 'FORMAT PENOMORAN SURAT'),
          CozyGroupedCard(
            padding: const EdgeInsets.all(18),
            showDividers: false,
            children: [
              TextField(
                controller: _formatSuratCtrl,
                decoration: const InputDecoration(
                  labelText: 'Pola Nomor Surat',
                  helperText:
                      'Placeholder: {NO}, {RT}, {RW}, {BULAN_ROMAWI}, {TAHUN}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          FilledButton(
            onPressed: _save,
            child: const Text('Simpan Profil Wilayah'),
          ),
        ],
      ),
    );
  }
}
