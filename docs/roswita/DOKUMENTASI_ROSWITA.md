# Dokumentasi Tugas Roswita — Project SIGAP

**Aplikasi:** SIGAP (Sistem Informasi Gempa dan Aksi Pencegahan)  
**Repository:** https://github.com/enzyariantini/UAS_MOBILE_SIGAP  
**Branch:** `roswita/admin-panel-improvements`

Dokumentasi ini menjelaskan seluruh bagian yang menjadi tanggung jawab Roswita pada Panel Admin SIGAP, termasuk hasil pengujian fitur yang sudah dibuat oleh anggota kelompok lain.

> **Catatan Jujur mengenai Screenshot & Lingkungan Pengujian:**  
> Pada lingkungan pengerjaan saat ini tidak tersedia perangkat fisik/emulator Android yang terhubung untuk menjalankan aplikasi secara visual dan mengambil tangkapan layar (*screenshot*) langsung. Seluruh verifikasi antarmuka dan alur dilakukan menggunakan pengujian otomatis `flutter test` (widget test) dan analisis statis `flutter analyze`. **Tidak ada screenshot palsu yang disertakan** — screenshot nyata dapat ditambahkan setelah aplikasi dijalankan di emulator atau perangkat fisik.

---

## A. Dokumentasi Admin Dashboard

### 1. Tujuan Halaman
Halaman **Admin Dashboard** (`lib/features/admin/screens/admin_dashboard_screen.dart`) merupakan pusat navigasi dan ringkasan data bagi administrator SIGAP untuk mengelola informasi gempa, memverifikasi laporan pengguna, mengelola lokasi evakuasi, serta mengakses profil admin.

### 2. Tampilan Dashboard
Dashboard mempertahankan identitas visual aplikasi SIGAP (`AppTheme.primaryRed`, `AppTheme.white`, `AppTheme.lightGrey`, dan `AppTheme.darkGrey`) dengan struktur sebagai berikut:
- **AppBar:** Menampilkan judul sesuai tab yang sedang aktif (`Dashboard Admin`, `Verifikasi Laporan`, `Kelola Evakuasi`, atau `Profil Admin`), tanpa tombol kembali otomatis (`automaticallyImplyLeading: false`), serta tombol ikon keluar (`Keluar Admin`) yang memunculkan dialog konfirmasi.
- **Ringkasan Data Real-Time (Tab Dashboard Admin):** Tiga kartu statistik ringkas yang terhubung langsung ke provider:
  - **Data Gempa** (`EarthquakeProvider`) — jumlah data informasi gempa aktif.
  - **Menunggu** (`ReportProvider`) — jumlah laporan berstatus `Menunggu Verifikasi` beserta total laporan masuk.
  - **Evakuasi** (`EvacuationProvider`) — jumlah lokasi evakuasi terdaftar.
- **Navigasi Cepat (Quick Menu Chips):** Pintasan menuju **Verifikasi Laporan**, **Lokasi Evakuasi**, dan **Lihat Profil**.
- **Konten Kelola Informasi Gempa:** Di bawah ringkasan, admin langsung dapat melihat dan mengelola daftar informasi gempa (`AdminEarthquakeScreen`).
- **Bottom Navigation Bar:** Navigasi utama 4 tab dengan ikon aktif/nonaktif dan *badge* indikator jumlah laporan `Menunggu Verifikasi` pada tab **Verifikasi**.
- **Penanganan Tombol Back:** Menggunakan `PopScope` sehingga jika admin menekan tombol kembali sistem saat berada di tab selain tab pertama, aplikasi kembali ke tab **Dashboard Admin**.

### 3. Menu yang Tersedia
Seluruh menu mengarah ke halaman/fitur yang benar-benar ada di project:
1. **Kelola Gempa** (`AdminEarthquakeScreen`) — Melihat, menambah, mengedit, membuka detail, dan menghapus data informasi gempa simulasi.
2. **Verifikasi** (`AdminReportVerificationScreen`) — Melihat daftar laporan pengguna, memfilter berdasarkan status, membuka detail, dan memperbarui status laporan.
3. **Kelola Evakuasi** (`AdminEvacuationScreen`) — Melihat daftar, membuka detail (`EvacuationDetailScreen`), menambah, mengedit, dan menghapus lokasi evakuasi.
4. **Profil Admin** (`AdminProfileScreen`) — Menampilkan informasi akun admin, ringkasan data yang dikelola, dan tombol logout dengan dialog konfirmasi.

### 4. Cara Admin Berpindah ke Fitur Lain
- Ketuk salah satu **tab di Bottom Navigation Bar** (`Kelola Gempa`, `Verifikasi`, `Kelola Evakuasi`, `Profil Admin`).
- Pada tab **Dashboard Admin**, admin juga dapat mengetuk **kartu ringkasan statistik** atau **tombol pintasan cepat** (`Verifikasi Laporan`, `Lokasi Evakuasi`, `Lihat Profil`).
- Akses ke Admin Dashboard hanya diberikan melalui proses login admin di `LoginScreen` atau `AdminLoginScreen` dengan memeriksa email dan password admin (`AdminLoginScreen.adminEmail` & `AdminLoginScreen.adminPassword`).

---

## B. Dokumentasi Admin Profile

### 1. Informasi Akun yang Ditampilkan
Halaman **Profil Admin** (`lib/features/admin/screens/admin_profile_screen.dart`) menampilkan data berdasarkan autentikasi dan provider yang sudah ada di project (tanpa identitas palsu):
- **Header Akun:** Ikon administrator, nama tampilan (`Admin SIGAP` atau `adminName` jika disediakan oleh autentikasi di masa depan), email admin yang diteruskan dari proses login (`adminEmail`), serta lencana peran `Administrator`.
- **Informasi Akun Admin:**
  - Peran Akun (`Administrator SIGAP`).
  - Email Akun (sesuai email login aktual).
  - Status Autentikasi & Data (`Mode Simulasi (memori lokal)`).
- **Ringkasan Data Dikelola:** Menampilkan data aktual dari `EarthquakeProvider`, `ReportProvider`, dan `EvacuationProvider` (ditampilkan hanya jika provider tersedia).

### 2. Cara Membuka Halaman Profil
1. Masuk sebagai admin melalui `LoginScreen` atau `AdminLoginScreen`.
2. Dari Admin Dashboard, pilih tab **Profil Admin** pada *Bottom Navigation Bar*, atau ketuk pintasan **Lihat Profil** di tab **Dashboard Admin**.

### 3. Cara Melakukan Logout
1. Tekan tombol **KELUAR ADMIN** di halaman **Profil Admin**, atau ikon **Keluar Admin** pada pojok kanan atas *AppBar*.
2. Dialog **Konfirmasi Keluar** akan muncul dengan pesan *"Apakah Anda yakin ingin keluar dari Panel Admin SIGAP?"*.
3. Pilih **BATAL** jika ingin tetap berada di halaman admin.
4. Pilih **YA, KELUAR** untuk keluar. Aplikasi akan menjalankan `Navigator.pushAndRemoveUntil` menuju `LoginScreen` dan menghapus seluruh riwayat navigasi sebelumnya (`(route) => false`) sehingga admin tidak dapat kembali ke halaman admin menggunakan tombol *back*.

> **Catatan Backend Auth:** Saat ini project SIGAP belum memiliki backend autentikasi atau penyimpanan session token. Mekanisme login dan logout menggunakan autentikasi simulasi dan pembersihan *navigation stack*.

---

## C. Dokumentasi Manajemen Lokasi Evakuasi

Fitur ini dibuat oleh **Enzy** dan diuji oleh **Roswita** (`lib/features/evacuation/`).

### 1. Cara Melihat Daftar Lokasi
1. Buka tab **Kelola Evakuasi** pada Admin Dashboard (atau ketuk kartu **Evakuasi** / pintasan **Lokasi Evakuasi**).
2. Jika belum ada data, aplikasi menampilkan *empty state* **Belum Ada Lokasi Evakuasi**.
3. Jika sudah ada data, setiap lokasi tampil sebagai kartu yang berisi nama, alamat, kapasitas, fasilitas, koordinat, dan deskripsi, beserta tombol **EDIT** dan **HAPUS**.

### 2. Cara Melihat Detail Lokasi
1. Pada daftar lokasi evakuasi (baik di halaman admin maupun pengguna), ketuk kartu lokasi yang ingin dilihat.
2. Aplikasi membuka `EvacuationDetailScreen` yang menampilkan nama, alamat, kapasitas, fasilitas, latitude, longitude, deskripsi, dan tombol **LIHAT LOKASI DI GOOGLE MAPS** (menolak koordinat simulasi `0, 0`).
3. Tekan tombol kembali pada *AppBar* untuk kembali ke daftar lokasi.

> **Perbaikan Integrasi dari Hasil Audit Roswita:** Sebelumnya kartu pada `AdminEvacuationScreen` belum dapat diketuk untuk membuka halaman detail. Roswita menambahkan `InkWell` dan ikon panah (`chevron_right`) pada `_EvacuationAdminCard` agar admin dapat langsung membuka `EvacuationDetailScreen` sesuai data yang dipilih.

### 3. Cara Menambahkan Lokasi
1. Tekan tombol **TAMBAH LOKASI EVAKUASI**.
2. Isi seluruh field wajib:
   - Nama Lokasi Evakuasi
   - Alamat Lengkap
   - Deskripsi Lokasi
   - Fasilitas
   - Kapasitas Pengungsi (harus berupa angka bulat lebih dari `0`)
   - Latitude (angka antara `-90` sampai `90`)
   - Longitude (angka antara `-180` sampai `180`)
3. Jika ada field kosong atau nilai tidak valid, pesan validasi tampil dan data tidak disimpan.
4. Tekan **SIMPAN LOKASI**. Data ditambahkan melalui `EvacuationProvider.addLocation(...)`, menampilkan *SnackBar*, dan daftar langsung diperbarui.

### 4. Cara Mengedit Lokasi
1. Pada kartu lokasi yang ingin diubah, tekan tombol **EDIT**.
2. Form **Edit Lokasi Evakuasi** otomatis menampilkan data lokasi sebelumnya.
3. Ubah field yang diperlukan lalu tekan **SIMPAN PERUBAHAN**.
4. Data diperbarui melalui `EvacuationProvider.updateLocation(...)` dengan mempertahankan `id` lokasi, menampilkan *SnackBar*, dan menampilkan data terbaru pada daftar.

### 5. Cara Menghapus Lokasi
1. Pada kartu lokasi yang ingin dihapus, tekan tombol **HAPUS**.
2. Dialog konfirmasi **Hapus Lokasi Evakuasi** akan muncul.
3. Tekan **BATAL** untuk membatalkan (data tidak berubah).
4. Tekan **YA, HAPUS** untuk menghapus lokasi melalui `EvacuationProvider.deleteLocation(id)`. Daftar langsung diperbarui dan *SnackBar* konfirmasi ditampilkan.

### 6. Hasil Audit & Temuan Tambahan
- **Status Backend:** `EvacuationRepository` masih menyimpan data secara *in-memory* (sinkron), sehingga belum ada state *loading* asinkron atau penanganan *error* jaringan dari API/database.
- **Catatan Validasi Koordinat:** Saat field Latitude/Longitude kosong, validator menampilkan pesan rentang (`Latitude harus antara -90 sampai 90`) alih-alih pesan khusus *"wajib diisi"*. Validasi tetap berhasil menolak input kosong.

---

## D. Dokumentasi Verifikasi Laporan Gempa

Fitur ini dibuat oleh **Enzy** dan diuji oleh **Roswita** (`lib/features/admin/screens/admin_report_verification_screen.dart`).

### 1. Cara Melihat Laporan Masuk
1. Buka tab **Verifikasi** pada Admin Dashboard (atau ketuk kartu **Menunggu** / pintasan **Verifikasi Laporan**).
2. Bagian atas menampilkan ringkasan **Total Laporan Pengguna** dan jumlah laporan berstatus **Menunggu**.
3. Gunakan *filter chip* status: `Semua`, `Menunggu Verifikasi`, `Diproses`, `Selesai`, atau `Ditolak`.
4. Jika tidak ada laporan (baik secara keseluruhan maupun pada filter tertentu), aplikasi menampilkan *empty state* yang informatif.

### 2. Cara Membuka Detail Laporan
1. Ketuk salah satu kartu laporan pada daftar.
2. Dialog **Detail Laporan** tampil dengan informasi:
   - Nama Pelapor
   - Lokasi
   - Tanggal dan Waktu
   - Kondisi
   - Deskripsi
   - Status Laporan (dalam bentuk `Chip` berwarna)
3. Tekan **TUTUP** untuk menutup dialog dan kembali ke daftar.

### 3. Cara Mengubah Status Laporan
1. Buka dialog **Detail Laporan** pada laporan yang ingin diverifikasi.
2. Pilih salah satu tombol tindakan status yang tersedia (hanya tampil untuk status selain status laporan saat ini):
   - **PROSES** → mengubah status menjadi `Diproses`
   - **SELESAI** → mengubah status menjadi `Selesai`
   - **TOLAK** → mengubah status menjadi `Ditolak`
3. Perubahan status dijalankan melalui `ReportProvider.updateReportStatus(id: ..., status: ...)`.

### 4. Cara Memastikan Perubahan Status Berhasil
1. Setelah menekan tombol perubahan status, dialog tertutup otomatis.
2. *SnackBar* berwarna hijau tampil dengan pesan `Status laporan berhasil diubah menjadi <status>` (atau merah `Laporan tidak ditemukan` jika ID gagal ditemukan).
3. Jumlah laporan **Menunggu**, *badge* pada *Bottom Navigation Bar*, daftar laporan sesuai filter aktif, dan warna `Chip` status langsung diperbarui mengikuti state `ReportProvider`.

### 5. Hasil Audit & Temuan Tambahan
- **Status Backend:** `ReportRepository` masih menyimpan data secara *in-memory* (sinkron), sehingga perubahan status memperbarui state global provider selama aplikasi berjalan, namun belum tersimpan ke database online/backend.
- **Aturan Transisi Status:** Sesuai implementasi Enzy, status yang tersedia adalah `Menunggu Verifikasi`, `Diproses`, `Selesai`, dan `Ditolak`. Tidak ada status baru yang ditambahkan.
- **Error Handling:** Kasus ID laporan tidak ditemukan ditangani dengan mengembalikan `false` dan menampilkan *SnackBar* merah.

---

## E. Status Pengujian Otomatis

File pengujian yang dijalankan:
- `test/admin_roswita_test.dart` (baru — menguji Admin Dashboard, Admin Profile & Logout, Manajemen Lokasi Evakuasi, dan Verifikasi Laporan Gempa).
- `test/admin_earthquake_test.dart` (disesuaikan pada 2 langkah konfirmasi logout agar selaras dengan dialog `Konfirmasi Keluar` -> `YA, KELUAR`).

Hasil verifikasi:
- `flutter pub get`: Berhasil (`exit code 0`).
- `dart format` (pada file yang diubah/dibuat oleh Roswita): Berhasil tanpa masalah formatting.
- `flutter analyze`: Berhasil (`No issues found!`).
- `flutter test`: Seluruh pengujian lulus (`53/53` test passed — 46 test yang sudah ada + 7 test baru pada `test/admin_roswita_test.dart`).

Catatan temuan lain di luar cakupan tugas Roswita:
- Pada `lib/features/auth/screens/login_screen.dart` baris 221 (`Row` berisi teks *"Belum punya akun?"* dan tombol *"Daftar"*), ditemukan *RenderFlex overflow* sebesar `1.1 pixels` pada lebar layar `<= 412` saat dijalankan menggunakan font uji Roboto default. File ini tidak diubah untuk menjaga perubahan tetap terfokus pada ruang lingkup tugas Roswita.
- Backend autentikasi, session token, serta penyimpanan persisten/API untuk laporan pengguna dan lokasi evakuasi belum tersedia di repository (seluruhnya masih menggunakan penyimpanan simulasi di memori lokal).
