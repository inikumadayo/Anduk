# Product Requirements Document (PRD)
## Aplikasi Administrasi Kependudukan (**Anduk**) — Flutter Edition

| Atribut | Detail |
| :--- | :--- |
| **Nama Produk** | **Anduk** (Administrasi Kependudukan Lingkungan & Desa) |
| **Fokus Produk** | Buku Induk Warga & KK, Klasifikasi Domisili vs Non-Domisili, Buku Mutasi Masuk/Keluar, Filter Presisi, & Cetak Resmi |
| **Referensi Domain** | Praktik Nyata RT/RW/Dusun & Standar Buku Administrasi Penduduk (Permendagri No. 47 Tahun 2016) |
| **Target Platform** | Android & iOS (100% Offline-First, High-Performance Flutter App) |
| **Versi Dokumen** | 3.2 (Sensor Privasi Cetak, Register Surat Keluar, & CI/CD GitHub Actions) |

---

## 1. Visi Produk & Landasan Riset Domain

### 1.1 Masalah Nyata di Lapangan (RT / RW / Dusun / Desa)
Dalam praktik administrasi kependudukan sehari-hari di Indonesia, pengurus RT/RW dan perangkat desa tidak pernah hanya berurusan dengan satu daftar warga statis. Ada **dua dimensi berbeda** yang selalu ditanyakan di lapangan:
1. **Berdasarkan Legalitas Dokumen (KTP/KK)**: *"Siapa saja warga resmi yang ber-KTP wilayah kita?"* (dibutuhkan untuk DPT Pemilu/Pilkada, pengantar dokumen negara, bansos berbasis KTP, dan Buku Induk Penduduk).
2. **Berdasarkan Keberadaan Fisik (Domisili Nyata)**: *"Siapa saja orang yang benar-benar tinggal dan tidur di lingkungan kita saat ini?"* (dibutuhkan untuk iuran kebersihan/keamanan RT, kerja bakti, keamanan warga kos/kontrak, posyandu balita/lansia, dan sensus penghuni rumah).

Aplikasi sederhana umumnya gagal membedakan warga **KTP setempat yang merantau keluar kota (Non-Domisili)** dengan warga **KTP luar daerah yang mengontrak/kos di lingkungan setempat (Domisili Sementara)**, serta tidak mencatat **riwayat Mutasi Masuk & Keluar** per bulan.

### 1.2 Solusi Struktural di **Anduk v3.0**
1. **Matriks Kependudukan & Domisili 2-Dimensi**: Memisahkan secara tegas *Status KTP (`Setempat` vs `Luar`)* dan *Status Tempat Tinggal Fisik (`Domisili` vs `Non-Domisili / Merantau`)*.
2. **Buku Mutasi Penduduk Otomatis (Event Log)**: Mencatat setiap pergerakan penduduk—baik **Mutasi Masuk** (*Kelahiran*, *Pindah Masuk*, *Pendatang Baru*) maupun **Mutasi Keluar / Perubahan** (*Pergi Merantau*, *Kembali Domisili*, *Pindah Keluar*, *Meninggal Dunia*)—lengkap dengan rekapitulasi bulanan/tahunan.
3. **Relasi Rumah Tangga (`KK`) yang Fleksibel**: Mendukung KK keluarga tetap, KK keluarga pengontrak, maupun pendatang individu (*anak kos*) yang hanya melapor menggunakan KTP tanpa membawa KK.
4. **Mesin Filter SQL & Cetak Dokumen Resmi (A4/F4 + Excel + Multi-Template `.docx`)**: Bebas dari seluruh cacat aplikasi lama, cepat hingga puluhan ribu warga, dan menghasilkan cetakan sekelas dokumen kelurahan/desa.

---

## 2. Model Klasifikasi Warga & Alur Mutasi

### 2.1 Matriks 4 Kategori Warga Aktif + 2 Status Arsip

| Klasifikasi Warga | Status KTP | Status Fisik | Contoh Kasus Nyata di Lapangan | Masuk Hitungan KTP Resmi? | Masuk Hitungan Penghuni Fisik (Domisili)? |
| :--- | :---: | :---: | :--- | :---: | :---: |
| **1. Warga Tetap (Domisili)** | `KTP Setempat` | `Domisili` | Warga asli ber-KTP/KK setempat dan tinggal di rumah tersebut. | **Ya** | **Ya** |
| **2. Warga Merantau (Non-Domisili)** | `KTP Setempat` | `Non-Domisili` | KTP & KK masih di RT ini (belum cabut berkas), tapi fisik kerja/kuliah/merantau di luar kota/luar negeri. | **Ya** | **Tidak** |
| **3. Warga Pendatang / Sementara (Domisili Non-KTP)** | `KTP Luar` | `Domisili` | Pengontrak rumah, anak kos, atau kerabat menumpang yang tinggal fisik di RT ini tetapi KTP-nya masih daerah asal. | **Tidak** *(Masuk Buku Penduduk Sementara)* | **Ya** |
| **4. Arsip: Pindah Keluar** | — | `Keluar` | Warga tetap yang resmi cabut berkas KTP pindah keluar, **atau** warga kos/kontrak yang habis masa tinggalnya & pergi. | Tidak (Arsip Mutasi) | Tidak |
| **5. Arsip: Meninggal Dunia** | — | `Wafat` | Warga yang telah meninggal dunia (tersimpan untuk riwayat & surat kematian). | Tidak (Arsip Mutasi) | Tidak |

### 2.2 Diagram Siklus Hidup & Mutasi Penduduk

```mermaid
stateDiagram-v2
    [*] --> TetapDomisili : Pendataan Awal / Kelahiran / Pindah KTP Masuk
    [*] --> PendatangDomisili : Mutasi Masuk (Kos / Kontrak / Menumpang - KTP Luar)

    TetapDomisili --> TetapNonDomisili : Mutasi Merantau (Pergi Tanpa Cabut KTP)
    TetapNonDomisili --> TetapDomisili : Kembali Menetap di Wilayah

    PendatangDomisili --> TetapDomisili : Alih Status (Urus Pindah KTP/KK Resmi Setempat)

    TetapDomisili --> PindahKeluar : Mutasi Pindah Keluar (Individu / Sekeluarga)
    TetapNonDomisili --> PindahKeluar : Cabut Berkas KTP Pindah Resmi
    PendatangDomisili --> PindahKeluar : Selesai Kos/Kontrak & Keluar Wilayah

    TetapDomisili --> Meninggal : Mutasi Meninggal Dunia
    TetapNonDomisili --> Meninggal : Mutasi Meninggal Dunia
    PendatangDomisili --> Meninggal : Mutasi Meninggal Dunia

    PindahKeluar --> TetapDomisili : Koreksi / Pindah Masuk Kembali
    Meninggal --> TetapDomisili : Koreksi Salah Input (Restore)
```

---

## 3. Arsitektur Navigasi (4 Tab Utama)

```mermaid
flowchart TD
    Lock["🔒 App Lock (PIN / Biometrik - Opsional)"] --> Nav["Bottom Navigation Bar (4 Tab)"]

    Nav --> T1["1. Beranda\n(Statistik, Domisili vs KTP, Usia & Mutasi Bulan Ini)"]
    Nav --> T2["2. Warga\n(Buku Induk & Pendatang, Search, Filter Presisi)"]
    Nav --> T3["3. Keluarga & Mutasi\n(Direktori KK & Buku Riwayat Mutasi)"]
    Nav --> T4["4. Pengaturan\n(Profil Wilayah, Template Surat .docx, Tag, Backup)"]

    T1 -->|"Klik Kartu Statistik / Usia / Anomali Data"| T2
    T1 -->|"Klik Kartu KK / Ringkasan Mutasi"| T3

    T2 --> DetailWarga["Detail Warga\n(Biodata, Status Domisili, Mutasi, Buat Surat .docx, Chat WA, Cetak)"]
    T2 --> FormWarga["Input Warga\n(Pendataan Awal / Kelahiran / Pendatang Masuk / Import Excel)"]
    T2 --> ReportCenter["Pusat Cetak PDF (A4/F4) & Export Excel"]

    T3 --> DetailKK["Detail KK\n(Alamat, Silsilah, +Anggota, Pecah KK, Pindah 1 KK, Cetak KK)"]
    T3 --> BukuMutasi["Buku Mutasi Penduduk\n(Filter Bulan/Tahun: Lahir, Masuk, Keluar, Wafat -> Cetak)"]
    T3 --> ReportCenter
```

---

## 4. Kebutuhan Fungsional Lengkap (Functional Requirements)

### 4.1 Beranda, Statistik Demografi Mendalam & Audit Kesehatan Data
- **FR-01 Filter Cakupan Statistik Dinamis (*Scope Switcher*)**:
  - Di bagian atas statistik terdapat pemilih cakupan cepat: **Wilayah** (`Semua Wilayah`, per `RW`, atau per `RT`) × **Basis Populasi** (`Penghuni Domisili Fisik`, `Warga KTP Setempat`, atau `Semua Warga Aktif`).
  - Mengubah cakupan langsung memperbarui seluruh angka KPI, diagram, dan tabel rekap secara instan.
- **FR-02 Kartu KPI Ringkasan Eksekutif & Mutasi Bulan Ini**:
  - Menampilkan *Total Populasi* (beserta rasio L/P), *Total Kartu Keluarga* (KK Tetap vs Pendatang, rata-rata anggota/KK, Kepala Keluarga L vs P), *Rincian Domisili* (Tetap, Merantau, Kos/Kontrak), indikator **Wajib KTP / Pemilih (≥ 17 Tahun)**, serta pergerakan **Mutasi Bulan Ini** (`+Lahir`, `+Masuk`, `-Pindah`, `-Meninggal`).
- **FR-03 Tujuh Dimensi Statistik & Grafik Interaktif (*1-Tap Drill-Down*)**:
  Disajikan rapi menggunakan kategori tab/kartu terstruktur (tidak menumpuk panjang ke bawah) dengan visualisasi *Horizontal Bar*, *Pie/Donut Chart*, & *Stacked L/P Bar*:
  1. **Kelompok Usia & Rasio L/P**: 7 kategori usia kustom (*Balita s/d Lansia Risti*) beserta rincian Laki-laki vs Perempuan di tiap kategori (100% konsisten dengan rumus Filter Daftar Warga).
  2. **Rekapitulasi per Wilayah (RT / RW)**: Tabel & grafik perbandingan antar-RT (Jumlah KK, Laki-laki, Perempuan, Total, dan Pendatang).
  3. **Pendidikan & Pekerjaan**: Distribusi jenjang pendidikan terakhir dan komposisi pekerjaan warga.
  4. **Status Perkawinan Lengkap**: *Belum Kawin, Kawin, Cerai Tercatat, dan Cerai Mati* (memperbaiki aplikasi lama yang hanya menghitung Belum Kawin & Kawin).
  5. **Agama & Golongan Darah**: Distribusi agama serta rekap golongan darah warga (memudahkan pencarian cepat donor darah darurat).
  6. **Rekap Label / Tag Kustom**: Jumlah Warga dan KK pada setiap Tag buatan pengguna (misal *PKH, BLT, Lansia Tunggal*).
  7. **Tren Mutasi Bulanan / Tahunan**: Grafik perbandingan penambahan (`Lahir + Masuk`) vs pengurangan (`Pindah + Meninggal`) antar-bulan.
  - *Interaksi Drill-Down*: Mengetuk baris atau irisan grafik mana pun langsung membuka tab **Warga** atau **Keluarga** dengan kombinasi filter tersebut otomatis aktif.
- **FR-04 Deteksi Kesehatan Data (*Data Audit Card*)**:
  - Memberi indikator otomatis jika ditemukan data yang perlu dirapikan: *KK tanpa Kepala Keluarga aktif*, *Warga belum lengkap tanggal lahir*, atau *Pendatang Sementara yang melewati batas masa lapor/kontrak*.

### 4.2 Direktori Warga, Klasifikasi Domisili & Input Pintar
- **FR-05 Atribut Lengkap Warga**:
  - *Identitas*: `NIK` (16 digit unik), `No. KK` (16 digit — wajib untuk warga berkeluarga/KTP setempat, **opsional** untuk anak kos/pendatang individu), `Nama Lengkap`, `Jenis Kelamin`, `Tempat & Tanggal Lahir`, `Golongan Darah`, `Agama`, `Status Perkawinan`, `Hubungan dalam Keluarga`, `Pendidikan`, `Pekerjaan`, `Kewarganegaraan`, `Nama Ayah`, `Nama Ibu`, `No. Telepon/WA`.
  - *Klasifikasi Domisili*:
    - `Status KTP`: `KTP Setempat` atau `KTP Luar`.
    - `Status Domisili`: `Domisili (Tinggal di Sini)` atau `Non-Domisili (Tinggal di Luar / Merantau)`.
    - `Jenis Hunian`: `Rumah Tetap`, `Kontrak/Sewa`, `Kos`, atau `Menumpang`.
    - `Alamat Luar`: Menyimpan *Alamat KTP Asal* (bagi pendatang KTP luar) atau *Alamat Rantau Saat Ini* (bagi warga KTP setempat yang non-domisili), ditambah opsional *Nama Pemilik Kos/Kontrakan* dan *Tanggal Batas Lapor/Kontrak*.
- **FR-06 Mode Pendaftaran Warga Baru (Membedakan Data Lama vs Mutasi Masuk)**:
  Saat menambah warga baru, pengguna memilih konteks pencatatan:
  1. **Pendataan Reguler / Data Awal**: Mencatat warga yang memang sudah tinggal sebelumnya (tidak dihitung sebagai mutasi datang baru bulan ini).
  2. **Kelahiran Baru**: Otomatis mencatat kejadian `LAHIR` ke Buku Mutasi dan menautkan ke KK orang tua.
  3. **Mutasi Masuk / Pendatang Baru**: Mencatat *Tanggal Datang*, *Asal Kedatangan*, dan *Tujuan/Status Hunian* (Pindah KTP Tetap vs Kontrak/Kos Sementara) → otomatis tercatat ke Buku Mutasi Masuk.
- **FR-07 Pengisian Cepat & Pintar**:
  - **Smart NIK Parser**: Ekstraksi otomatis *Tanggal Lahir* dan *Jenis Kelamin* saat 16 digit NIK diketik.
  - **Auto-Link KK**: Mengetik No. KK yang sudah ada otomatis menarik seluruh alamat domisili KK tersebut.
  - **Import Excel / CSV Toleran**: Unduh template `.xlsx` + panduan, pemetaan sinonim otomatis (`"L"` → `"Laki-laki"`, `"SMA"` → `"SLTA/Sederajat"`, `RT "1"` → `"001"`), dan preview validasi baris demi baris.
- **FR-08 Kontak Cepat WhatsApp**: Tombol 1-klik di Detail Warga untuk menghubungi nomor telepon warga via WhatsApp/Telepon tanpa perlu menyimpan nomor ke kontak HP.

### 4.3 Manajemen Kartu Keluarga (KK) & Operasi Keluarga
- **FR-09 Alamat Rumah Tangga Terpusat**: Tabel `Kartu Keluarga` menyimpan alamat domisili (`Alamat, RT, RW, Desa/Kelurahan, Kecamatan, Kabupaten, Provinsi`) dan jenis KK (`KK Tetap` vs `KK Kontrak/Pendatang`). Mengubah alamat/RT pada KK otomatis memperbarui seluruh anggota KK.
- **FR-10 Aksi Siklus Keluarga Nyata**:
  - **Tambah Anggota 1-Klik** langsung dari Detail KK.
  - **Pecah KK / Pindah KK Internal**: Memindahkan 1 atau beberapa anggota (misal anak yang baru menikah) ke No. KK baru dalam satu alur mudah tanpa ketik ulang biodata.
  - **Mutasi Pindah 1 Keluarga Sekaligus**: Memindahkan seluruh anggota aktif dalam satu KK ke status *Pindah Keluar* hanya dengan sekali pengisian form tujuan pindah.
  - **Suksesi Kepala Keluarga Otomatis**: Apabila Kepala Keluarga dicatat *Meninggal* atau *Pindah Keluar* sementara masih ada anggota aktif lain di KK tersebut, aplikasi langsung menawarkan dialog memilih Kepala Keluarga pengganti (misal Istri atau Anak tertua).

### 4.4 Buku Mutasi Penduduk (Masuk & Keluar)
- **FR-11 Pencatatan & Riwayat Mutasi Lengkap**:
  - Mencatat kronologi mutasi: `Kelahiran`, `Pindah Masuk / Pendatang`, `Pergi Merantau (Non-Domisili)`, `Kembali Domisili`, `Alih KTP Tetap`, `Pindah Keluar`, dan `Meninggal Dunia` (lengkap dengan jam, tempat wafat, metode, waktu, & tempat pemakaman).
  - Mendukung pembatalan/koreksi mutasi (*Restore*) bila terjadi salah pencatatan.
- **FR-12 Tampilan & Rekap Buku Mutasi per Periode**:
  - Pengguna dapat memfilter Buku Mutasi berdasarkan **Bulan & Tahun** (atau rentang tanggal kustom) serta jenis mutasi, melihat ringkasan angka penambahan vs pengurangan penduduk, dan mencetaknya menjadi PDF/Excel.

### 4.5 Sistem Filtering, Preset Pintar & Sorting (Zero-Bug Design)
- **FR-13 Unified Search + Multi-Filter**:
  - Pencarian instan (*Nama, NIK, No. KK, Alamat Domisili, maupun Alamat Asal/Rantau*) bekerja bersamaan dengan seluruh filter.
- **FR-14 Dimensi Filter Komprehensif**:
  - **Klasifikasi Warga**: *Semua Aktif*, *Domisili Fisik Saja*, *KTP Setempat Saja*, *Khusus Pendatang (Kos/Kontrak)*, *Khusus Warga Merantau (Non-Domisili)*, *Pindah Keluar*, *Meninggal*.
  - **Jenis Hunian**: *Tetap*, *Kontrak*, *Kos*, *Menumpang*.
  - **Wilayah**: *RT* dan *RW* (multi-pilih, ternormalisasi 3 digit `001`).
  - **Usia**: Chip Kategori Usia (*Balita s/d Lansia Risti*), Preset *Wajib KTP (≥ 17 Thn)*, atau Rentang Usia Kustom (Tahun, Bulan, Hari).
  - **Demografi & Sosial**: *Jenis Kelamin*, *Hubungan Keluarga*, *Status Perkawinan*, *Pendidikan*, *Pekerjaan*, *Agama*, *Golongan Darah*, *Kewarganegaraan*.
  - **Label / Tag Kustom**: Multi-pilih Tag berwarna dengan operator **`DAN`** / **`ATAU`**.
- **FR-15 Preset Filter Favorit & Draft UI**:
  - Menyediakan preset 1-klik (*Penghuni Fisik Aktif*, *DPT / Wajib KTP Setempat*, *Balita Posyandu*, *Lansia*, *Warga Kos & Kontrak*, *Kepala Keluarga Perempuan*) serta fitur **Simpan Filter Kustom**.
  - *Bottom Sheet Filter* menggunakan *Draft State* dengan tombol live **`Tampilkan (N Warga)`** dan barisan *Active Filter Chips* yang mudah dihapus satu ketuk.

### 4.6 Pusat Cetak PDF (A4 & F4/Folio), Export Excel & Register Surat `.docx`
- **FR-16 Enam Jenis Laporan Cetak PDF Vektor & Export Excel (`.xlsx`)**:
  1. **Laporan Rekapitulasi Statistik Demografi (*Buku Rekapitulasi Jumlah Penduduk*)**: Mencetak tabel ringkasan angka per RT/RW, kelompok usia L/P, pendidikan, pekerjaan, agama, dan mutasi dalam 1–2 halaman resmi **tanpa mengekspos NIK/nama pribadi warga**.
  2. **Laporan Daftar Warga / Buku Induk / Buku Penduduk Sementara** (sesuai filter aktif).
  3. **Laporan Rekapitulasi Kartu Keluarga** (grup per KK dengan anti-*orphan header*).
  4. **Laporan Buku Mutasi Penduduk Bulanan/Tahunan** (format penambahan & pengurangan penduduk).
  5. **Laporan Buku Register Surat Keluar** (rekap surat pengantar/keterangan yang telah diterbitkan).
  6. **Lembar Biodata Warga / Kartu Keluarga Satuan**.
- **FR-17 Kontrol Tata Letak Cetak & Mode Privasi (Sensor NIK/KK)**:
  - Kertas **A4** & **F4 / Folio**, orientasi Otomatis/Portrait/Landscape, **Preset Kolom Proporsional** + Custom Kolom, Kop Wilayah, sub-judul konteks filter otomatis, nomor halaman `Hal. X dari Y`, blok tanda tangan opsional, dan **Live PDF Preview** asli.
  - **Toggle "Samarkan NIK & No. KK"**: Sakelar 1-klik di layar cetak PDF & export Excel untuk menyensor bagian tengah nomor identitas (`320112******0001`) saat daftar warga akan dibagikan ke grup publik/WhatsApp warga.
- **FR-18 Multi-Template Word (`.docx`), Auto-Nomor Surat & Buku Register Surat Keluar**:
  - Pengguna dapat menyimpan **beberapa template `.docx`** sekaligus (*Surat Pengantar RT/RW*, *Surat Keterangan Domisili*, *SKTM*, *Surat Pemberitahuan Meninggal*).
  - **Auto-Nomor Surat**: Mendukung pola nomor surat otomatis yang dapat diatur di Pengaturan (contoh: `{no_urut}/RT.02-RW.05/{bulan_romawi}/{tahun}` dengan nomor urut yang otomatis bertambah, bisa diedit sebelum cetak, dan opsi reset urutan setiap pergantian tahun).
  - Menyuntikkan placeholder `{nomor_surat}`, biodata, alamat domisili/asal, data kematian/pemakaman, field terhitung (`{umur}`, `{hari_ini}`, `{tgl_hari_ini}`, `{hari_meninggal}`, `{tgl_meninggal}`), perataan `<`/`>`/`<>`, serta input `{custom1..N}`.
  - Setiap surat yang berhasil dibuat otomatis tercatat ke dalam **Buku Register Surat Keluar** (tanggal terbit, nomor surat, jenis surat, nama warga, dan keterangan/keperluan).

### 4.7 Keamanan Enkripsi 2-Lapis, Backup (`.anduk`), Migrasi & Pembaruan GitHub
- **FR-19 App Lock & Proteksi Layar**:
  - Kunci PIN 4–6 digit (hash SHA-256 di Secure Storage) & Biometrik dengan *cooldown* 30 detik.
  - Menyembunyikan tampilan layar aplikasi pada *Recent Apps Switcher* saat App Lock aktif agar NIK warga tidak terintip.
- **FR-20 Enkripsi Data 2-Lapis (Zero-Friction Security)**:
  1. **Enkripsi Database Lokal (*At-Rest*)**: File database SQLite dienkripsi penuh menggunakan **SQLCipher (AES-256)** dengan kunci acak 256-bit yang dikelola otomatis di dalam *Android Keystore / iOS Keychain* serta mematikan auto-backup cloud OS (`android:allowBackup="false"`). Pengguna tidak dibebani ketik password panjang setiap membuka aplikasi, namun file database aman walau disalin paksa dari perangkat.
  2. **Enkripsi File Backup Eksternal (`.anduk`)**: Saat mengekspor file backup `.anduk` (untuk disimpan ke Google Drive atau dikirim lewat WhatsApp), arsip dienkripsi menggunakan **AES-256-GCM berbasis Password Backup** pilihan pengguna sehingga kebal terhadap kebocoran file di luar perangkat.
- **FR-21 Bundel Backup `.anduk` & Auto-Snapshot**:
  - Memuat seluruh database, konfigurasi wilayah/usia, **beserta seluruh file template `.docx`** dan checksum integritas data.
  - Menyimpan *rolling snapshot* lokal terenkripsi tepat sebelum operasi hapus massal atau timpa backup (*Undo Safety Net*).
- **FR-22 Utilitas Tambahan Sementara — Import Backup Aplikasi Lama**:
  - Menu khusus di bagian paling bawah Manajemen Data (*"Migrasi dari K-Database Lama (.json)"*) untuk mengonversi file backup JSON lama satu arah ke struktur baru `Anduk`.
- **FR-23 Cek Pembaruan Aplikasi via GitHub Releases & Rilis Otomatis CI/CD**:
  - Mengecek rilis terbaru dari *GitHub Releases API* repositori resmi baik secara **Manual** (tombol *"Cek Update"* di Pengaturan) maupun **Otomatis Hemat** di latar belakang (maksimal 1× per 24 jam; gagal diam-diam tanpa pesan error bila sedang *offline*).
  - Menampilkan dialog/sheet **Catatan Rilis (*Changelog*)**, versi baru, ukuran file, opsi *"Lewati Versi Ini"*, serta tombol **Unduh Pembaruan (`.apk`)** yang memilih aset APK sesuai arsitektur perangkat (`arm64-v8a` / `armeabi-v7a` / universal) dan membukanya lewat pengunduh resmi sistem tanpa meminta izin berbahaya `REQUEST_INSTALL_PACKAGES`.
  - Didukung pipeline **GitHub Actions CI/CD** yang otomatis menjalankan pengujian, menandatangani APK dengan *Signing Keystore* konsisten (agar instalasi update tidak pernah gagal *signature conflict*), mem-build *Split-per-ABI APK* berukuran ringan, dan menerbitkannya ke GitHub Releases setiap kali tag versi baru di-*push*.

---

## 5. Kebutuhan Non-Fungsional & Standar Performa

1. **Zero UI Jank (60/120 FPS)**: Seluruh query database, kriptografi backup, pembacaan/penulisan Excel, pembangkitan PDF, dan pemrosesan `.docx` wajib berjalan di *Background Isolate* (di luar UI Thread).
2. **Skalabilitas Lokal Tinggi**: Pencarian dan filter multi-kriteria selesai dalam **< 30 ms** hingga skala **20.000+ warga** pada perangkat Android kelas entri (RAM 3–4 GB).
3. **100% Offline-First & Privasi Penuh (Patuh Prinsip UU PDP)**: Seluruh data kependudukan terenkripsi secara lokal; koneksi internet **hanya** digunakan secara pasif untuk mengecek rilis publik di GitHub API (tanpa telemetri, tanpa server perantara, dan tanpa SDK iklan).

---

## 6. Tahapan Implementasi (Roadmap)

1. **Fase 1 — Core Database Terenkripsi (SQLCipher), KK–Warga & Sistem Domisili/Mutasi**: Setup Flutter + Drift SQLCipher Background Isolate, tabel `kartu_keluarga`, `warga` (Matriks KTP × Domisili), `log_mutasi`, `tags`, form pintar (Smart NIK + Auto-Link KK + Pecah/Pindah KK), dan halaman Buku Mutasi.
2. **Fase 2 — Mesin Filter SQL, Preset Pintar & Beranda Analitik**: SQL Filter Engine + Draft Filter Sheet + Saved Presets + Beranda Statistik (Domisili vs KTP, Grafik Usia, Audit Data).
3. **Fase 3 — Mesin Cetak PDF (A4/F4 + Sensor NIK), Excel, Register Surat `.docx`, Keamanan & CI/CD GitHub**: PDF Vector Builder + `PdfPreview`, Export/Import `.xlsx`, Multi-Template `.docx` + Auto-Nomor & Register Surat Keluar, App Lock PIN/Biometrik, Backup `.anduk` Terenkripsi AES-256-GCM, Import JSON lama, GitHub Updater, serta workflow GitHub Actions Release.
