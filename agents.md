# PRODUCT REQUIREMENTS DOCUMENT (PRD)
# APLIKASI USUL ANGGARAN POLINDRA

**Versi:** 1.0  
**Status:** Draft  
**Platform:** Android dan iOS  
**Teknologi Mobile:** Flutter

---

## 1. Pendahuluan

### 1.1 Latar Belakang

Aplikasi Usul Anggaran POLINDRA merupakan aplikasi mobile yang dikembangkan sebagai pendamping aplikasi web Usul Anggaran POLINDRA yang telah tersedia.

Aplikasi ini bertujuan mempermudah pengguna dalam mengakses panduan penggunaan sistem, memantau perkembangan usulan anggaran, serta melaksanakan proses verifikasi melalui perangkat mobile.

Aplikasi mobile tidak dimaksudkan untuk menggantikan aplikasi web. Pengelolaan data utama dan aktivitas administrasi tetap dilakukan melalui aplikasi web, sedangkan aplikasi mobile berfokus pada akses informasi dan proses verifikasi.

### 1.2 Tujuan Produk

Mempermudah proses pemantauan dan verifikasi usulan anggaran melalui perangkat mobile tanpa menggantikan fungsi utama aplikasi web.

### 1.3 Sasaran Produk

- Mempermudah verifikator dalam mengakses antrean usulan anggaran.
- Memungkinkan proses verifikasi dilakukan melalui perangkat mobile.
- Mempermudah Operator Unit dalam memantau status dan riwayat usulan.
- Menyediakan panduan penggunaan sistem melalui fitur Guide Book.
- Memberikan notifikasi ketika terdapat usulan yang membutuhkan tindakan pengguna.

---

## 2. Target Pengguna

Aplikasi memiliki lima role pengguna.

| Role | Hak Akses |
|---|---|
| Operator Unit | Login, melihat Guide Book, memantau status dan riwayat usulan milik unitnya |
| Pimpinan Unit | Login, Guide Book, melihat dan memverifikasi antrean usulan |
| Tim SAKIP | Login, Guide Book, melihat dan memverifikasi antrean usulan |
| Tim SPI | Login, Guide Book, melihat dan memverifikasi antrean usulan |
| KPA/Direktur | Login, Guide Book, melihat dan memverifikasi antrean usulan |

**Catatan:** Admin tidak termasuk pengguna aplikasi mobile. Pengelolaan administrasi dan konten Guide Book tetap dilakukan melalui aplikasi web.

---

## 3. Ruang Lingkup Produk

### 3.1 Fitur Utama

1. Login dan autentikasi pengguna.
2. Guide Book.
3. Daftar antrean verifikasi.
4. Detail usulan anggaran.
5. Persetujuan usulan.
6. Pengembalian usulan dengan catatan.
7. Pemberian feedback.
8. Riwayat verifikasi.
9. Pencarian dan filter usulan.
10. Push notification.
11. Riwayat notifikasi.
12. Profil pengguna.
13. Logout.

### 3.2 Fitur di Luar Ruang Lingkup

Fitur berikut tetap tersedia melalui aplikasi web dan tidak dikembangkan pada aplikasi mobile:

- Pembuatan usulan anggaran.
- Pengubahan data usulan.
- Penghapusan usulan.
- Pengelolaan data master.
- Pengelolaan pagu anggaran dan IKU.
- Manajemen pengguna.
- Pengelolaan administrasi sistem.
- Laporan dan ekspor data.
- Pengelolaan konten Guide Book.

---

## 4. Functional Requirements

### 4.1 Login

Pengguna harus melakukan autentikasi sebelum mengakses fitur utama aplikasi.

**Kebutuhan:**
- Pengguna login menggunakan username/email dan password.
- Kredensial menggunakan akun yang sama dengan aplikasi web.
- Sistem melakukan validasi autentikasi melalui REST API.
- Hak akses ditentukan berdasarkan role pengguna.
- Tidak tersedia login menggunakan biometrik.
- Tidak tersedia fitur registrasi akun pada aplikasi mobile.

**Ketentuan sesi:**
- Sesi tetap aktif sampai pengguna melakukan logout.
- Jika token kedaluwarsa atau dicabut oleh server, pengguna harus login kembali.
- Aplikasi tidak menerapkan batas waktu tidak aktif secara mandiri.

### 4.2 Guide Book

Guide Book merupakan fitur panduan penggunaan sistem yang dapat diakses seluruh pengguna.

**Kebutuhan:**
- Menampilkan daftar kategori panduan.
- Menampilkan artikel berdasarkan kategori.
- Menampilkan detail artikel.
- Konten berupa teks dan gambar.
- Konten diperoleh melalui REST API.
- Konten dikelola Admin melalui aplikasi web.
- Tidak tersedia fitur bookmark atau favorit.

**Alur pengguna:**

Login → Guide Book → Pilih Kategori → Pilih Artikel → Detail Artikel.

### 4.3 Daftar Antrean Verifikasi

Fitur ini digunakan oleh Pimpinan Unit, Tim SAKIP, Tim SPI, dan KPA/Direktur.

**Kebutuhan:**
- Menampilkan usulan yang sedang menunggu verifikasi sesuai tahap dan kewenangan pengguna.
- Pengguna hanya dapat melihat usulan yang berada dalam antrean tahap verifikasinya.
- Data ditampilkan menggunakan Infinite Scroll.
- Pengguna dapat mengurutkan data berdasarkan:
  - Terbaru.
  - Terlama.
- Tersedia pencarian berdasarkan nomor usulan dan nama kegiatan.
- Pencarian menggunakan mekanisme debounce.
- Tersedia filter tahun anggaran, unit kerja, dan status.
- Filter diterapkan secara otomatis.
- Tersedia tombol Reset untuk menghapus filter.

**Ketentuan akses:**

Operator Unit tidak mendapatkan akses ke antrean verifikasi. Operator hanya dapat memantau status dan riwayat usulan milik unitnya.

### 4.4 Detail Usulan

Halaman detail digunakan untuk melihat informasi lengkap usulan sebelum melakukan tindakan verifikasi.

**Informasi umum:**
- Nomor usulan.
- Nama kegiatan.
- Tahun anggaran.
- Unit kerja.
- Informasi pengusul.
- Status usulan.

**Informasi rincian anggaran:**
- Kode akun.
- Subkomponen.
- Rincian belanja.
- Volume.
- Satuan.
- Harga satuan.
- Total biaya.
- Target IKU apabila tersedia.

**Ketentuan tampilan:**
- Informasi umum ditampilkan pada bagian awal.
- Rincian anggaran ditempatkan pada bagian khusus yang dapat dibuka dan ditutup.
- Riwayat verifikasi tersedia pada halaman detail.
- Lampiran tidak ditampilkan dalam aplikasi mobile.

### 4.5 Persetujuan Usulan

Verifikator dapat menyetujui usulan apabila usulan telah memenuhi ketentuan pada tahap verifikasinya.

**Kebutuhan:**
- Tombol Setujui tersedia sesuai kewenangan role.
- Sistem menampilkan dialog konfirmasi sebelum persetujuan dikirim.
- Jika pengguna membatalkan, tindakan tidak diproses.
- Jika pengguna mengonfirmasi, sistem mengirim permintaan persetujuan ke API.
- Status diperbarui berdasarkan respons backend.

### 4.6 Pengembalian Usulan

Verifikator dapat mengembalikan usulan kepada tahap sebelumnya untuk dilakukan perbaikan.

**Kebutuhan:**
- Tombol Kembalikan tersedia sesuai kewenangan role.
- Catatan pengembalian wajib diisi.
- Sistem melakukan validasi agar catatan tidak kosong.
- Sistem menampilkan dialog konfirmasi sebelum tindakan dikirim.
- Jika pengguna membatalkan, tindakan tidak diproses.
- Jika dikonfirmasi, usulan dikembalikan ke tahap sebelumnya.
- Operator Unit melakukan perbaikan melalui aplikasi web.

### 4.7 Feedback

Verifikator dapat memberikan masukan terhadap usulan tanpa mengubah statusnya.

**Kebutuhan:**
- Feedback wajib memiliki catatan.
- Sistem memvalidasi catatan sebelum dikirim.
- Sistem menampilkan dialog konfirmasi.
- Feedback tidak mengubah status usulan.
- Feedback disimpan sebagai bagian dari riwayat atau catatan usulan sesuai dukungan backend.

### 4.8 Riwayat Verifikasi

Riwayat verifikasi menampilkan perjalanan usulan dari tahap awal hingga tahap terakhir.

**Informasi yang ditampilkan:**
- Tahap verifikasi.
- Status.
- Nama pemeriksa.
- Waktu tindakan.
- Catatan atau feedback apabila tersedia.

**Ketentuan:**
- Menggunakan tampilan timeline vertikal.
- Riwayat ditampilkan secara kronologis.
- Riwayat pengembalian dan pengajuan ulang tetap ditampilkan.
- Riwayat yang tersedia mengikuti data dari backend.

### 4.9 Notifikasi

Aplikasi menyediakan push notification untuk menyampaikan informasi yang membutuhkan perhatian pengguna.

**Pemicu notifikasi:**

| Peristiwa | Penerima |
|---|---|
| Usulan baru masuk antrean verifikasi | Verifikator pada tahap terkait |
| Usulan dikembalikan untuk diperbaiki | Operator Unit terkait |

Tidak ada notifikasi untuk tindakan persetujuan maupun pemberian feedback.

**Informasi notifikasi:**
- Nomor usulan.
- Nama kegiatan.
- Unit kerja.
- Jenis notifikasi.

**Ketentuan:**
- Push notification dikirim berdasarkan peristiwa dari backend.
- Ketika notifikasi diketuk, aplikasi langsung membuka halaman Detail Usulan.
- Notifikasi hanya dikirim kepada pengguna yang berhak menerima informasi tersebut.

### 4.10 Halaman Notifikasi

Aplikasi menyediakan halaman khusus untuk melihat riwayat notifikasi.

**Kebutuhan:**
- Menampilkan daftar notifikasi sebelumnya.
- Membedakan notifikasi yang sudah dibaca dan belum dibaca.
- Notifikasi ditandai dibaca ketika pengguna membuka atau mengetuk notifikasi.
- Membuka halaman Notifikasi saja tidak mengubah status baca.
- Ikon notifikasi menggunakan indikator titik apabila terdapat notifikasi yang belum dibaca.
- Tidak menampilkan angka jumlah notifikasi.

### 4.11 Profil Pengguna

Halaman profil digunakan untuk menampilkan informasi akun.

**Informasi:**
- Nama lengkap.
- Username.
- Role.
- Unit kerja.

Fitur pengubahan profil dan perubahan password tidak termasuk ruang lingkup aplikasi mobile.

### 4.12 Logout

**Kebutuhan:**
- Tombol Logout tersedia pada aplikasi.
- Sistem menampilkan dialog konfirmasi sebelum logout.
- Jika dibatalkan, sesi tetap aktif.
- Jika disetujui, sesi pengguna diakhiri.
- Pengguna diarahkan kembali ke halaman Login.

---

## 5. Alur Proses Bisnis

### 5.1 Alur Verifikasi Usulan

Urutan proses verifikasi:

1. Operator Unit mengajukan usulan melalui aplikasi web.
2. Usulan masuk ke antrean Pimpinan Unit.
3. Pimpinan Unit melakukan pemeriksaan.
4. Jika disetujui, usulan diteruskan ke Tim SAKIP.
5. Tim SAKIP melakukan pemeriksaan.
6. Jika disetujui, usulan diteruskan ke Tim SPI.
7. Tim SPI melakukan pemeriksaan.
8. Jika disetujui, usulan diteruskan ke KPA/Direktur.
9. KPA/Direktur melakukan pemeriksaan akhir.
10. Jika disetujui, status usulan menjadi TERVALIDASI.

### 5.2 Alur Pengembalian

Pengembalian usulan dilakukan ke tahap sebelumnya.

| Tahap Pengembalian | Dikembalikan Kepada |
|---|---|
| Pimpinan Unit | Operator Unit |
| Tim SAKIP | Pimpinan Unit |
| Tim SPI | Tim SAKIP |
| KPA/Direktur | Tim SPI |

Setelah usulan dikembalikan, Operator Unit melakukan perbaikan melalui aplikasi web sesuai catatan verifikator.

### 5.3 Alur Feedback

1. Verifikator membuka detail usulan.
2. Verifikator memilih tindakan Feedback.
3. Verifikator mengisi catatan.
4. Sistem memvalidasi catatan.
5. Sistem menampilkan dialog konfirmasi.
6. Verifikator mengonfirmasi pengiriman.
7. Sistem menyimpan feedback tanpa mengubah status usulan.

---

## 6. Non-Functional Requirements

### 6.1 Platform dan Kompatibilitas

- Aplikasi dikembangkan menggunakan Flutter.
- Mendukung Android dan iOS.
- Orientasi aplikasi hanya Portrait.
- Antarmuka responsif terhadap ukuran layar perangkat.
- Tema aplikasi mengikuti pengaturan tema perangkat (Light Mode/Dark Mode).

### 6.2 Konektivitas

- Aplikasi membutuhkan koneksi internet.
- Tidak menyediakan mode offline.
- Data tidak disimpan untuk akses offline.
- Jika koneksi terputus, aplikasi menampilkan informasi gangguan koneksi.
- Pengguna dapat mencoba kembali ketika koneksi tersedia.

### 6.3 Integrasi Sistem

- Aplikasi mobile menggunakan REST API dari backend web yang sudah tersedia.
- Database tetap menggunakan database sistem web.
- Aplikasi mobile tidak mengakses database secara langsung.
- Autentikasi menggunakan mekanisme backend yang sudah tersedia.
- Hak akses mengikuti role dan kewenangan yang ditentukan backend.
- Kontrak endpoint, format respons, dan mekanisme token harus diverifikasi sebelum implementasi.

### 6.4 Keamanan

- Komunikasi API menggunakan HTTPS.
- Kredensial pengguna tidak disimpan dalam bentuk teks biasa.
- Token autentikasi disimpan menggunakan penyimpanan lokal yang aman.
- Setiap permintaan API harus mengikuti mekanisme autentikasi backend.
- Hak akses tindakan verifikasi divalidasi di backend.
- Pengguna tidak boleh dapat menyetujui atau mengembalikan usulan di luar kewenangannya.
- Data sensitif tidak ditampilkan kepada role yang tidak berwenang.

### 6.5 Penanganan Error

Jika API mengalami gangguan atau server tidak merespons:
- Aplikasi menampilkan pesan error sederhana.
- Tersedia tombol Coba Lagi.
- Input yang belum dikirim dipertahankan selama memungkinkan.
- Aplikasi tidak menampilkan pesan error teknis yang sulit dipahami pengguna.

### 6.6 Performa

- Daftar usulan menggunakan Infinite Scroll.
- Pencarian menggunakan debounce untuk mengurangi request berulang.
- Data ditampilkan secara bertahap.
- Proses pemuatan data menampilkan indikator loading.
- Kegagalan pemuatan data harus dapat dicoba kembali.

---

## 7. User Interface dan User Experience

### 7.1 Identitas Visual

Desain aplikasi mobile mempertahankan identitas visual dari desain aplikasi web sebelumnya.

Palet warna utama:

| Elemen | Warna |
|---|---|
| Primary | #2563EB |
| Secondary | #06B6D4 |
| Background | #F8FAFC |
| Surface | #FFFFFF |
| Primary Text | #1E293B |
| Secondary Text | #64748B |
| Border | #E2E8F0 |

Tipografi menggunakan Inter, Plus Jakarta Sans, atau system font yang sesuai.

### 7.2 Navigasi

Navigasi utama menyediakan akses ke:
- Guide Book.
- Verifikasi.
- Notifikasi.
- Profil pengguna.
- Logout.

Menu dan data yang ditampilkan menyesuaikan role pengguna.

### 7.3 Tampilan Sistem

Aplikasi menyediakan kondisi antarmuka:
- Loading State.
- Empty State.
- Error State.
- Connection Lost State.
- Confirmation Dialog.
- Success Feedback.

### 7.4 Splash Screen

Tidak menggunakan Splash Screen khusus yang dibuat sebagai halaman aplikasi. Aplikasi langsung menampilkan halaman Login atau halaman utama berdasarkan status sesi.

---

## 8. Kriteria Penerimaan Produk

Aplikasi dinyatakan memenuhi kebutuhan apabila:

1. Pengguna dapat login menggunakan akun aplikasi web.
2. Pengguna mendapatkan akses sesuai role.
3. Operator Unit hanya dapat memantau usulan milik unitnya.
4. Verifikator dapat melihat antrean pada tahap kewenangannya.
5. Pengguna dapat membaca Guide Book berdasarkan kategori.
6. Verifikator dapat melihat detail dan rincian anggaran usulan.
7. Verifikator dapat menyetujui usulan melalui aplikasi.
8. Verifikator dapat mengembalikan usulan dengan catatan wajib.
9. Verifikator dapat memberikan feedback tanpa mengubah status.
10. Riwayat verifikasi dapat ditampilkan secara kronologis.
11. Pengguna menerima notifikasi sesuai peristiwa yang ditentukan.
12. Pengguna dapat melihat riwayat notifikasi.
13. Pencarian, filter, dan pengurutan dapat digunakan.
14. Profil pengguna dapat ditampilkan.
15. Logout mengakhiri sesi setelah konfirmasi.
16. Aplikasi menangani gangguan koneksi dan kegagalan API.
17. Aplikasi dapat digunakan pada Android dan iOS dalam orientasi Portrait.

---

## 9. Asumsi dan Hal yang Perlu Diverifikasi

Beberapa hal berikut belum boleh dianggap sebagai kemampuan backend sebelum dilakukan pemeriksaan teknis.

1. Ketersediaan endpoint login dan validasi token.
2. Ketersediaan endpoint daftar usulan berdasarkan role dan tahap verifikasi.
3. Ketersediaan endpoint detail usulan dan rincian anggaran.
4. Ketersediaan endpoint persetujuan, pengembalian, dan feedback.
5. Ketersediaan endpoint riwayat verifikasi.
6. Ketersediaan endpoint kategori dan artikel Guide Book.
7. Ketersediaan mekanisme push notification.
8. Ketersediaan endpoint riwayat notifikasi dan status baca.
9. Ketersediaan endpoint profil pengguna.
10. Dukungan pagination atau mekanisme pemuatan data bertahap.
11. Mekanisme pengelolaan token kedaluwarsa dan token yang dicabut.
12. Mekanisme pembaruan status setelah tindakan verifikasi.

Jika endpoint belum tersedia, penyesuaian dilakukan pada backend yang sudah ada tanpa mengubah ruang lingkup produk secara sembarangan.

---

## 10. Batasan dan Ketergantungan

- Aplikasi bergantung pada ketersediaan backend dan REST API sistem web.
- Ketersediaan data mengikuti sistem web.
- Proses pembuatan dan pengubahan usulan tetap dilakukan melalui web.
- Keberhasilan push notification bergantung pada dukungan backend dan layanan notifikasi perangkat.
- Implementasi teknis harus menyesuaikan kontrak API yang sebenarnya.
- Perubahan aturan verifikasi pada backend dapat memengaruhi alur aplikasi mobile.

---

## 11. Kesimpulan

Aplikasi Usul Anggaran POLINDRA merupakan aplikasi mobile pendamping sistem web yang berfokus pada pemantauan usulan, akses panduan penggunaan, dan proses verifikasi anggaran.

Dengan menggunakan Flutter dan mengintegrasikan REST API yang telah tersedia, aplikasi diharapkan mampu memberikan kemudahan akses bagi Operator Unit, Pimpinan Unit, Tim SAKIP, Tim SPI, serta KPA/Direktur tanpa menduplikasi fungsi administrasi utama yang sudah tersedia pada aplikasi web.