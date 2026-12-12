# Software Design Document (SDD)
## Aplikasi Administrasi Kependudukan (**Anduk**) — Flutter Edition

| Atribut | Detail |
| :--- | :--- |
| **Nama Proyek** | **Anduk** (`y:\FlutterApp\anduk`) |
| **Framework & Bahasa** | Flutter (Material 3) • Dart 3.x |
| **Arsitektur** | Isolate-Backed Reactive Feature-First Architecture (Drift + Riverpod + GoRouter) |
| **Target Performa** | Locked 60/120 FPS • Query Filter < 30 ms pada 20.000+ Warga • Zero UI Thread Blocking |
| **Versi Dokumen** | 3.2 (Sensor NIK/KK, Buku Register Surat Keluar, & CI/CD GitHub Actions) |

---

## 1. Tinjauan Arsitektur & Prinsip Rekayasa

### 1.1 Empat Pilar Arsitektur **Anduk v3.0**
1. **Model Kependudukan Realistis (KTP × Domisili + Rumah Tangga Fleksibel)**:
   - Memodelkan pemisahan nyata antara **Status Dokumen (`KTP Setempat` vs `KTP Luar`)** dan **Status Keberadaan Fisik (`Domisili` vs `Non-Domisili / Merantau`)**.
   - Relasi `kartu_keluarga` bersifat terpusat untuk keluarga, namun `no_kk` pada `warga` dibuat *nullable* dengan *fallback* alamat domisili lokal agar **pendatang individu / anak kos yang hanya menyerahkan KTP tanpa KK tetap dapat didata dengan mulus** tanpa mengacaukan jumlah KK resmi.
2. **Event-Driven Mutation Ledger (`log_mutasi`)**:
   - Setiap peristiwa kependudukan (*Lahir, Masuk/Pendatang, Pergi Merantau, Kembali Domisili, Alih KTP Tetap, Pindah Keluar, Meninggal*) dicatat sebagai *event* bertanggal di `log_mutasi` lengkap dengan `snapshot_sebelum`.
   - Struktur ini otomatis menghasilkan **Buku Mutasi Penduduk Bulanan/Tahunan** sekaligus menjamin fitur **Undo / Restore Mutasi** mengembalikan status asal warga secara 100% presisi.
3. **Zero UI-Thread Work (Multi-Isolate Architecture)**:
   - Database SQLite berjalan di *Background Isolate* tersendiri (`NativeDatabase.createInBackground`).
   - Pemrosesan dokumen berat (Generate PDF ratusan baris, Baca/Tulis Excel `.xlsx`, Manipulasi XML `.docx`, dan Arsip Backup `.anduk`) selalu dieksekusi lewat `Isolate.run()`. UI tidak akan pernah *freeze* atau *stutter*.
4. **Backup Mandiri `.anduk` & Isolasi Kode Migrasi Lama**:
   - Format backup utama menggunakan arsip terkompresi `.anduk` (mencakup DB + pengaturan + file template `.docx` + checksum SHA-256), sedangkan pembaca `.json` dari aplikasi lama (`K-Database`) diisolasi penuh ke satu file `legacy_kdatabase_importer.dart` yang tidak mencemari skema inti.

### 1.2 Diagram Arsitektur Multi-Isolate

```mermaid
flowchart TB
    subgraph MainIsolate["UI Isolate (Main Thread - 60/120 FPS)"]
        Screens["4 Tab Utama: Beranda • Warga • Keluarga & Mutasi • Pengaturan"]
        FilterUI["Draft FilterBottomSheet + Saved Presets + Active Chips"]
        Providers["Riverpod Notifiers & Granular StreamProviders"]
    end

    subgraph DbIsolate["Drift Database Isolate (Background)"]
        SQLite["SQLite Engine (WAL Mode + FTS5 Search + Covering Indexes)"]
    end

    subgraph WorkerIsolate["Ephemeral Worker Isolates (Isolate.run)"]
        PdfWorker["PdfReportBuilder (A4 / F4 Vector Layout)"]
        ExcelWorker["ExcelService (Import Normalizer & Export .xlsx)"]
        DocxWorker["DocxTemplateEngine (Multi-Template Word XML)"]
        BackupWorker["AndukArchiveService (.anduk ZIP) & LegacyJsonImporter"]
    end

    Screens <--> FilterUI
    Screens <--> Providers
    Providers <-->|"Asynchronous Streams & Queries"| SQLite
    Providers <-->|"Offload Heavy CPU/IO"| WorkerIsolate
    WorkerIsolate <-->|"Batch Transactions"| SQLite
```

---

## 2. Tech Stack & Pustaka Flutter

| Komponen | Package | Peran & Alasan Teknis |
| :--- | :--- | :--- |
| **State & DI** | `flutter_riverpod` | Reactive state dengan `.select()` & `.autoDispose` untuk mencegah *rebuild* berlebih. |
| **Navigasi** | `go_router` | `StatefulShellRoute.indexedStack` 4 tab + pengiriman argumen *type-safe*. |
| **Database Terenkripsi** | `drift`, `sqlcipher_flutter_libs` | Enkripsi SQLite **AES-256 *at-rest*** di *background isolate*, mendukung FTS5 full-text search, SQL Views, & transaksi atomik. |
| **PDF & Print** | `pdf`, `printing` | Layout dokumen vektor ukuran **A4 & F4/Folio**, pratinjau PDF asli, print WiFi/USB/BT, & share. |
| **Excel / CSV** | `excel`, `csv` | Pembacaan impor toleran & penulisan laporan `.xlsx` multi-kolom. |
| **Word `.docx` & Arsip** | `archive`, `xml` | Manipulasi ZIP/XML multi-template `.docx` serta pengemasan bundel backup `.anduk`. |
| **Kriptografi & Kunci** | `flutter_secure_storage`, `cryptography`, `local_auth`, `crypto` | Kunci DB 256-bit di Hardware Keystore/Keychain, enkripsi backup **AES-256-GCM + PBKDF2**, hash PIN, & biometrik. |
| **Update & Integrasi OS** | `http`, `package_info_plus`, `pub_semver`, `shared_preferences`, `file_picker`, `share_plus`, `url_launcher`, `path_provider` | Cek rilis terbaru via GitHub REST API, pembandingan SemVer, pemilih file, bagi dokumen, & tombol WhatsApp. |
| **Visualisasi** | `fl_chart`, `intl` | Grafik demografi usia ringan & format tanggal lokal Indonesia. |

---

## 3. Desain Database Relasional & Buku Mutasi

### 3.1 Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    KARTU_KELUARGA {
        text no_kk PK "16 digit unik"
        text jenis_kk "tetap | pendatang"
        text alamat "Jalan / Gang / No Rumah"
        text rt "3 digit (001)"
        text rw "3 digit (005)"
        text kelurahan
        text kecamatan
        text kabupaten
        text provinsi
        text catatan
        text created_at
        text updated_at
    }

    WARGA {
        int id PK
        text nik UK "16 digit unik"
        text no_kk FK "Nullable (opsional utk anak kos individu)"
        text nama
        text jenis_kelamin "Laki-laki | Perempuan"
        text tempat_lahir
        text tanggal_lahir "YYYY-MM-DD"
        text golongan_darah
        text agama
        text status_perkawinan
        text hubungan_keluarga
        text pendidikan
        text pekerjaan
        text kewarganegaraan "WNI | WNA"
        text no_telepon
        text nama_ayah
        text nama_ibu
        text status_ktp "setempat | luar"
        text status_domisili "domisili | non_domisili"
        text jenis_hunian "tetap | kontrak | kos | menumpang"
        text status_aktif "aktif | pindah | meninggal"
        text domisili_alamat "Fallback jika no_kk NULL (mis. Kos Melati)"
        text domisili_rt "Fallback 3 digit jika no_kk NULL"
        text domisili_rw "Fallback 3 digit jika no_kk NULL"
        text alamat_luar "Alamat KTP Asal (pendatang) / Alamat Rantau"
        text penanggung_jawab "Opsional: Nama pemilik kos/kontrakan"
        text batas_lapor "Opsional: YYYY-MM-DD masa berlaku kontrak/lapor"
        text created_at
        text updated_at
    }

    LOG_MUTASI {
        int id PK
        int warga_id FK "ON DELETE CASCADE"
        text jenis_mutasi "lahir | masuk | merantau | kembali_domisili | alih_ktp | pindah_keluar | meninggal"
        text tanggal_mutasi "YYYY-MM-DD (indexed per periode)"
        text alamat_terkait "Asal kedatangan / Tujuan pindah / Tujuan rantau"
        text keterangan "Alasan pindah / maksud kedatangan"
        text jam_meninggal "Nullable HH:mm"
        text tempat_meninggal "Nullable"
        text metode_pemakaman "Nullable"
        text tanggal_pemakaman "Nullable YYYY-MM-DD"
        text jam_pemakaman "Nullable HH:mm"
        text tempat_pemakaman "Nullable"
        text snapshot_sebelum "JSON ringkas status warga sebelum mutasi (untuk Undo)"
        text created_at
    }

    DOCX_TEMPLATES {
        int id PK
        text nama_template "Contoh: Surat Pengantar RT, Surat Kematian"
        text kategori "umum | domisili | kematian"
        text file_path "Lokasi file .docx lokal"
        text placeholders_json "Metadata hasil scan placeholder"
        text updated_at
    }

    LOG_SURAT {
        int id PK
        text nomor_surat "Contoh: 014/RT.02-RW.05/XII/2026"
        int no_urut "Counter urut per periode/tahun"
        int tahun_buku "Tahun penomoran (mis. 2026)"
        int template_id FK "Nullable ON DELETE SET NULL"
        text nama_jenis_surat "Snapshot nama jenis surat"
        int warga_id FK "Nullable ON DELETE SET NULL"
        text nama_warga_snapshot "Snapshot nama warga pemohon"
        text nik_warga_snapshot "Snapshot NIK pemohon"
        text keperluan "Keterangan / tujuan surat"
        text tanggal_terbit "YYYY-MM-DD"
        text created_at
    }

    TAGS {
        int id PK
        text nama
        text warna
        text scope "warga | kk"
    }

    WARGA_TAGS {
        int warga_id PK, FK
        int tag_id PK, FK
    }

    KK_TAGS {
        text no_kk PK, FK
        int tag_id PK, FK
    }

    KARTU_KELUARGA ||--o{ WARGA : "menaungi"
    WARGA ||--o{ LOG_MUTASI : "riwayat kejadian"
    WARGA ||--o{ LOG_SURAT : "riwayat surat"
    DOCX_TEMPLATES ||--o{ LOG_SURAT : "mencetak"
    WARGA ||--o{ WARGA_TAGS : "memiliki"
    KARTU_KELUARGA ||--o{ KK_TAGS : "memiliki"
    TAGS ||--o{ WARGA_TAGS : "melabeli"
    TAGS ||--o{ KK_TAGS : "melabeli"
```

### 3.2 DDL SQLite, View Resolusi Domisili & FTS5 Search

```sql
-- Kunci Enkripsi & Tuning Performa SQLCipher saat Koneksi Dibuka
PRAGMA key = "x'<64-hex-char-256-bit-key-from-hardware-keystore>'";
PRAGMA cipher_memory_security = OFF; -- Menjaga kecepatan tinggi di Android tanpa mengorbankan enkripsi disk AES-256
PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;
PRAGMA synchronous = NORMAL;
PRAGMA temp_store = MEMORY;
PRAGMA cache_size = -8000; -- 8 MB RAM cache

-- 1. Kartu Keluarga
CREATE TABLE kartu_keluarga (
  no_kk TEXT PRIMARY KEY CHECK (length(no_kk) = 16),
  jenis_kk TEXT NOT NULL DEFAULT 'tetap' CHECK (jenis_kk IN ('tetap', 'pendatang')),
  alamat TEXT NOT NULL DEFAULT '',
  rt TEXT NOT NULL DEFAULT '',
  rw TEXT NOT NULL DEFAULT '',
  kelurahan TEXT NOT NULL DEFAULT '',
  kecamatan TEXT NOT NULL DEFAULT '',
  kabupaten TEXT NOT NULL DEFAULT '',
  provinsi TEXT NOT NULL DEFAULT '',
  catatan TEXT NOT NULL DEFAULT '',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_kk_jenis_rtrw ON kartu_keluarga(jenis_kk, rt, rw);

-- 2. Warga
CREATE TABLE warga (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nik TEXT NOT NULL UNIQUE CHECK (length(nik) = 16),
  no_kk TEXT REFERENCES kartu_keluarga(no_kk)
    ON UPDATE CASCADE
    ON DELETE SET NULL,
  nama TEXT NOT NULL,
  jenis_kelamin TEXT NOT NULL CHECK (jenis_kelamin IN ('Laki-laki', 'Perempuan')),
  tempat_lahir TEXT NOT NULL DEFAULT '',
  tanggal_lahir TEXT NOT NULL, -- YYYY-MM-DD
  golongan_darah TEXT NOT NULL DEFAULT 'Tidak Tahu',
  agama TEXT NOT NULL DEFAULT '',
  status_perkawinan TEXT NOT NULL DEFAULT '',
  hubungan_keluarga TEXT NOT NULL DEFAULT '',
  pendidikan TEXT NOT NULL DEFAULT '',
  pekerjaan TEXT NOT NULL DEFAULT '',
  kewarganegaraan TEXT NOT NULL DEFAULT 'WNI',
  no_telepon TEXT NOT NULL DEFAULT '',
  nama_ayah TEXT NOT NULL DEFAULT '',
  nama_ibu TEXT NOT NULL DEFAULT '',

  -- Matriks KTP x Domisili x Siklus Aktif
  status_ktp TEXT NOT NULL DEFAULT 'setempat'
    CHECK (status_ktp IN ('setempat', 'luar')),
  status_domisili TEXT NOT NULL DEFAULT 'domisili'
    CHECK (status_domisili IN ('domisili', 'non_domisili')),
  jenis_hunian TEXT NOT NULL DEFAULT 'tetap'
    CHECK (jenis_hunian IN ('tetap', 'kontrak', 'kos', 'menumpang')),
  status_aktif TEXT NOT NULL DEFAULT 'aktif'
    CHECK (status_aktif IN ('aktif', 'pindah', 'meninggal')),

  -- Alamat Domisili Individu (digunakan bila no_kk IS NULL, misal anak kos)
  domisili_alamat TEXT NOT NULL DEFAULT '',
  domisili_rt TEXT NOT NULL DEFAULT '',
  domisili_rw TEXT NOT NULL DEFAULT '',

  -- Alamat Luar (Alamat KTP asal bagi pendatang, atau Alamat Rantau bagi non-domisili)
  alamat_luar TEXT NOT NULL DEFAULT '',
  penanggung_jawab TEXT NOT NULL DEFAULT '',
  batas_lapor TEXT, -- Nullable YYYY-MM-DD

  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Covering & Composite Indexes untuk Filter Cepat
CREATE INDEX idx_warga_klasifikasi ON warga(status_aktif, status_ktp, status_domisili, tanggal_lahir);
CREATE INDEX idx_warga_nokk_aktif ON warga(no_kk, status_aktif);
CREATE INDEX idx_warga_nama ON warga(nama COLLATE NOCASE);
CREATE INDEX idx_warga_hunian ON warga(status_aktif, jenis_hunian);

-- 3. Buku / Log Mutasi Penduduk
CREATE TABLE log_mutasi (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  warga_id INTEGER NOT NULL REFERENCES warga(id) ON DELETE CASCADE,
  jenis_mutasi TEXT NOT NULL CHECK (
    jenis_mutasi IN (
      'lahir', 'masuk', 'merantau', 'kembali_domisili',
      'alih_ktp', 'pindah_keluar', 'meninggal'
    )
  ),
  tanggal_mutasi TEXT NOT NULL, -- YYYY-MM-DD
  alamat_terkait TEXT NOT NULL DEFAULT '',
  keterangan TEXT NOT NULL DEFAULT '',
  jam_meninggal TEXT,
  tempat_meninggal TEXT,
  metode_pemakaman TEXT,
  tanggal_pemakaman TEXT,
  jam_pemakaman TEXT,
  tempat_pemakaman TEXT,
  snapshot_sebelum TEXT NOT NULL DEFAULT '{}',
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_mutasi_periode ON log_mutasi(tanggal_mutasi, jenis_mutasi);
CREATE INDEX idx_mutasi_warga ON log_mutasi(warga_id, id DESC);

-- 4. View Terpadu Warga + Resolusi Alamat Domisili Efektif
CREATE VIEW vw_warga_lengkap AS
SELECT
  w.*,
  COALESCE(kk.alamat, w.domisili_alamat) AS alamat_efektif,
  COALESCE(kk.rt, w.domisili_rt) AS rt_efektif,
  COALESCE(kk.rw, w.domisili_rw) AS rw_efektif,
  COALESCE(kk.kelurahan, '') AS kelurahan_efektif,
  COALESCE(kk.kecamatan, '') AS kecamatan_efektif,
  COALESCE(kk.kabupaten, '') AS kabupaten_efektif,
  COALESCE(kk.provinsi, '') AS provinsi_efektif
FROM warga w
LEFT JOIN kartu_keluarga kk ON w.no_kk = kk.no_kk;

-- 5. Tabel Template Word (.docx) & Buku Register Surat Keluar
CREATE TABLE docx_templates (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nama_template TEXT NOT NULL,
  kategori TEXT NOT NULL DEFAULT 'umum' CHECK (kategori IN ('umum', 'domisili', 'kematian')),
  file_path TEXT NOT NULL,
  placeholders_json TEXT NOT NULL DEFAULT '[]',
  updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE log_surat (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nomor_surat TEXT NOT NULL,
  no_urut INTEGER NOT NULL,
  tahun_buku INTEGER NOT NULL,
  template_id INTEGER REFERENCES docx_templates(id) ON DELETE SET NULL,
  nama_jenis_surat TEXT NOT NULL,
  warga_id INTEGER REFERENCES warga(id) ON DELETE SET NULL,
  nama_warga_snapshot TEXT NOT NULL,
  nik_warga_snapshot TEXT NOT NULL DEFAULT '',
  keperluan TEXT NOT NULL DEFAULT '',
  tanggal_terbit TEXT NOT NULL, -- YYYY-MM-DD
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_surat_periode ON log_surat(tahun_buku, no_urut DESC);
CREATE INDEX idx_surat_tanggal ON log_surat(tanggal_terbit DESC);

-- 6. FTS5 Virtual Table untuk Pencarian Instan (< 5 ms pada puluhan ribu warga)
CREATE VIRTUAL TABLE warga_fts USING fts5(
  nik,
  no_kk,
  nama,
  alamat_luar,
  pekerjaan,
  content='warga',
  content_rowid='id'
);
```
*(Sinkronisasi `warga_fts` dijaga otomatis lewat 3 trigger ringan `AFTER INSERT / UPDATE / DELETE ON warga`).*

---

## 4. Strategi Optimasi Performa Tinggi di Flutter

Agar aplikasi terasa sangat ringan dan responsif di semua kelas perangkat Android/iOS:

### 4.1 Optimasi Memori & Rendering List (`O(1)` Scroll Layout)
1. **DTO Proyeksi Ringan (`WargaListItemDto`)**:
   - Query untuk halaman daftar **tidak melakukan `SELECT *`** (yang menarik 30+ kolom). Query hanya mengambil 10 kolom tampilan kartu (`id, nik, nama, jenis_kelamin, tanggal_lahir, rt_efektif, rw_efektif, status_ktp, status_domisili, status_aktif`). Pemakaian RAM turun ~70%.
2. **Fixed-Extent Sliver List (2-Baris Tenang)**:
   - Komponen baris daftar warga dirancang 2 baris bersih bertinggi seragam (`72.0 dp`), lalu dirender dengan `SliverFixedExtentList` / `ListView.builder(itemExtent: 72.0)`.
   - Flutter tidak perlu mengukur tinggi ribuan widget satu per satu saat pengguna menggeser *scrollbar* dengan cepat dari atas ke bawah.
3. **Windowed / Keyset Pagination untuk Skala Besar**:
   - Query daftar memuat halaman bertahap (`LIMIT 100` dengan *infinite scroll* mulus), sementara perhitungan total hasil (`COUNT(*)`) berjalan paralel dalam satu query ringan berindeks.

### 4.2 Eksekusi Latar Belakang (`Isolate`) Tanpa Membekukan UI
Seluruh operasi berat dibungkus sebagai fungsi murni yang dijalankan di *Worker Isolate*:
- `Isolate.run(() => PdfReportBuilder.buildBytes(payload))` → membangkitkan `Uint8List` PDF puluhan halaman sambil UI tetap menampilkan animasi *progress* yang halus.
- `Isolate.run(() => ExcelService.parseAndNormalize(fileBytes))` → memvalidasi dan menormalisasi ribuan baris Excel sebelum menampilkan preview hasil ke pengguna.
- `Isolate.run(() => DocxTemplateService.renderDocx(templateBytes, fields))` → memanipulasi XML Word tanpa sedikit pun *frame drop*.

### 4.3 Granular State Rebuilds (Riverpod)
- Pencarian teks menggunakan *debounce* `250 ms` di sisi *controller* sebelum memicu query `warga_fts`.
- Statistik di Beranda menggunakan satu query agregasi tunggal (`SUM(CASE WHEN ...)` dalam satu kali sapuan indeks `idx_warga_klasifikasi`), bukan menjalankan 10 query `COUNT` terpisah.

---

## 5. Desain Modul Inti: Mutasi, Filter Presisi & Laporan

### 5.1 Mesin Transaksi Mutasi & Suksesi Kepala Keluarga (`MutasiService`)
Semua perubahan status penduduk dieksekusi dalam satu transaksi database:
1. **Simpan `snapshot_sebelum`**: Menyimpan JSON ringkas `{status_ktp, status_domisili, status_aktif, no_kk, hubungan_keluarga}` ke `log_mutasi`.
2. **Perbarui Status di `warga`** & catat baris baru di `log_mutasi`.
3. **Cek Integritas Kepala Keluarga**:
   - Bila warga yang dimutasi ke `pindah` atau `meninggal` adalah `Kepala Keluarga` dan `SELECT COUNT(*) FROM warga WHERE no_kk = :noKk AND status_aktif = 'aktif'` masih `> 0`, transaksi mengembalikan flag `needsNewHeadOfFamily = true` beserta daftar kandidat anggota aktif di KK tersebut agar UI segera meminta penunjukan Kepala Keluarga baru.
4. **Mutasi Pindah 1 KK & Pecah KK**:
   - *Pindah 1 KK*: Mengiterasi seluruh anggota `aktif` pada `no_kk` yang dipilih, memperbarui `status_aktif = 'pindah'`, dan mencatat `log_mutasi` untuk tiap anggota dalam satu transaksi atomik.
   - *Pecah KK*: Membuat record `kartu_keluarga` baru (menyalin alamat default dari KK induk), lalu memindahkan `no_kk` dan `hubungan_keluarga` anggota terpilih ke KK baru tersebut.

### 5.2 Mesin Filter SQL & Preset Pintar (`WargaFilterSpec`)
- **Pemetaan Preset Klasifikasi ke Predikat SQL**:
  - *Penghuni Domisili Fisik*: `status_aktif = 'aktif' AND status_domisili = 'domisili'`
  - *Warga Resmi KTP Setempat*: `status_aktif = 'aktif' AND status_ktp = 'setempat'`
  - *Pendatang / Kos / Kontrak (Buku Penduduk Sementara)*: `status_aktif = 'aktif' AND status_ktp = 'luar' AND status_domisili = 'domisili'`
  - *Warga Merantau (Non-Domisili)*: `status_aktif = 'aktif' AND status_ktp = 'setempat' AND status_domisili = 'non_domisili'`
- **Konsistensi 100% Batas Tanggal Usia**:
  - Kategori usia *Balita s/d Lansia Risti* maupun filter *Wajib KTP (≥ 17 tahun)* dikonversi menjadi batas `tanggal_lahir BETWEEN :earliest AND :latest` (atau menggunakan tanggal wafat pada `log_mutasi` terakhir bila memfilter arsip warga meninggal).
- **Draft State & Saved Presets**:
  - `FilterBottomSheet` memodifikasi salinan *draft* lokal dan menampilkan tombol live **`Tampilkan (N Warga)`**. Kombinasi filter yang sering dipakai dapat disimpan pengguna sebagai JSON `WargaFilterSpec` di daftar *Preset Tersimpan*.

### 5.3 Mesin Cetak PDF (A4/F4 + Sensor NIK), Excel & Register Surat `.docx`
1. **`PdfReportBuilder` (`package:pdf` + `printing`) & Mode Sensor Privasi**:
   - Mendukung kertas **A4** (`210 × 297 mm`) dan **F4 / Folio** (`215 × 330 mm`), orientasi Portrait/Landscape, pembobotan lebar kolom (`flexWeight`), pengulangan header tabel tiap halaman, anti-*orphan* pada cetak grup KK, Kop Wilayah + ringkasan filter aktif otomatis, nomor halaman, dan blok tanda tangan opsional.
   - **Masking NIK & No. KK (`maskSensitiveIds`)**: Saat toggle *Samarkan NIK & No. KK* diaktifkan pada `ReportOptions`, fungsi `DataNormalizer.maskIdentity16(val)` menyensor digit ke-7 s/d 12 menjadi bintang (`320112******0001`) secara seragam pada output **PDF** maupun **Excel (`.xlsx`)**.
   - Menyediakan 6 template laporan bawaan:
     1. *Laporan Rekapitulasi Statistik Demografi (Agregat per RT/RW, Usia L/P, Pendidikan, Pekerjaan, & Mutasi)*
     2. *Daftar Warga / Buku Induk / Buku Penduduk Sementara*
     3. *Rekapitulasi Kartu Keluarga*
     4. *Buku Mutasi Penduduk (Rekap Masuk & Keluar per Periode)*
     5. *Buku Register Surat Keluar*
     6. *Lembar Biodata Warga / KK Satuan*
2. **`ExcelService` (`package:excel`)**:
   - Mengekspor hasil filter warga, daftar KK, buku mutasi, atau register surat keluar langsung ke file `.xlsx` (menghormati opsi `maskSensitiveIds`).
3. **`DocxTemplateService` & Penomoran Surat Otomatis (`SuratNumberGenerator`)**:
   - Mengelola banyak template `.docx` di tabel `docx_templates` (*Surat Pengantar RT*, *Surat Domisili*, *Surat Pemberitahuan Meninggal*, dll.).
   - **Auto-Nomor Surat**: Mengambil `MAX(no_urut) + 1` pada `tahun_buku` berjalan (bila opsi *Reset Tiap Tahun* aktif) dan memformat pola kustom dari Pengaturan (contoh: `{no_urut}/RT.{rt}-RW.{rw}/{bulan_romawi}/{tahun}` → `014/RT.002-RW.005/XII/2026`). Nomor ini otomatis ditampilkan di dialog konfirmasi (masih bisa diedit manual bila diperlukan), disuntikkan ke placeholder `{nomor_surat}` di dalam Word XML, lalu dicatat secara atomik ke tabel `log_surat`.
   - Menggabungkan split `<w:r>` XML runs pada `word/document.xml`, menyuntikkan field warga, alamat efektif, alamat asal/rantau, data kematian/pemakaman, tanggal surat hari ini (`{hari_ini}`, `{tgl_hari_ini}`), perataan `<`/`>`/`<>`, serta input `{custom1..N}`.

### 5.4 Mesin Agregasi Statistik Multi-Dimensi (`StatistikDao`)
Menggantikan perhitungan statistik aplikasi lama yang terbatas dan berulang di memori JS:
- **Parameterized Scope Predicate**: Seluruh fungsi statistik menerima `StatistikScope(rt, rw, populasiMode: domisiliFisik | ktpSetempat | semuaAktif)` yang diterjemahkan langsung ke klausa `WHERE` berindeks pada `vw_warga_lengkap`.
- **Single-Pass SQL Aggregations (< 15 ms untuk 20.000 Warga)**:
  - *KPI & Usia × Gender*: Satu query `SUM(CASE WHEN tanggal_lahir BETWEEN ... AND jenis_kelamin = 'Laki-laki' THEN 1 ELSE 0 END)` menghitung distribusi 7 kelompok usia terpilah L/P sekaligus angka *Wajib KTP (≥ 17 tahun)*.
  - *Distribusi Kategori (`GROUP BY`)*: Rekap per Wilayah (`GROUP BY rw_efektif, rt_efektif`), Pendidikan, Pekerjaan, Status Perkawinan (lengkap 4 status), Agama, Golongan Darah, serta Tag (`JOIN warga_tags / kk_tags GROUP BY tag_id`).
  - *Tren Mutasi Bulanan*: `SELECT substr(tanggal_mutasi, 1, 7) AS bulan, jenis_mutasi, COUNT(*) FROM log_mutasi WHERE tanggal_mutasi LIKE ':tahun-%' GROUP BY bulan, jenis_mutasi`.
- **1-Tap Drill-Down Mapper**: Setiap baris hasil statistik menghasilkan objek `WargaFilterSpec` yang ekuivalen sehingga ketika diketuk pengguna, daftar warga menampilkan baris yang jumlahnya **dijamin sama persis** dengan angka di grafik.

---

## 6. Arsitektur Keamanan Enkripsi, Backup `.anduk` & GitHub Updater

### 6.1 Desain Enkripsi 2-Lapis (*At-Rest* & *In-Transit Backup*)
Karena database menyimpan PII sensitif (NIK, No. KK, Nama Ibu Kandung, Tanggal Lahir), perlindungan diterapkan pada dua titik rawan tanpa mengorbankan kecepatan maupun kemudahan pengguna:

1. **Lapisan 1 — Enkripsi Database Lokal (`SQLCipher AES-256`)**:
   - Saat aplikasi pertama kali dijalankan, `DatabaseKeyService` membangkitkan kunci acak kriptografis 32-byte (`256-bit`) dan menyimpannya di dalam **Android Keystore / iOS Keychain** melalui `FlutterSecureStorage` (`encryptedSharedPreferences: true`).
   - Drift membuka koneksi `NativeDatabase.createInBackground` menggunakan `sqlcipher_flutter_libs` dan menyuntikkan `PRAGMA key = "x'...'"` di callback `setup`.
   - `AndroidManifest.xml` menetapkan `android:allowBackup="false"` dan `android:fullBackupContent="false"` agar kunci dan database tidak pernah bocor keluar perangkat tanpa sepengetahuan pengguna.
2. **Lapisan 2 — Enkripsi File Backup Eksternal (`.anduk` AES-256-GCM)**:
   - Risiko kebocoran terbesar di lapangan adalah file backup yang dikirim via WhatsApp atau disimpan di Google Drive.
   - Bundel ZIP backup dikompresi di *Worker Isolate*, lalu dibungkus dengan header *magic bytes* `ANDUKENC` +versi (`1 byte`) + `16-byte random salt` + `12-byte random nonce` + ciphertext **AES-256-GCM** + `16-byte MAC Authentication Tag` (`package:cryptography`).
   - Kunci enkripsi diturunkan dari *Password Backup* pengguna menggunakan **PBKDF2-HMAC-SHA256 (100.000 iterasi)**. Autentikasi GCM otomatis mendeteksi apabila password salah atau file backup korup sebelum menyentuh database aktif.

### 6.2 Struktur Bundel Internal `.anduk` (Sebelum Dienkripsi AES-256-GCM)
Menggantikan backup `.json` tunggal agar template surat `.docx` yang sudah diunggah pengguna juga ikut terselamatkan saat ganti perangkat:
```text
Payload ZIP di dalam Anduk_Backup_2026-12-11.anduk
├── manifest.json          # Versi aplikasi, skema v3, waktu ekspor, jumlah record, SHA-256 checksum
├── data.json              # Seluruh isi kartu_keluarga, warga, log_mutasi, tags, relasi tag, saved_filters
├── settings.json          # Profil wilayah, kop laporan, konfigurasi kategori usia
└── templates/             # Seluruh file fisik .docx template surat milik pengguna
    ├── 1_surat_pengantar_rt.docx
    └── 2_pemberitahuan_meninggal.docx
```
- **Auto-Snapshot Safety Net**: Sebelum menjalankan *Hapus Massal* atau *Replace Backup*, `AndukArchiveService` otomatis membuat `auto_snapshot_latest.anduk` (terenkripsi dengan kunci Keystore perangkat) di direktori internal aplikasi sehingga pengguna memiliki tombol darurat *"Pulihkan Kondisi Sebelum Dihapus"*.

### 6.3 Isolasi Utilitas Sementara (`LegacyKDatabaseImporter`)
- Ditempatkan terpisah di `lib/core/services/legacy_kdatabase_importer.dart`.
- Membaca file `.json` dari aplikasi React Native lama (`K-Database` v1.0 / v2.0), mengabaikan data `pajak`, menormalisasi RT/RW ke 3 digit, mengekstrak `kartu_keluarga` dari `no_kk`, memetakan warga hidup → `aktif (setempat + domisili)`, warga pindah → `pindah` + `log_mutasi`, warga meninggal → `meninggal` + `log_mutasi`, serta memulihkan seluruh `tags`.

### 6.4 Arsitektur Cek Update dari GitHub Releases (`GithubUpdateService`)
Dirancang khusus agar ramah terhadap sifat *offline-first* aplikasi dan bebas dari blokir *Google Play Protect*:

```mermaid
sequenceDiagram
    participant App as App Startup / Menu Tentang
    participant Svc as GithubUpdateService
    participant Prefs as SharedPreferences
    participant GH as GitHub REST API (/releases/latest)
    participant Browser as System Browser / Download Manager

    App->>Svc: checkForUpdate(isManual: false/true)
    alt Otomatis & belum lewat 24 jam sejak cek terakhir
        Svc-->>App: Skip (hemat kuota & hindari rate-limit GitHub 60 req/jam)
    else Waktunya cek atau Manual
        Svc->>GH: GET https://api.github.com/repos/{owner}/{repo}/releases/latest (timeout 6s)
        alt Offline / Timeout
            Svc-->>App: Silent ignore (bila otomatis) / Toast info (bila manual)
        else HTTP 200 OK
            Svc->>Prefs: Simpan lastUpdateCheckAt
            Svc->>Svc: Bandingkan SemVer tag_name (mis. v1.2.0) > currentVersion (package_info_plus)
            opt Versi lebih baru & != skippedVersion (atau isManual)
                Svc->>Svc: Pilih aset .apk yang cocok dengan ABI perangkat (arm64-v8a / universal)
                Svc-->>App: Tampilkan UpdateBottomSheet (Versi, Tanggal, Changelog Markdown, Ukuran APK)
                App->>Browser: Klik "Unduh APK" -> url_launcher (LaunchMode.externalApplication)
            end
        end
    end
```
- **Tanpa `REQUEST_INSTALL_PACKAGES`**: Dengan menyerahkan pengunduhan URL aset `.apk` resmi GitHub Release ke browser sistem, aplikasi tidak memerlukan izin instalasi paket berisiko tinggi yang sering memicu peringatan keamanan palsu pada Android 12–15+.

### 6.5 Pipeline CI/CD GitHub Actions, Split-ABI APK & Konsistensi Keystore
Agar fitur `GithubUpdateService` dapat memperbarui aplikasi secara mulus tanpa ditolak Android (*Package Signature Conflict*):
1. **Konsistensi Signing Keystore**:
   - Satu file `upload-keystore.jks` tetap disimpan sebagai *Base64* di **GitHub Actions Secrets** (`KEYSTORE_BASE64`, `KEY_ALIAS`, `KEY_PASSWORD`, `STORE_PASSWORD`). Seluruh rilis APK resmi wajib ditandatangani dengan keystore ini.
2. **Otomasi `.github/workflows/release.yml` (Trigger: `push` tag `v*.*.*`)**:
   - Menjalankan `flutter pub get`, `flutter analyze`, dan `flutter test`.
   - Mem-build **Split-per-ABI APK** (`flutter build apk --release --split-per-abi`) untuk menghasilkan `app-arm64-v8a-release.apk` (~18 MB, mayoritas HP modern), `app-armeabi-v7a-release.apk` (HP 32-bit lama), serta satu `app-universal-release.apk` sebagai *fallback*.
   - Menghasilkan file `SHA256SUMS.txt` dan mempublikasikan seluruh aset tersebut ke **GitHub Releases** secara otomatis. `GithubUpdateService` di dalam aplikasi membaca `Build.SUPPORTED_ABIS` perangkat dan memilih URL unduhan APK terkecil yang cocok.

---

## 7. Struktur Folder Project Flutter (`y:\FlutterApp\anduk`)

```text
y:\FlutterApp\anduk\
├── .github/
│   └── workflows/
│       └── release.yml                        # CI/CD: Test, Sign Keystore, Split-ABI APK & GitHub Release
├── docs/
│   ├── DESIGN.md                              # Design System: Sand & Warm Ink (Spacious Editorial)
│   ├── PRD.md                                 # Product Requirements Document v3.2
│   └── SDD.md                                 # Software Design Document v3.2
├── lib/
│   ├── main.dart                              # Entry point & ProviderScope
│   ├── app.dart                               # MaterialApp.router, Tema M3, & AppLockOverlay
│   ├── core/
│   │   ├── constants/
│   │   │   └── dukcapil_constants.dart        # Master referensi Dukcapil & kamus normalisasi
│   │   ├── database/
│   │   │   ├── app_database.dart              # Skema Drift, View, FTS5, & Background Isolate init
│   │   │   └── daos/
│   │   │       ├── kk_dao.dart                # CRUD KK, pecah KK, filter KK, deteksi KK tanpa Kepala
│   │   │       ├── mutasi_dao.dart            # Transaksi mutasi masuk/keluar, rekap periode, & Undo
│   │   │       ├── surat_dao.dart             # Counter nomor surat otomatis & Buku Register Surat Keluar
│   │   │       ├── tag_dao.dart               # CRUD Tag & relasi warga_tags / kk_tags
│   │   │       └── warga_dao.dart             # Proyeksi ringan, FTS5 + SQL Filter Engine, statistik
│   │   ├── models/
│   │   │   ├── warga_filter_spec.dart         # Spesifikasi filter, preset bawaan, & sort
│   │   │   └── report_models.dart             # Model kertas A4/F4, bobot kolom, & payload laporan
│   │   ├── router/
│   │   │   └── app_router.dart                # GoRouter 4-tab shell & detail routes
│   │   ├── services/
│   │   │   ├── anduk_archive_service.dart     # Backup/Restore .anduk (AES-256-GCM + ZIP) & Auto-Snapshot
│   │   │   ├── app_lock_service.dart          # SHA-256 PIN (SecureStorage), biometrik, & privacy screen
│   │   │   ├── database_key_service.dart      # Manajemen kunci SQLCipher 256-bit di Hardware Keystore
│   │   │   ├── docx_template_service.dart     # Multi-template Word (.docx) scanner & generator
│   │   │   ├── excel_service.dart             # Import toleran & Export laporan .xlsx (Isolate)
│   │   │   ├── github_update_service.dart     # Cek rilis terbaru GitHub API, SemVer, & ABI APK selector
│   │   │   ├── legacy_kdatabase_importer.dart # [Utilitas Sementara] Importer JSON aplikasi lama
│   │   │   ├── pdf_report_service.dart        # Vector PDF Builder A4/F4 4 jenis laporan (Isolate)
│   │   │   └── preferences_service.dart       # Profil wilayah, kop tanda tangan, & kategori usia
│   │   ├── theme/
│   │   │   └── app_theme.dart                 # Sand & Warm Ink Material 3 (Spacious Cozy Light & Dark)
│   │   └── utils/
│   │       ├── age_calculator.dart            # Hitung usia presisi & konversi batas tanggal SQL
│   │       ├── data_normalizer.dart           # Normalisasi RT/RW ('001'), telepon WA, & sinonim Excel
│   │       └── nik_parser.dart                # Ekstraksi saran Tgl Lahir & Gender dari 16 digit NIK
│   ├── shared/
│   │   └── widgets/                           # SearchBar, FilterChips, PresetBar, TagPicker, PinPad
│   └── features/
│       ├── beranda/                           # Tab 1: Hero Populasi & Layar Statistik Demografi Lengkap
│       ├── warga/                             # Tab 2: Direktori Warga O(1) List, FilterSheet, Detail & Form
│       ├── keluarga_mutasi/                   # Tab 3: Direktori KK, Detail KK, & Buku Mutasi Penduduk
│       ├── report/                            # Layar Live PDF Preview (A4/F4) & Export Excel
│       └── pengaturan/                        # Tab 4: Wilayah/Kop, Multi-Template .docx, Tag, PIN, Backup
└── test/
    ├── utils/                                 # Test NikParser, AgeCalculator, DataNormalizer
    ├── database/                              # Test Matriks Domisili, Buku Mutasi + Undo, FTS5 + Filter
    └── services/                              # Test PDF A4/F4, Multi-Docx, Backup .anduk, & Legacy Import
```

---

## 8. Rencana Pengujian & Jaminan Kualitas

1. **Domicile Matrix & Mutation Undo Test**: Memastikan seluruh transisi (`Tetap Domisili` ↔ `Merantau Non-Domisili`, `Pendatang Kos Tanpa KK` → `Alih KTP Tetap`, `Pindah 1 KK`, dan `Undo Mutasi` via `snapshot_sebelum`) menjaga akurasi hitungan *Penghuni Fisik* vs *Warga KTP Setempat*.
2. **Benchmark Performa 20.000 Warga**: Pengujian menggunakan 20.000 data sintetis di SQLite in-memory untuk memverifikasi waktu eksekusi `watchFilteredWarga` + `warga_fts` tetap di bawah `30 ms`.
3. **Parity & Multi-Page Print Test**: Memastikan kesamaan 100% angka Beranda vs Filter serta ketiadaan teks terpotong pada cetakan PDF A4 dan F4/Folio.
