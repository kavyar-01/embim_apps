// Route data master (READ): mobil, area ganjil-genap, metode pembayaran,
// statistik Landing Page, dan ulasan terbaru untuk testimoni.
const router = require('express').Router();
const db = require('../db');
const { asyncHandler, HttpError } = require('../helpers');

// READ - GET /api/mobil?cari=&bahan_bakar=&transmisi=&kursi=&pelat=&harga_min=&harga_max=
router.get('/mobil', asyncHandler(async (req, res) => {
  const { cari, bahan_bakar, transmisi, kursi, pelat, harga_min, harga_max, kecuali } = req.query;
  const syarat = [];
  const nilai = [];

  if (cari) {
    syarat.push("CONCAT_WS(' ', nama_mobil, tahun, bahan_bakar, transmisi) LIKE ?");
    nilai.push(`%${cari}%`);
  }
  if (bahan_bakar) { syarat.push('bahan_bakar = ?'); nilai.push(bahan_bakar); }
  if (transmisi) { syarat.push('transmisi = ?'); nilai.push(transmisi); }
  if (kursi) { syarat.push('jumlah_kursi = ?'); nilai.push(Number(kursi)); }
  if (harga_min) { syarat.push('harga_per_hari >= ?'); nilai.push(Number(harga_min)); }
  if (harga_max) { syarat.push('harga_per_hari <= ?'); nilai.push(Number(harga_max)); }
  if (kecuali) { syarat.push('id_mobil <> ?'); nilai.push(Number(kecuali)); }
  // Digit terakhir pelat: angka terakhir di bagian nomor pelat (mis. "B 1735 KZT" -> 5).
  // Bagian nomor = kata ke-2 pada format "<kode wilayah> <nomor> <huruf>".
  // Sengaja tidak memakai REGEXP_REPLACE agar jalan di MySQL 5.7, MySQL 8
  // (Laragon/XAMPP), maupun MariaDB.
  if (pelat === 'ganjil' || pelat === 'genap') {
    syarat.push(`MOD(CAST(RIGHT(SUBSTRING_INDEX(SUBSTRING_INDEX(TRIM(no_pelat), ' ', 2), ' ', -1), 1) AS UNSIGNED), 2) = ?`);
    nilai.push(pelat === 'ganjil' ? 1 : 0);
  }

  const where = syarat.length ? `WHERE ${syarat.join(' AND ')}` : '';
  const [rows] = await db.query(`SELECT * FROM mobil ${where} ORDER BY id_mobil`, nilai);
  res.json(rows);
}));

// READ - GET /api/mobil/:id
router.get('/mobil/:id', asyncHandler(async (req, res) => {
  const [rows] = await db.query('SELECT * FROM mobil WHERE id_mobil = ?', [req.params.id]);
  if (!rows.length) throw new HttpError(404, 'Mobil tidak ditemukan.');
  res.json(rows[0]);
}));

// READ - GET /api/area
router.get('/area', asyncHandler(async (req, res) => {
  const [rows] = await db.query('SELECT * FROM area_ganjil_genap ORDER BY id_area');
  res.json(rows);
}));

// READ - GET /api/metode-pembayaran
router.get('/metode-pembayaran', asyncHandler(async (req, res) => {
  const [rows] = await db.query('SELECT * FROM metode_pembayaran ORDER BY jenis, id_metode');
  res.json(rows);
}));

// READ - GET /api/statistik (angka di kotak biru Landing Page)
router.get('/statistik', asyncHandler(async (req, res) => {
  const [[mobil]] = await db.query('SELECT COUNT(*) AS jumlah FROM mobil');
  const [[pengguna]] = await db.query('SELECT COUNT(*) AS jumlah FROM pengguna');
  const [[rating]] = await db.query('SELECT ROUND(AVG(rating), 1) AS rata FROM ulasan');
  res.json({
    jumlah_mobil: mobil.jumlah,
    jumlah_pelanggan: pengguna.jumlah,
    rating_rata_rata: rating.rata === null ? null : Number(rating.rata),
  });
}));

// READ - GET /api/ulasan/terbaru (testimoni di Landing Page)
router.get('/ulasan/terbaru', asyncHandler(async (req, res) => {
  const [rows] = await db.query(
    `SELECT u.*, p.nama AS nama_pengguna, m.nama_mobil
       FROM ulasan u
       JOIN pemesanan ps ON ps.id_pemesanan = u.id_pemesanan
       JOIN pengguna p ON p.id_pengguna = ps.id_pengguna
       JOIN mobil m ON m.id_mobil = ps.id_mobil
      ORDER BY u.tanggal DESC
      LIMIT 6`,
  );
  res.json(rows);
}));

module.exports = router;
