# Design System & UI/UX Specification
## **Anduk** — *"Spacious Cozy Editorial"* (Palet C: Sand & Warm Ink)

| Atribut | Detail |
| :--- | :--- |
| **Palet Resmi** | **Sand & Warm Ink** (Kanvas Pasir Hangat `#F8F6F2` • Tinta Hangat `#2F3336` • Aksen Terakota `#B85D43`) |
| **Karakter Visual** | **Lega, Tenang, Bersih, & Profesional** (Terinspirasi dari *Claude / Notion / Things 3*) |
| **Target UI** | Flutter Material 3 (`ThemeData` + `ThemeExtension<CozyTokens>`) • Cozy Light & Warm Charcoal Dark Mode |
| **Ikon Aplikasi** | Sand & Warm Ink Resmi (`assets/icon/app_icon.png` + Android Adaptive Icon `#F8F6F2`) |
| **Versi Dokumen** | 3.4 |

---

## 1. Filosofi Utama: *"Cozy Lahir dari Ruang Napas (Whitespace)"*

Agar aplikasi terasa benar-benar **nyaman (*cozy*)** sekaligus **profesional**, antarmuka tidak boleh terasa penuh sesak (*overcrowded*). Empat aturan anti-padat yang wajib dipatuhi pada seluruh layar Flutter:

1. **Prinsip "2-Baris Tenang" pada Daftar (`Warga` & `KK`)**:
   - Baris daftar **dilarang** menampilkan NIK 16 digit, pekerjaan, atau deretan tombol aksi berulang.
   - Setiap item daftar hanya menampilkan **2 baris bersih**:
     - *Baris 1*: **Nama Lengkap** (`15 sp SemiBold`) + *exception badge* di kanan (jika ada).
     - *Baris 2*: `RT 001 / RW 005  ·  44 tahun` (`12.5 sp`, warna `textMuted`).
   - Seluruh detail lengkap (NIK berformat `320115 · 150582 · 0001`, No. KK, pekerjaan, tag, tombol *Buat Surat*, *Mutasi*, *WhatsApp*) ditampilkan dengan lega di layar/sheet **Detail**.
2. **Badge Hanya untuk Pengecualian (*Exception-Only Badges*)**:
   - Karena mayoritas warga adalah *Warga Tetap* dan *KK Tetap*, menampilkan label `[Tetap]` berwarna di setiap baris hanya menciptakan kebisingan visual.
   - Warga/KK tetap tampil bersih **tanpa badge**; pill lembut hanya muncul untuk kondisi khusus seperti **`Kos/Kontrak`** atau **`Merantau`**.
3. **Satu Fokus Utama per Layar (*Progressive Disclosure*)**:
   - **Beranda** tidak dijejali tab grafik bertumpuk atau 4 kotak KPI kecil yang sempit. Beranda menampilkan **1 Kartu Hero Populasi** yang tenang (angka utama besar, pita rasio L/P halus, ringkasan KK & mutasi di bagian bawah kartu yang sama) diikuti daftar navigasi **Akses Cepat** yang lega.
   - Grafik distribusi lengkap (Usia, Per RT, Pendidikan, Pekerjaan, Agama, Golongan Darah, Tag) ditempatkan pada halaman khusus **`StatistikScreen`** yang lapang dan fokus.
4. **Pengelompokan Permukaan Lembut (*Grouped Inset Cards*), Minim Kotak Kecil**:
   - Item-item sejenis dikelompokkan dalam **satu kontainer putih bersih bersudut `24 dp`** dengan garis pemisah tipis (`Divider 1 dp`), bukan membungkus setiap baris dengan kotak berbingkai sendiri-sendiri.

---

## 2. Token Warna Resmi — **Sand & Warm Ink**

| Token Semantik | Cozy Light (`HEX`) | Warm Dark (`HEX`) | Peran pada Antarmuka Flutter |
| :--- | :---: | :---: | :--- |
| `canvasBackground` | `#F8F6F2` | `#161615` | Latar belakang utama `Scaffold` (Pasir hangat yang rileks di mata) |
| `surfaceCard` | `#FFFFFF` | `#20201E` | Permukaan kartu utama, grup daftar, bottom sheet, & bottom nav |
| `surfaceSubtle` | `#F1EEE8` | `#292826` | Kolom search tanpa garis tepi, track segmented switch, latar info |
| `borderHairline` | `#EAE6DF` | `#32312E` | Garis tepi kartu `1.0 dp` & garis pemisah antar-item (`Divider`) |
| `textPrimary` | `#232425` | `#EFECE6` | Teks judul, nama warga, dan angka utama (kontras tinggi namun lembut) |
| `textMuted` | `#767470` | `#9A9892` | Sub-judul, metadata `RT/RW · Usia`, dan ikon non-aktif |
| `primary` (*Warm Ink*) | `#2F3336` | `#EAE6DF` | Tombol aksi primer (`+ Tambah`, `Tampilkan Hasil`, pill filter aktif) |
| `onPrimary` | `#FFFFFF` | `#181817` | Teks/ikon di atas tombol `primary` |
| `accent` (*Terracotta*) | `#B85D43` | `#E08A70` | Tab navigasi aktif, progress bar statistik, & titik indikator Tag |
| `accentSoft` | `#F7ECE8` | `#38251F` | Latar ikon aksen hangat |
| `sage` (*Positive*) | `#4C6E58` | `#8DB89B` | Mutasi `+ Masuk / + Lahir`, tombol WhatsApp, status enkripsi aktif |
| `sageSoft` | `#EAF1EC` | `#213026` | Latar pill positif lembut |
| `ochre` (*Attention*) | `#A66E2A` | `#E2B06D` | Pill status `Kos/Kontrak`, banner pengingat halus |
| `ochreSoft` | `#F8F0E4` | `#352B1D` | Latar pill `Kos/Kontrak` |
| `civicTeal` (*Male/Info*) | `#42687C` | `#87B5CB` | Avatar Laki-laki, pill status `Merantau` |
| `tealSoft` | `#E8F0F4` | `#1F2C33` | Latar avatar Laki-laki & pill `Merantau` |
| `dustyRose` (*Female*) | `#A15867` | `#DC95A4` | Avatar Perempuan |
| `roseSoft` | `#F6ECEE` | `#342226` | Latar avatar Perempuan |
| `danger` (*Destructive*) | `#A83E3B` | `#E48986` | Konfirmasi hapus & pesan validasi error |

---

## 3. Tipografi & Hierarki Baca

Dibundel *offline* di `assets/fonts/` menggunakan kombinasi huruf humanis bersih dan monospace presisi:

1. **Huruf Utama — `Plus Jakarta Sans`**
   - *Hero Number (Beranda)*: `36 sp`, `FontWeight.w700`, `tabularFigures`, `letterSpacing: -0.8`
   - *Screen Title*: `24 sp`, `FontWeight.w700`, `letterSpacing: -0.5`
   - *Card / Section Title*: `16 sp`, `FontWeight.w600`
   - *List Primary (Nama Warga/KK)*: `15 sp`, `FontWeight.w600`, `height: 1.35`
   - *Body / Form Field*: `14 sp`, `FontWeight.w500`, `height: 1.45`
   - *Secondary / Subtitle / Pill*: `12.5 sp`, `FontWeight.w500`
2. **Huruf Identitas & Kode — `JetBrains Mono` (`tabularFigures`)**
   - Khusus untuk menampilkan **NIK**, **Nomor KK**, dan **Nomor Surat** di halaman Detail & Form.
   - Ditampilkan berirama `6-6-4` (`320115 · 150582 · 0001`) sesuai struktur Dukcapil agar mudah diverifikasi secara visual tanpa memusingkan mata.
3. **Disiplin Micro-Copy & Aturan Anti-Wrap (`Single-Line Pill Guard`)**:
   - **Dilarang Keras Terlipat 2 Baris pada Pill/Toggle/Badge**: Seluruh komponen *segmented toggle*, *status badge*, *chip filter*, dan tombol aksi di Flutter wajib mengunci `maxLines: 1, softWrap: false`, sedangkan teks utama di sebelahnya wajib dibungkus `Expanded` dengan `overflow: TextOverflow.ellipsis`.
   - **Label 1 Kata yang Seimbang**: Gunakan kata tunggal yang ringkas dan setara lebarnya pada komponen kontrol kecil—contoh: sakelar basis populasi **`Domisili` | `KTP`** (diletakkan di dalam header Kartu Hero agar tidak pernah bertabrakan dengan nama kelurahan yang panjang), serta badge status **`Kos`**, **`Kontrak`**, **`Rantau`**, **`+ Masuk`**, **`+ Lahir`**, **`− Pindah`**.

---

## 4. Standar Spasi & Geometri (*Spacious Layout Metrics*)

| Elemen Tata Letak | Ukuran (`dp`) | Catatan Implementasi Flutter |
| :--- | :---: | :--- |
| **Margin Horizontal Layar** | `20` – `24 dp` | `EdgeInsets.symmetric(horizontal: 22)` — memberi ruang tepi lega |
| **Jarak Antar-Seksi Vertikal** | `24 dp` | `SizedBox(height: 24)` — memisahkan grup konten tanpa garis ramai |
| **Padding Dalam Kartu Hero** | `22` – `24 dp` | Kartu terasa lapang seperti halaman jurnal |
| **Padding Baris Daftar (`ListTile`)** | `16` horiz × `14` vert | Tinggi baris tetap `72 dp` (`itemExtent: 72.0` untuk `O(1)` scroll) |
| **Radius Kartu Grup & Hero** | `24 dp` | `BorderRadius.circular(24)` dengan border `1.0 dp` `borderHairline` |
| **Radius Kolom Search & Tombol** | `16 dp` / `Stadium` | Kolom search memakai `surfaceSubtle` **tanpa border garis luar** |
| **Bayangan (*Elevation Shadow*)** | `0` (Flat Hairline) | Hanya modal/floating overlay yang memakai shadow lembut `alpha: 0.08` |

### 4.1 Komponen Kontrol & Modal Konsisten
- **`CozyDropdownField`**: Pemilih opsi berbasis *bottom sheet* berpalet C (lengkap dengan kotak pencarian otomatis ketika pilihan ≥ 8 item) yang menggantikan seluruh `DropdownButtonFormField` bawaan Flutter di seluruh aplikasi.
- **100% Overflow Menu Berbasis Bottom Sheet (0 Floating Popup)**: Seluruh tombol titik tiga (`⋯` menggunakan `CozyIconButton`) membuka `CozySheetBody` tanpa `PopupMenuButton` mengambang di seluruh `lib/`.
- **Date & Time Picker Terpadu**: `DatePickerThemeData`, `TimePickerThemeData` (format 24-jam Indonesia), dan `PopupMenuThemeData` di `AppTheme` disesuaikan penuh ke palet **Sand & Warm Ink**.
- **Ikon Aplikasi Resmi**: `assets/icon/app_icon.png` dan ikon adaptif Android (`mipmap-anydpi-v26/ic_launcher.xml` dengan latar `#F8F6F2`) agar selaras dengan kanvas aplikasi.

---

## 5. Panduan Layar demi Layar

1. **Beranda**:
   - Header halaman bersih dengan lebar penuh 100% (`Sub-label Wilayah` + judul `Beranda`, tanpa tombol/toggle di kanan yang berisiko terhimpit nama kelurahan panjang).
   - **1 Kartu Hero Populasi** (memuat sakelar 1-baris ringkas **`Domisili` | `KTP`** di pojok kanan atas kartu, angka utama `36 sp`, pita gender tipis `Teal / Terracotta`, serta 2 metrik bagian bawah kartu: *Kartu Keluarga* & *Mutasi Bulan Ini*).
   - Grup daftar **Akses Cepat** (*Statistik & Rekap Demografi*, *Warga Kos & Kontrak*, *Catat Warga Baru*, serta *Audit Data* yang hanya muncul jika ada data belum lengkap).
2. **Halaman Statistik Lengkap** *(dibuka dari Beranda)*:
   - Tombol `Cetak Rekap` berbentuk pill dan tombol `⋯` di AppBar, deretan chip kategori horizontal yang lega, dan satu kartu putih bersih berisi daftar bar proporsional berjarak `20 dp` antar-baris.
   - Header kartu `KELOMPOK USIA × GENDER` menyediakan tombol pill **`Atur Usia`** untuk membuka `_AgeCategoriesEditorSheet` (`CozySheetBody`) guna mengkustomisasi label, batas umur min/max, tambah/hapus kategori, atau reset ke default.
3. **Tab Warga**:
   - Header judul + jumlah warga terfilter + grup tombol kanan `[Print] [+ Tambah] [⋯]`, di mana tombol `⋯` membuka bottom sheet *Aksi Daftar Warga* (*Pilih Beberapa Warga (Tag Massal)*, *Import Excel*, & *Unduh Template*).
   - Mendukung **Mode Multi-Select** (via tekan-tahan baris atau menu `⋯`): avatar berubah menjadi lingkaran centang bersih, header berubah menjadi `[×] N dipilih [Pilih Semua]`, dan bottom bar tenang menyediakan **`Lepas Tag`** & **`Tambah Tag`**.
   - Search input berlatar `surfaceSubtle` tanpa border kaku, didampingi tombol `Filter`.
   - Deretan pill preset & *Quick Filter* usia horizontal menampilkan **label bersih tanpa rentang tahun** (mis. `Balita`, `Lansia`), diikuti **Kartu Grup Warga 2-Baris** (`72 dp` per baris, avatar inisial bulat lembut, badge hanya untuk `Kos/Kontrak` atau `Merantau`), serta footer *pagination* **`Muat Berikutnya`** bila total > 300 warga.
4. **Tab Keluarga (KK & Buku Mutasi)**:
   - Segmented switch lembut (`Kartu Keluarga` | `Buku Mutasi`).
   - Daftar KK hanya menampilkan **Nama Kepala Keluarga**, `RT/RW · Alamat`, dan pill `N jiwa` di kanan. Tombol `+ Tambah Anggota`, `Pecah KK`, dan `Pindah 1 KK` berada rapi di dalam layar/sheet **Detail KK**.
5. **Tab Pengaturan**:
   - Disusun menjadi 5 bagian tenang berorientasi pengguna: *Tampilan & Identitas Wilayah*, *Modul & Administrasi*, *Keamanan & Backup Data*, *Pembaruan Aplikasi* (repo resmi terkunci, unduh & pasang langsung via `UpdateReleaseSheet`), serta *Tentang & Dukungan Pengembang* (tautan Trakteer & signature editorial *"Lost in quiet places, dreaming of worlds with magic."*).
6. **Bottom Navigation Bar**:
   - Tanpa kotak latar besar di belakang tiap tab—cukup ikon garis halus (`stroke 1.7` saat pasif, `stroke 2.3` berwarna `Terracotta Accent` saat aktif) dengan padding vertikal lega `12 dp`.
   - **Tetap 4 Tab Utama** (`Beranda`, `Warga`, `Keluarga`, `Pengaturan`) meskipun Modul Distribusi SPPT PBB diaktifkan.

---

## 6. Spesifikasi UI Modul Opsional Distribusi SPPT PBB

Seluruh layar dan modal Modul PBB wajib mengikuti aturan Palet C (**Sand & Warm Ink**), komponen standar `CozySheetBody` / `CozyIconButton`, dan disiplin *Single-Line Pill Guard*:

1. **Integrasi di Beranda & Pengaturan (Modular)**:
   - **Beranda**: Bila modul aktif, tampilkan **Kartu Progres Distribusi SPPT PBB** yang ringkas di bawah Kartu Hero Populasi (berisi label `Distribusi SPPT PBB`, pill tahun `2026`, batang progres halus warna `sage` + `ochre`, ringkasan `84 / 120 tersalurkan`, dan ikon panah ke `PbbScreen`).
   - **Pengaturan**: Menyediakan sakelar `SwitchListTile` (*"Modul Distribusi SPPT PBB"*) serta tautan cepat membuka layar PBB.
2. **Layar Utama Distribusi SPPT PBB (`PbbScreen`)**:
   - **AppBar / Header**: Pemilih tahun pajak ringkas (`< 2026 >`) dengan `Single-Line Pill Guard`, tombol `CozyIconButton` (Cetak/Export & Menu Opsi: *Buka Tahun Baru*, *Import Excel*, *Unduh Template*), serta tombol pill `+ Tambah`.
   - **Kartu Ringkasan Progres Tahunan**: Satu kartu putih (`radius 24 dp`) memuat persentase tersalurkan, batang progres bertumpuk, dan 4 angka ringkas 1-baris (`Belum`, `Bagikan`, `Titip`, `Masalah`).
   - **Pencarian, Filter & Mode Tampilan**: Kolom search `surfaceSubtle`, deretan pill filter status 1-baris (*Semua*, *Belum*, *Dibagikan*, *Dititipkan*, *Bermasalah*), dan segmented switch lembut (`Per Penerima` | `Semua NOP`).
   - **Kartu Grup per Penerima**:
     - Ceklis cepat 1-ketuk di kiri untuk menandai seluruh SPPT milik penerima sebagai `Dibagikan` / `Belum`.
     - 2 baris utama tenang: **Nama Penerima** (`15 sp SemiBold`) + `RT/RW · Alamat` (`12.5 sp textMuted`), didampingi pill 1-baris `3/3` (warna `sageSoft` bila tuntas, `ochreSoft` bila parsial) dan tombol WA bulat `sage` bila terhubung nomor telepon.
     - Mengetuk baris membuka daftar lembar NOP milik penerima dengan angka NOP berformat `JetBrains Mono` (`34.02.010.001.001-0001.0`) serta status warna semantik:
       - `Belum`: netral (`surfaceSubtle` / `textMuted`)
       - `Dibagikan`: hijau lembut (`sageSoft` / `sage`)
       - `Dititipkan`: kuning hangat (`ochreSoft` / `ochre`)
       - `Bermasalah`: merah lembut (`danger` alpha 12% / `danger`)
3. **Bottom Sheets PBB (`CozySheetBody` + `CozyDragHandle` + `CozySheetHeader`)**:
   - **Sheet Ubah Status SPPT**: Pilihan 4 status (1-baris), input opsional `Diterima Oleh` (saat `Dititipkan`), dan `Keterangan` (wajib saat `Bermasalah`).
   - **Sheet Pecah NOP (*Split NOP*)**: Menampilkan kartu NOP induk yang akan diarsipkan (`status = dipecah`) diikuti daftar dinamis form NOP anak (minimal 2 NOP) dengan tombol `+ Tambah Bidang` dan konfirmasi atomik.
