# Panduan Implementasi Open-Meteo di EMBIM

Dokumen ini menjelaskan dengan bahasa sederhana bagaimana fitur prakiraan cuaca tujuan bekerja di aplikasi Flutter EMBIM, bagian kode yang terlibat, cara menjalankannya, dan cara mencoba skenario normal maupun gagal.

## 1. Gambaran singkat

Open-Meteo adalah layanan API cuaca. Aplikasi meminta data cuaca melalui internet, lalu Open-Meteo mengirimkan jawaban dalam bentuk JSON. Flutter mengubah JSON itu menjadi informasi yang dapat dibaca, seperti “Hujan”, “24°–31°C”, dan “Peluang hujan maks. 60%”.

Alur fitur EMBIM:

```text
Pengguna mengisi kota tujuan dan tanggal sewa
       ↓
Menekan "Cek prakiraan cuaca"
       ↓
Flutter mengirim nama kota ke Open-Meteo Geocoding API
       ↓
Open-Meteo mengembalikan pilihan lokasi dan koordinat
       ↓
Flutter mengirim latitude + longitude ke Forecast API
       ↓
Open-Meteo mengembalikan prakiraan harian sebagai JSON
       ↓
Flutter memilih data di antara tanggal ambil dan tanggal kembali
       ↓
Kartu cuaca menampilkan hasil di halaman Destinasi
```

Fitur ini berjalan terpisah dari backend EMBIM (Node.js/MySQL). Tidak perlu membuat endpoint baru di backend, mengubah database, atau mendaftar untuk API key. Untuk bisa memperoleh data, perangkat tetap memerlukan koneksi internet.

## 2. API yang dipakai

### A. Geocoding API: nama kota menjadi koordinat

Open-Meteo membutuhkan koordinat geografis, bukan hanya teks “Jakarta Pusat”. Geocoding API mencari lokasi berdasarkan nama, kemudian mengembalikan antara lain nama lokasi, negara, wilayah administratif, latitude, dan longitude.

Alamat layanan:

```text
https://geocoding-api.open-meteo.com/v1/search
```

Contoh URL untuk pengujian manual:

```text
https://geocoding-api.open-meteo.com/v1/search?name=Jakarta%20Pusat&count=5&language=id&format=json&countryCode=ID
```

Arti parameter:

| Parameter | Arti |
|---|---|
| `name` | Nama tujuan yang diketik pengguna |
| `count=5` | Minta maksimal lima hasil agar bisa memilih jika nama kota ambigu |
| `language=id` | Minta nama lokasi dalam Bahasa Indonesia jika tersedia |
| `format=json` | Minta jawaban dalam JSON |
| `countryCode=ID` | Batasi hasil ke Indonesia |

Bentuk jawaban umumnya seperti ini (nilai dapat berbeda):

```json
{
  "results": [
    {
      "name": "Jakarta Pusat",
      "latitude": -6.18,
      "longitude": 106.82,
      "country": "Indonesia",
      "admin1": "Jakarta"
    }
  ]
}
```

Nama kota bisa memiliki lebih dari satu hasil. Karena itu, aplikasi menampilkan dialog **Pilih kota tujuan** jika hasil pencarian lebih dari satu. Pengguna memilih lokasi yang sesuai berdasarkan nama wilayah dan negara. Jika tidak ada hasil, aplikasi memberi tahu bahwa kota tidak ditemukan.

### B. Forecast API: koordinat menjadi prakiraan

Setelah lokasi dipilih, Flutter mengirim koordinat tersebut ke Forecast API.

Alamat layanan:

```text
https://api.open-meteo.com/v1/forecast
```

Contoh URL yang dapat diuji di browser (koordinat ini hanya contoh Jakarta):

```text
https://api.open-meteo.com/v1/forecast?latitude=-6.18&longitude=106.82&daily=weather_code,temperature_2m_min,temperature_2m_max,precipitation_probability_max&timezone=auto&forecast_days=16
```

Parameter yang diminta aplikasi:

| Parameter | Arti |
|---|---|
| `latitude`, `longitude` | Koordinat yang diperoleh dari Geocoding API |
| `daily` | Data harian yang dibutuhkan: kode cuaca, suhu minimum/maksimum, peluang hujan maksimum |
| `timezone=auto` | Gunakan zona waktu lokal lokasi yang diminta |
| `forecast_days=16` | Minta prakiraan hingga 16 hari |

Bentuk bagian penting jawaban:

```json
{
  "daily": {
    "time": ["2026-12-28", "2026-12-29"],
    "weather_code": [3, 61],
    "temperature_2m_min": [24.1, 24.5],
    "temperature_2m_max": [31.2, 30.8],
    "precipitation_probability_max": [10, 60]
  }
}
```

Setiap daftar di `daily` berpasangan berdasarkan urutan indeks. Contohnya, data dengan indeks `0` pada semua daftar adalah prakiraan untuk tanggal `2026-12-28`. Data contoh di atas hanya untuk menjelaskan struktur respons, bukan prediksi cuaca saat ini.

`weather_code` menggunakan kode standar WMO. Aplikasi menerjemahkan kode yang umum menjadi teks Bahasa Indonesia, misalnya kode `0` menjadi “Cerah”, kelompok kode `61–67` menjadi “Hujan”, dan kode `95–99` menjadi “Badai petir”. Kode yang belum dikenal ditampilkan sebagai “Kondisi tidak diketahui”.

## 3. Bagian kode dalam project

| Berkas | Tanggung jawab |
|---|---|
| `lib/services/open_meteo_service.dart` | Mengirim HTTP request dengan Dio ke Geocoding API dan Forecast API, membaca respons JSON, dan memberi pesan error layanan |
| `lib/models/cuaca.dart` | Menyimpan model lokasi (`LokasiCuaca`), cuaca harian (`CuacaHarian`), menerjemahkan kode cuaca, dan mendefinisikan error Open-Meteo |
| `lib/atur_perjalanan.dart` | Memanggil service, meminta pengguna memilih lokasi bila hasil ambigu, memfilter data berdasarkan tanggal sewa, dan menampilkan kartu cuaca |
| `pubspec.yaml` | Mencantumkan dependency `url_launcher` untuk membuka tautan atribusi Open-Meteo |

Service menggunakan package **Dio** yang sudah digunakan project. `url_launcher` hanya dipakai untuk membuat atribusi pada kartu cuaca dapat dibuka. Retrofit dan `lib/data/remote/embim_api.dart` tetap khusus untuk API backend EMBIM; pemanggilan Open-Meteo sengaja tidak dimasukkan ke sana agar alamat dan tanggung jawab kedua API tidak tercampur.

## 4. Cara kerja di aplikasi, langkah demi langkah

1. Buka halaman **Destinasi** / `AturPerjalananPage`.
2. Pastikan kota tujuan dan tanggal sewa sudah sesuai. Draf perjalanan disimpan lokal menggunakan SQLite.
3. Tekan tombol **Cek prakiraan cuaca** pada kartu **Cuaca di kota tujuan**.
4. Aplikasi mengirim nama tujuan yang sudah tersimpan di draf ke Geocoding API. Selama permintaan, tombol menampilkan indikator loading.
5. Jika API memberikan lebih dari satu lokasi, pilih kota/wilayah yang benar di dialog. Jika hanya satu hasil, aplikasi memilihnya otomatis.
6. Aplikasi mengambil prakiraan harian untuk koordinat kota tersebut.
7. Aplikasi mempertahankan baris prakiraan yang tanggalnya berada di antara tanggal ambil dan tanggal kembali, termasuk kedua tanggal tersebut.
8. Kartu menampilkan satu baris per hari: tanggal, kondisi, suhu minimum–maksimum, dan peluang hujan maksimum jika API menyediakannya.
9. Jika pengguna mengubah kota tujuan atau rentang tanggal lalu menyimpannya, prakiraan lama dihapus. Tekan tombol cek lagi untuk mengambil data yang cocok dengan pilihan baru.
10. Tautan **Data cuaca: Open-Meteo** membuka situs penyedia data.

Meminta prakiraan dilakukan hanya saat tombol ditekan, bukan setiap kali pengguna mengetik. Ini menghindari request berulang dan membuat alurnya lebih mudah dipahami.

## 5. Menjalankan aplikasi

### Persiapan pertama kali

Buka terminal di root folder project `embim_apps`, lalu jalankan:

```powershell
flutter pub get
```

Perintah tersebut mengambil dependency yang sudah tercatat di `pubspec.yaml` dan `pubspec.lock`. Tidak ada konfigurasi API key yang perlu dibuat.

### Jalankan di Chrome

Jika fitur SQLite untuk Web belum disiapkan di komputer ini, jalankan langkah setup web satu kali sesuai panduan project, lalu:

```powershell
flutter run -d chrome
```

### Jalankan di Android

Jalankan project melalui Android emulator atau perangkat Android yang telah disiapkan. Perangkat harus memiliki internet untuk mengakses Open-Meteo. API cuaca tidak memerlukan alamat IP laptop karena request menuju layanan Open-Meteo di internet, bukan ke server Node.js lokal.

### Pemeriksaan kode

Di root project:

```powershell
dart analyze lib/atur_perjalanan.dart lib/models/cuaca.dart lib/services/open_meteo_service.dart
flutter build web --no-pub
```

Build web adalah pemeriksaan kompilasi Flutter Web; ia tidak menggantikan uji langsung menekan tombol di aplikasi.

## 6. Skenario uji manual

| Skenario | Langkah | Hasil yang diharapkan |
|---|---|---|
| Nama kota valid dan hasil tunggal | Isi tujuan dengan nama kota, simpan, lalu tekan **Cek prakiraan cuaca** | Setelah loading, prakiraan tampil dengan lokasi, tanggal, kondisi, suhu, dan peluang hujan jika tersedia |
| Nama tujuan punya beberapa kecocokan | Masukkan nama umum/ambigu, simpan, lalu cek cuaca | Dialog pilihan lokasi muncul; memilih satu lokasi memuat prakiraan lokasi tersebut |
| Kota tidak ditemukan | Isi teks yang bukan nama kota, simpan, lalu cek | Pesan “Kota tujuan tidak ditemukan...” muncul; aplikasi tetap dapat dipakai |
| Tanggal sewa berubah | Muat cuaca, ubah tanggal sewa, lalu simpan | Hasil lama dibersihkan; setelah menekan cek lagi, hanya tanggal dalam rentang baru ditampilkan |
| Tujuan berubah | Muat cuaca, ubah tujuan, lalu simpan | Hasil lama dibersihkan dan tidak dianggap sebagai cuaca kota baru |
| Booking lebih dari jangkauan | Pilih tanggal yang belum memiliki data prakiraan dan tekan cek | Pesan bahwa prakiraan belum tersedia untuk tanggal tersebut tampil |
| Internet terputus / API gagal | Putuskan koneksi lalu tekan cek | Pesan koneksi atau kegagalan tampil; tombol booking/konfirmasi destinasi tetap dapat digunakan |
| Cek lokasi lalu batalkan dialog | Jika pilihan lokasi muncul, tekan **Batal** | Tidak ada prakiraan yang ditampilkan; tidak ada error yang menghalangi halaman |
| Tautan atribusi | Tekan **Data cuaca: Open-Meteo** | Situs `https://open-meteo.com/` dibuka di browser eksternal |

Saat menguji hasil prakiraan, ingat bahwa ketersediaan, detail, dan akurasi data bergantung pada lokasi serta waktu request. Jangan mengandalkan angka contoh pada dokumentasi ini.

## 7. Penanganan error dan batasan fitur

- **Geocoding tidak menemukan hasil:** kemungkinan nama kota salah, terlalu singkat, atau tidak tersedia di katalog lokasi. Coba nama kota yang lebih lengkap.
- **Tidak ada internet / request timeout:** service mengubah error jaringan Dio menjadi pesan yang dapat ditampilkan. Coba lagi setelah koneksi pulih.
- **Tanggal tidak ditemukan pada hasil:** Forecast API memberikan prakiraan terbatas (permintaan project meminta hingga 16 hari). Aplikasi menyampaikan bahwa prakiraan belum tersedia.
- **Data cuaca tidak memuat:** prakiraan hanyalah informasi tambahan. Proses pemesanan tidak bergantung pada berhasil/tidaknya API cuaca.
- **Hasil kota ambigu:** pengguna perlu memilih lokasi yang benar sebelum prakiraan diminta, supaya koordinat tidak dipilih secara keliru.
- **Data harian dapat berubah:** Open-Meteo dapat memperbarui prakiraan. Fitur ini tidak menyimpan cache; menekan tombol lagi meminta data terbaru.
- **Prakiraan bukan jaminan kondisi aktual:** jadikan informasi perencanaan, bukan kepastian cuaca.

## 8. Atribusi dan ketentuan layanan

Aplikasi menampilkan tautan **Data cuaca: Open-Meteo** pada kartu prakiraan. Data Open-Meteo menggunakan lisensi **CC BY 4.0**, yang mensyaratkan atribusi yang sesuai. Syarat layanan menyatakan API gratis ditujukan untuk penggunaan non-komersial. Sebelum mempublikasikan atau menggunakan aplikasi secara komersial, periksa ketentuan terbaru:

- [Open-Meteo Terms](https://open-meteo.com/en/terms)
- [Open-Meteo Licence](https://open-meteo.com/en/licence)
- [Open-Meteo Geocoding API docs](https://open-meteo.com/en/docs/geocoding-api)
- [Open-Meteo Forecast API docs](https://open-meteo.com/en/docs)

## 9. Ringkasan untuk diingat

- **Nama kota** belum cukup untuk meminta cuaca; Geocoding API mengubahnya menjadi **latitude/longitude**.
- Forecast API menggunakan koordinat untuk mencari data **harian**.
- Flutter memfilter prakiraan sesuai tanggal sewa dan menampilkannya; **data cuaca tidak disimpan ke MySQL**.
- `OpenMeteoService` mengurus request, model cuaca mengurus bentuk datanya, dan halaman Destinasi mengurus interaksi/tampilan.
- Tidak ada API key; koneksi internet tetap diperlukan.
- Jika Open-Meteo gagal atau tanggal di luar jangkauan, booking masih dapat diteruskan.

## 10. Perubahan fitur area ganjil-genap berdasarkan kota tujuan

Alur pemilihan area ganjil-genap pada halaman **Destinasi** disesuaikan agar area yang ditampilkan relevan dengan kota tujuan:

1. Pengguna memasukkan kota tujuan. Jika teks belum sama dengan kota yang terdaftar, aplikasi menawarkan saran kota terdaftar yang cocok dengan teks tersebut.
2. Daftar area ganjil-genap hanya menampilkan area dengan nama kota yang sama dengan tujuan. Perbandingan mengabaikan perbedaan huruf besar/kecil dan spasi di awal atau akhir.
3. Pengguna memilih sendiri area yang benar-benar akan dilewati. Area tidak lagi dipilih otomatis.
4. Jika kota memiliki area terdaftar, pengguna perlu memilih minimal satu area sebelum menyimpan atau mengonfirmasi destinasi.
5. Jika kota tidak memiliki area terdaftar, aplikasi menampilkan keterangan bahwa tujuan dapat dilanjutkan tanpa pilihan area.
6. Saat kota tujuan diubah, area pilihan yang tidak sesuai dengan kota baru dilepas. Ketika draf dimuat, pilihan area lama yang tidak cocok juga dibersihkan.
7. Ringkasan pada halaman Destinasi menampilkan jumlah dan nama area yang dipilih, atau menjelaskan bila belum ada area tersedia/dipilih. Switch **Sesuai ganjil-genap** yang sebelumnya tidak menjelaskan dampak perjalanannya telah diganti dengan ringkasan ini.
8. Halaman **Detail ganjil-genap** menampilkan keterangan berbeda jika tidak ada area yang dipilih, alih-alih menyajikannya sebagai hasil kecocokan yang gagal.

Perubahan utama berada di `lib/atur_perjalanan.dart`; penanganan tampilan hasil tanpa area berada di `lib/detail_kecocokan_page.dart`. Perhitungan kecocokan tetap menggunakan area yang dipilih, tanggal perjalanan, jam berkendara, dan paritas digit terakhir pelat.

**Batasan:** penyaringan ini menggunakan kota tujuan dan tidak menentukan rute aktual. Pengguna tetap perlu memilih area yang memang dilewati; untuk perjalanan antarkota, area di kota lain sepanjang rute belum otomatis terdeteksi. Jika tidak ada area untuk kota tujuan, pengguna tetap dapat melanjutkan, tetapi hal itu bukan jaminan bahwa seluruh rute bebas dari pembatasan ganjil-genap.

### Skenario uji perubahan area

| Skenario | Hasil yang diharapkan |
|---|---|
| Tujuan sama dengan kota yang memiliki area | Hanya area kota tersebut yang ditampilkan; belum memilih area akan mencegah penyimpanan/konfirmasi |
| Tujuan diketik dengan kapitalisasi berbeda | Area tetap ditemukan karena pencocokan tidak membedakan huruf besar/kecil |
| Teks tujuan cocok sebagian dengan kota terdaftar | Saran kota yang cocok ditampilkan dan dapat dipilih |
| Tujuan diganti ke kota lain | Area pilihan dari kota sebelumnya dihapus dan daftar area diperbarui |
| Tujuan tidak memiliki area terdaftar | Pesan bahwa tidak ada area ditampilkan; pengguna dapat menyimpan dan melanjutkan tanpa memilih area |
| Tidak ada area dipilih saat membuka detail kecocokan | Halaman menjelaskan bahwa tidak ada area yang diperiksa, bukan menyatakan hasilnya tidak sesuai |