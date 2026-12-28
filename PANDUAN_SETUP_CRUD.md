# Panduan Setup CRUD EMBIM (Tugas Evaluasi 3)

Aplikasi ini memakai dua jenis penyimpanan:

| Jenis | Teknologi | Lokasi | Isi |
|---|---|---|---|
| **Internal** | SQLite (`sqflite`) – file `embim_lokal.db` | di perangkat (HP / browser) | sesi login, draf pemesanan, hasil cek ganjil-genap draf, notifikasi pengingat |
| **External** | MySQL `embim_db` lewat REST API Node.js (Express), dipanggil Flutter dengan **Retrofit + Dio** | di laptop/server | pengguna, mobil, area ganjil-genap, metode pembayaran, pemesanan, detail kecocokan, pembayaran, ulasan |

```
Flutter (Retrofit + Dio) ──HTTP/JSON──> API Node.js :3000 ──SQL──> MySQL embim_db
Flutter (sqflite) ──> SQLite embim_lokal.db (di perangkat)
```

---

## 1. Siapkan MySQL (XAMPP)

> **Memakai Laragon?** Ikuti `PANDUAN_LARAGON.md`, lalu lanjut ke langkah 3 di bawah.

1. Buka **XAMPP Control Panel**, lalu Start **MySQL** (Apache tidak wajib, hanya kalau mau pakai phpMyAdmin).
2. Buka `http://localhost/phpmyadmin`, lalu pilih tab **Import**.
3. Pilih file `backend/database/embim_db.sql`, lalu klik **Go**.
   - Hasilnya: database `embim_db` dengan 8 tabel, berisi 13 mobil, 5 area ganjil-genap, dan 9 metode pembayaran.
   - Tabel pengguna dan pemesanan masih kosong; isinya dibuat dari aplikasi.

Kalau lewat terminal: `mysql -u root < backend/database/embim_db.sql`

> Perhatian: file SQL ini **menghapus lalu membuat ulang** `embim_db`. Jangan import ulang kalau datanya mau disimpan.

## 2. Jalankan API (Node.js)

Butuh Node.js versi 18 atau lebih baru.

```bash
cd backend
npm install
copy .env.example .env      # Windows  (Mac/Linux: cp .env.example .env)
npm start
```

- Isi `.env` dengan setting MySQL kamu. Default XAMPP/Laragon: host `127.0.0.1`, user `root`, password kosong.
- Cek semua CRUD API sekaligus (di terminal kedua, saat API jalan): `npm test` → harus `38 lulus, 0 gagal`.
- Kalau berhasil, muncul `API EMBIM berjalan di http://localhost:3000/api`.
- Cek di browser: `http://localhost:3000/api` akan menampilkan `{"pesan":"API EMBIM berjalan dan terhubung ke MySQL."}`.
- Biarkan terminal ini tetap terbuka selama aplikasi dipakai.

## 3. Jalankan Flutter

```bash
flutter pub get
dart run sqflite_common_ffi_web:setup     # hanya perlu sekali, untuk Chrome
flutter analyze
flutter run -d chrome                      # atau pilih emulator / HP
```

Alamat API otomatis menyesuaikan platform (`lib/config/api_config.dart`):

| Menjalankan di | Alamat API | Yang perlu dilakukan |
|---|---|---|
| Chrome | `http://localhost:3000/api` | tidak ada |
| Emulator Android | `http://10.0.2.2:3000/api` | tidak ada |
| HP Android asli | `http://<IP-laptop>:3000/api` | HP dan laptop harus satu WiFi. Cek IP laptop dengan `ipconfig`, lalu isi `ApiConfig.alamatLaptop = '192.168.x.x'` atau jalankan `flutter run --dart-define=API_URL=http://192.168.x.x:3000/api`. Izinkan Node.js di Windows Firewall. |

`AndroidManifest.xml` sudah diberi izin `INTERNET` dan `usesCleartextTraffic="true"`, karena API lokal memakai http, bukan https.

### Prakiraan cuaca tujuan (Open-Meteo)

Di halaman **Destinasi**, tekan **Cek prakiraan cuaca** untuk mencari kota tujuan dan menampilkan kondisi, rentang suhu, serta peluang hujan pada tanggal sewa. Fitur ini memanggil Geocoding API dan Forecast API Open-Meteo langsung dari Flutter; tidak membutuhkan API key dan tidak memerlukan perubahan backend. Prakiraan tersedia hingga 16 hari ke depan. Jika tanggal sewa di luar rentang itu atau layanan tidak dapat dijangkau, booking tetap dapat dilanjutkan.

Data cuaca ditampilkan dengan tautan atribusi **Open-Meteo** di kartu cuaca. Penggunaan layanan gratis Open-Meteo ditujukan untuk penggunaan non-komersial; data memakai lisensi CC BY 4.0. Periksa [ketentuan layanan](https://open-meteo.com/en/terms) dan [lisensi data](https://open-meteo.com/en/licence) sebelum penggunaan.

### (Opsional) Membuat ulang kode Retrofit

`lib/data/remote/embim_api.g.dart` sudah disertakan, jadi langkah ini tidak wajib.

```bash
flutter pub add dev:build_runner dev:retrofit_generator
dart run build_runner build -d
```

---

## 4. Endpoint API

| Method | Endpoint | Fungsi |
|---|---|---|
| POST | `/api/auth/register` | daftar akun (email unik, sandi di-hash bcrypt) |
| POST | `/api/auth/login` | masuk |
| GET / PUT / DELETE | `/api/auth/pengguna/:id` | lihat / ubah profil / hapus akun (beserta pesanannya) |
| GET | `/api/mobil?cari=&bahan_bakar=&transmisi=&kursi=&pelat=&harga_min=&harga_max=` | katalog + filter |
| GET | `/api/mobil/:id` | detail mobil |
| GET | `/api/area` | area ganjil-genap |
| GET | `/api/metode-pembayaran` | metode pembayaran |
| GET | `/api/statistik` | angka di Landing Page |
| GET | `/api/ulasan/terbaru` | testimoni Landing Page |
| POST | `/api/pemesanan` | buat pemesanan + detail kecocokan + pembayaran (1 transaksi) |
| GET | `/api/pemesanan?id_pengguna=` | daftar pesanan milik pengguna yang login |
| GET | `/api/pemesanan/:id` | detail pesanan |
| PUT | `/api/pemesanan/:id` | ubah catatan / batalkan |
| DELETE | `/api/pemesanan/:id` | hapus pesanan yang sudah dibatalkan |
| GET / PUT | `/api/pembayaran/:id` | lihat / ganti metode |
| PUT / DELETE | `/api/pembayaran/:id/bukti` | unggah / hapus bukti pembayaran |
| POST | `/api/ulasan` | beri ulasan (hanya pesanan selesai) |
| GET / PUT / DELETE | `/api/ulasan/:id` | lihat / ubah / hapus ulasan |

## 5. Masalah umum

- **"Tidak bisa terhubung ke server API (…)"**: API belum jalan, atau alamat API salah untuk platform yang dipakai (lihat tabel di bagian 3).
- **"Server tidak bisa terhubung ke MySQL"**: MySQL di XAMPP/Laragon belum Start, atau `.env` salah. Kalau errornya `ECONNREFUSED ::1:3306`, ganti `DB_HOST` menjadi `127.0.0.1`.
- **Chrome error saat membuka database lokal**: jalankan `dart run sqflite_common_ffi_web:setup`, lalu `flutter run -d chrome` lagi.
- **`flutter pub get` gagal karena versi `file_picker`**: jalankan `flutter pub add file_picker` untuk mengambil versi yang cocok dengan Flutter kamu.
