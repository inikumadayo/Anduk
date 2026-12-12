# Anduk — Administrasi Kependudukan Offline-First

Aplikasi mobile **Flutter** modern dan *offline-first* untuk pengelolaan administrasi kependudukan tingkat RT/RW/Desa dengan desain **Palette C — Sand & Warm Ink** (*Spacious Cozy Editorial*).

## Fitur Utama

- **Database Terenkripsi SQLCipher (AES-256)** dengan kunci acak 256-bit di Android Keystore / iOS Keychain serta pencarian instan **FTS5** (`< 5 ms`).
- **Matriks Domisili 2D & Buku Mutasi Event-Driven**: Memisahkan `Status KTP` (*Setempat / Luar*), `Status Domisili` (*Domisili / Non-Domisili*), `Jenis Hunian` (*Tetap / Kontrak / Kos / Menumpang*), serta mendukung anak kos tanpa KK, **Pecah KK**, **Pindah 1 KK**, **Undo Mutasi** (`snapshot_sebelum`), dan **Suksesi Kepala Keluarga** otomatis.
- **Mesin Filter SQL Multi-Kriteria & Preset Pintar**: *Draft Filter Bottom Sheet* dengan tombol hitung *live* `Tampilkan (N Warga)`, *Saved Presets*, operator Tag `ATAU`/`DAN`, dan *Active Filter Chips*.
- **Statistik Demografi 7 Dimensi + 1-Tap Drill-Down**: Scope Switcher `Domisili | KTP`, Usia × Gender, Wilayah RT/RW, Hunian, Pendidikan, Pekerjaan, Perkawinan, Agama, Gol. Darah, Tag, serta Tren Mutasi 12 Bulan dengan paritas 100% terhadap daftar warga.
- **Pusat Cetak PDF Vektor (A4 & F4/Folio) & Export/Import Excel (`.xlsx`)**: 6 jenis laporan resmi, *Live PDF Preview*, dan toggle **"Samarkan NIK & No. KK"** (`320115******0001`).
- **Multi-Template Word (`.docx`), Auto-Nomor Surat & Register Surat Keluar**.
- **Keamanan & Pembaruan**: App Lock PIN + Biometrik, Backup terenkripsi **`.anduk`** (AES-256-GCM + Auto-Snapshot Safety Net), migrasi satu arah dari backup JSON K-Database lama, serta **GitHub Releases Update Checker** & pipeline CI/CD `.github/workflows/release.yml`.

## Dokumentasi Teknis

- [PRD (Product Requirements Document)](docs/PRD.md)
- [SDD (Software Design Document)](docs/SDD.md)
- [DESIGN System — Sand & Warm Ink](docs/DESIGN.md)

## Menjalankan Proyek

```bash
flutter pub get
dart run build_runner build
flutter analyze
flutter test
flutter run
```

## Rilis Otomatis via GitHub Actions

Tambahkan secrets berikut pada **Settings → Secrets and variables → Actions** di repositori GitHub untuk penandatanganan APK rilis yang konsisten:
- `KEYSTORE_BASE64` (file `upload-keystore.jks` dalam format Base64)
- `KEY_ALIAS`
- `KEY_PASSWORD`
- `STORE_PASSWORD`

Lalu push tag versi baru (mis. `git tag v1.0.0 && git push origin v1.0.0`) untuk otomatis membangun Split-per-ABI APK (`arm64-v8a`, `armeabi-v7a`, `universal`) + `SHA256SUMS.txt` dan menerbitkannya ke GitHub Releases.
