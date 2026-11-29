# Mobile Usul Anggaran

Aplikasi Flutter membaca Guide Book dari REST API backend Usul Anggaran.

## Struktur fitur

```text
lib/
  core/config/                 Konfigurasi API
  features/auth/
    data/                      Login, pemulihan sesi, dan logout
    models/                    Model akun backend
    presentation/              Form login
  features/guidebook/
    data/                      Client REST API
    models/                    Model respons backend
    presentation/
      screens/                 Daftar dan detail panduan
      widgets/                 Komponen gambar panduan
  features/verification/
    data/                      Client antrean, detail, dan keputusan verifikasi
    presentation/screens/      Antrean dan progres verifikasi
  main.dart                    Konfigurasi aplikasi dan tema
test/
  guidebook_api_test.dart      Pengujian kontrak HTTP
  widget_test.dart             Pengujian tampilan dan interaksi
```

## Menjalankan aplikasi

Jalankan backend terlebih dahulu. Secara default aplikasi memakai:

- Android Emulator: `http://10.0.2.2:5000`
- iOS Simulator, web, dan desktop: `http://localhost:5000`

Untuk memakai host atau server HTTPS lain:

```powershell
flutter run --dart-define=API_BASE_URL=https://alamat-api-anda
```

Untuk perangkat Android fisik saat development, gunakan alamat IP LAN komputer yang menjalankan backend, misalnya `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:5000` (ganti dengan IP komputer Anda). Backend sudah listen pada `0.0.0.0`; pastikan firewall mengizinkan port 5000 dan ponsel berada pada jaringan yang dapat menjangkau komputer. Build debug mengizinkan HTTP agar alamat LAN dapat dipakai, sedangkan build release tetap mengikuti konfigurasi HTTPS.

## API yang dipakai

- `POST /login` — autentikasi email/password dan menerima access token.
- `GET /me` — validasi token dan pemulihan profil operator.
- `DELETE /logout` — mengakhiri sesi backend.
- `GET /guidebooks` — daftar panduan.
- `GET /guidebooks/:id` — detail panduan.
- `GET /dashboard/unit` — ringkasan dan lima pengajuan terbaru untuk dashboard Operator/Pimpinan Unit.
- `GET /pengajuans` dan `GET /pengajuans/:id` — antrean sesuai kewenangan role dan detail usulan.
- `PATCH /pengajuans/:id/verify` — keputusan setujui atau kembalikan dengan catatan.
- `GET /uploads/guidebook/:filename` — gambar panduan.

Mobile memakai data akun dari tabel `operator` backend (email, nama_operator,
role, dan kode_unit_kerja). Access token disimpan di penyimpanan aman perangkat
dan dikirim sebagai `Authorization: Bearer <token>` untuk memulihkan sesi serta
logout. Token yang ditolak backend akan dihapus dan pengguna diminta login lagi.

Endpoint guidebook memerlukan bearer token dari login. Backend membatasi daftar sesuai kategori role akun (operator, pimpinan_unit, tim_sakip, spi, atau kpa); superadmin dapat melihat semua kategori. Mobile menampilkan kategori akun pada halaman panduan dan label kategori per artikel untuk superadmin. Pengelolaan konten tetap dilakukan melalui aplikasi web. Backend mengirim gambar sebagai array path dan belum menyediakan field konten; aplikasi menampilkan gambar pertama dan judul.

Role `operator` melihat dashboard unit dengan progres tahap verifikasi serta modul Guide Book yang dimuat dari daftar panduan kategori Operator. Role `pimpinan_unit`, `tim_sakip`, `spi`, dan `kpa` mendapat tab verifikasi dan guide book khusus kategorinya; antrean menampilkan rincian anggaran dan catatan revisi, tetapi tidak menampilkan tahapan atau posisi alur. Keputusan hanya dapat dilakukan saat pengajuan berada pada tahap aktif role; pengembalian wajib disertai catatan. Backend membatasi visibilitas dan hak keputusan. `superadmin` tetap diarahkan ke guide book.

## Validasi

```powershell
flutter analyze
flutter test
```
