-- =====================================================================
-- DATABASE EXTERNAL EMBIM (MySQL)
-- Struktur tabel mengikuti TRD (Table Relationship Diagram) EMBIM.
-- Cara pakai: buka phpMyAdmin / MySQL Workbench, lalu jalankan file ini
-- (Import atau copy-paste ke tab SQL).
-- =====================================================================

DROP DATABASE IF EXISTS embim_db;
CREATE DATABASE embim_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE embim_db;

-- ---------------------------------------------------------------------
-- 1. pengguna : akun dari halaman Register dan Login
-- ---------------------------------------------------------------------
CREATE TABLE pengguna (
  id_pengguna  INT AUTO_INCREMENT PRIMARY KEY,
  nama         VARCHAR(100) NOT NULL,
  email        VARCHAR(100) NOT NULL UNIQUE,
  no_telepon   VARCHAR(20)  NOT NULL,
  kata_sandi   VARCHAR(255) NOT NULL,          -- disimpan dalam bentuk hash bcrypt
  dibuat_pada  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------
-- 2. mobil : data kendaraan untuk Landing, Car Catalog, dan Detail Car
-- ---------------------------------------------------------------------
CREATE TABLE mobil (
  id_mobil        INT AUTO_INCREMENT PRIMARY KEY,
  nama_mobil      VARCHAR(100) NOT NULL,
  tahun           INT          NOT NULL,
  jumlah_kursi    INT          NOT NULL,
  bahan_bakar     VARCHAR(20)  NOT NULL,
  transmisi       VARCHAR(20)  NOT NULL,
  stok            INT          NOT NULL DEFAULT 0,
  harga_per_hari  INT          NOT NULL,
  gambar          VARCHAR(255) NOT NULL,
  no_pelat        VARCHAR(20)  NOT NULL UNIQUE,
  deskripsi       TEXT
);

-- ---------------------------------------------------------------------
-- 3. area_ganjil_genap : area dan jam berlakunya aturan ganjil-genap
-- ---------------------------------------------------------------------
CREATE TABLE area_ganjil_genap (
  id_area      INT AUTO_INCREMENT PRIMARY KEY,
  nama_area    VARCHAR(100) NOT NULL,
  kota         VARCHAR(100) NOT NULL,
  jam_mulai    TIME         NOT NULL,
  jam_selesai  TIME         NOT NULL
);

-- ---------------------------------------------------------------------
-- 4. metode_pembayaran : pilihan di halaman Konfirmasi Pemesanan
-- ---------------------------------------------------------------------
CREATE TABLE metode_pembayaran (
  id_metode    INT AUTO_INCREMENT PRIMARY KEY,
  nama_metode  VARCHAR(50)  NOT NULL,
  jenis        ENUM('dompet_digital', 'transfer_bank') NOT NULL,
  no_tujuan    VARCHAR(50)  NOT NULL,
  nama_akun    VARCHAR(100) NOT NULL,
  logo         VARCHAR(255) NOT NULL
);

-- ---------------------------------------------------------------------
-- 5. pemesanan : pusat relasi (pengguna + mobil)
-- ---------------------------------------------------------------------
CREATE TABLE pemesanan (
  id_pemesanan      INT AUTO_INCREMENT PRIMARY KEY,
  id_pengguna       INT          NOT NULL,
  id_mobil          INT          NOT NULL,
  kota_asal         VARCHAR(100) NOT NULL,
  tujuan            VARCHAR(150) NOT NULL,
  tanggal_ambil     DATE         NOT NULL,
  tanggal_kembali   DATE         NOT NULL,
  jam_mulai         TIME         NOT NULL,
  jam_selesai       TIME         NOT NULL,
  catatan           TEXT,
  foto_identitas    VARCHAR(255),
  setuju_kecocokan  TINYINT(1)   NOT NULL DEFAULT 0,
  ingatkan          TINYINT(1)   NOT NULL DEFAULT 0,
  status            ENUM('terkonfirmasi', 'berlangsung', 'selesai', 'dibatalkan')
                    NOT NULL DEFAULT 'terkonfirmasi',
  total_bayar       INT          NOT NULL,
  denda             INT          NOT NULL DEFAULT 0,
  dibuat_pada       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pemesanan_pengguna FOREIGN KEY (id_pengguna)
    REFERENCES pengguna (id_pengguna) ON DELETE CASCADE,
  CONSTRAINT fk_pemesanan_mobil FOREIGN KEY (id_mobil)
    REFERENCES mobil (id_mobil)
);

-- ---------------------------------------------------------------------
-- 6. detail_kecocokan : hasil cek ganjil-genap per tanggal dan area.
--    Primary key gabungan. ON DELETE CASCADE = komposisi dengan pemesanan
--    (hasil cek ikut terhapus saat pemesanan dihapus).
-- ---------------------------------------------------------------------
CREATE TABLE detail_kecocokan (
  id_pemesanan      INT  NOT NULL,
  id_area           INT  NOT NULL,
  tanggal           DATE NOT NULL,
  status_kecocokan  ENUM('sesuai', 'tidak_sesuai') NOT NULL,
  PRIMARY KEY (id_pemesanan, id_area, tanggal),
  CONSTRAINT fk_kecocokan_pemesanan FOREIGN KEY (id_pemesanan)
    REFERENCES pemesanan (id_pemesanan) ON DELETE CASCADE,
  CONSTRAINT fk_kecocokan_area FOREIGN KEY (id_area)
    REFERENCES area_ganjil_genap (id_area)
);

-- ---------------------------------------------------------------------
-- 7. pembayaran : satu pemesanan punya satu pembayaran (1 : 1)
-- ---------------------------------------------------------------------
CREATE TABLE pembayaran (
  id_pembayaran     INT AUTO_INCREMENT PRIMARY KEY,
  id_pemesanan      INT          NOT NULL UNIQUE,
  id_metode         INT          NOT NULL,
  jumlah            INT          NOT NULL,
  bukti_pembayaran  VARCHAR(255),
  tanggal_bayar     DATETIME,
  status_bayar      ENUM('menunggu', 'lunas') NOT NULL DEFAULT 'menunggu',
  CONSTRAINT fk_pembayaran_pemesanan FOREIGN KEY (id_pemesanan)
    REFERENCES pemesanan (id_pemesanan) ON DELETE CASCADE,
  CONSTRAINT fk_pembayaran_metode FOREIGN KEY (id_metode)
    REFERENCES metode_pembayaran (id_metode)
);

-- ---------------------------------------------------------------------
-- 8. ulasan : satu pemesanan boleh punya 0 atau 1 ulasan (1 : 0..1)
-- ---------------------------------------------------------------------
CREATE TABLE ulasan (
  id_ulasan     INT AUTO_INCREMENT PRIMARY KEY,
  id_pemesanan  INT      NOT NULL UNIQUE,
  rating        TINYINT  NOT NULL CHECK (rating BETWEEN 1 AND 5),
  komentar      TEXT     NOT NULL,
  tanggal       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_ulasan_pemesanan FOREIGN KEY (id_pemesanan)
    REFERENCES pemesanan (id_pemesanan) ON DELETE CASCADE
);

-- =====================================================================
-- DATA AWAL (master data)
-- =====================================================================

INSERT INTO mobil
  (nama_mobil, tahun, jumlah_kursi, bahan_bakar, transmisi, stok,
   harga_per_hari, gambar, no_pelat, deskripsi)
VALUES
  ('Toyota Fortuner', 2022, 7, 'Diesel', 'Otomatis', 1, 750000,
   'assets/images/cars/fortuner.jpg', 'B 1735 KZT',
   'SUV premium 7 penumpang yang tangguh untuk jalanan kota maupun medan berat, dengan mesin diesel bertenaga dan kabin lega.'),
  ('Toyota Avanza', 2023, 7, 'Bensin', 'Otomatis', 2, 350000,
   'assets/images/cars/avanza.jpg', 'B 2464 TKA',
   'MPV keluarga yang irit dan lega, cocok untuk perjalanan dalam kota maupun antarkota.'),
  ('Honda Brio', 2023, 5, 'Bensin', 'Otomatis', 4, 300000,
   'assets/images/cars/brio.jpg', 'D 2684 AJK',
   'City car lincah dan hemat bahan bakar, mudah diparkir di area perkotaan.'),
  ('Mitsubishi Xpander', 2023, 7, 'Bensin', 'Otomatis', 2, 450000,
   'assets/images/cars/xpander.jpg', 'B 1928 SDA',
   'MPV modern dengan suspensi nyaman dan ruang kabin yang fleksibel.'),
  ('Toyota Innova', 2022, 8, 'Diesel', 'Manual', 1, 500000,
   'assets/images/cars/innova.jpg', 'B 2071 PQR',
   'MPV 8 penumpang yang kuat untuk rombongan dan perjalanan jauh.'),
  ('Honda HR-V', 2023, 5, 'Bensin', 'Otomatis', 2, 550000,
   'assets/images/cars/hrv.jpg', 'D 1453 ZZA',
   'Crossover stylish dengan fitur keselamatan lengkap dan kabin yang nyaman.'),
  ('Suzuki Ertiga', 2023, 7, 'Bensin', 'Manual', 3, 320000,
   'assets/images/cars/ertiga.jpg', 'B 3026 UER',
   'MPV 7 penumpang yang ekonomis untuk kebutuhan keluarga.'),
  ('Hyundai Stargazer', 2023, 7, 'Bensin', 'Otomatis', 2, 380000,
   'assets/images/cars/stargazer.jpg', 'D 1205 KLM',
   'MPV futuristis dengan kabin luas dan fitur hiburan modern.'),
  ('Toyota Fortuner GR Sport', 2023, 7, 'Diesel', 'Otomatis', 1, 800000,
   'assets/images/cars/fortuner.jpg', 'B 2289 FTN',
   'Versi sporty Fortuner dengan tampilan agresif dan performa tinggi.'),
  ('Mitsubishi Pajero Sport', 2023, 7, 'Diesel', 'Otomatis', 1, 850000,
   'assets/images/cars/pajero.jpg', 'B 1110 PJR',
   'SUV bertenaga dengan penggerak tangguh untuk segala medan.'),
  ('Wuling Air EV', 2023, 4, 'Listrik', 'Otomatis', 2, 300000,
   'assets/images/cars/airev.jpg', 'B 2442 EVA',
   'Mobil listrik mungil tanpa emisi, ideal untuk mobilitas dalam kota.'),
  ('Hyundai Ioniq 5', 2023, 5, 'Listrik', 'Otomatis', 1, 950000,
   'assets/images/cars/ioniq5.jpg', 'B 1554 ION',
   'Mobil listrik premium dengan jarak tempuh jauh dan pengisian daya cepat.'),
  ('Daihatsu Sigra', 2023, 7, 'Bensin', 'Manual', 3, 250000,
   'assets/images/cars/sigra.jpg', 'D 1866 SGR',
   'LCGC 7 penumpang yang paling hemat untuk perjalanan sehari-hari.');

INSERT INTO area_ganjil_genap (nama_area, kota, jam_mulai, jam_selesai) VALUES
  ('Sudirman',      'Jakarta Pusat',   '07:00:00', '10:00:00'),
  ('Thamrin',       'Jakarta Pusat',   '07:00:00', '10:00:00'),
  ('Gatot Subroto', 'Jakarta Selatan', '07:00:00', '10:00:00'),
  ('Rasuna Said',   'Jakarta Selatan', '07:00:00', '10:00:00'),
  ('Gajah Mada',    'Jakarta Pusat',   '16:00:00', '21:00:00');

INSERT INTO metode_pembayaran (nama_metode, jenis, no_tujuan, nama_akun, logo) VALUES
  ('GoPay',     'dompet_digital', '0812-2144-7689',   'PT EMBIM Indonesia', 'assets/images/payment_method/gopay.jpg'),
  ('OVO',       'dompet_digital', '0812-2144-7689',   'PT EMBIM Indonesia', 'assets/images/payment_method/ovo.jpg'),
  ('DANA',      'dompet_digital', '0812-2144-7689',   'PT EMBIM Indonesia', 'assets/images/payment_method/dana.jpg'),
  ('Shopeepay', 'dompet_digital', '0812-2144-7689',   'PT EMBIM Indonesia', 'assets/images/payment_method/shopee-pay.jpg'),
  ('BCA',       'transfer_bank',  '123-456-7890',     'PT EMBIM Indonesia', 'assets/images/payment_method/bca.png'),
  ('Mandiri',   'transfer_bank',  '123-00-4567890-1', 'PT EMBIM Indonesia', 'assets/images/payment_method/mandiri.png'),
  ('BNI',       'transfer_bank',  '0123-456-789',     'PT EMBIM Indonesia', 'assets/images/payment_method/bni.png'),
  ('BRI',       'transfer_bank',  '0123-01-012345-50-1', 'PT EMBIM Indonesia', 'assets/images/payment_method/bri.png'),
  ('Seabank',   'transfer_bank',  '9012-3456-7890',   'PT EMBIM Indonesia', 'assets/images/payment_method/seabank.png');
