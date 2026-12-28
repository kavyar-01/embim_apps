// Route ulasan: CRUD lengkap untuk tombol "Beri Ulasan" di My Bookings.
const router = require('express').Router();
const db = require('../db');
const { asyncHandler, HttpError, wajib } = require('../helpers');

function cekRating(rating) {
  const r = Number(rating);
  if (!Number.isInteger(r) || r < 1 || r > 5) {
    throw new HttpError(400, 'Rating harus bilangan 1 sampai 5.');
  }
  return r;
}

async function ambilUlasan(id) {
  const [rows] = await db.query('SELECT * FROM ulasan WHERE id_ulasan = ?', [id]);
  if (!rows.length) throw new HttpError(404, 'Ulasan tidak ditemukan.');
  return rows[0];
}

// CREATE - POST /api/ulasan
router.post('/', asyncHandler(async (req, res) => {
  wajib(req.body, ['id_pemesanan', 'rating', 'komentar']);
  const rating = cekRating(req.body.rating);

  const [[ps]] = await db.query('SELECT status FROM pemesanan WHERE id_pemesanan = ?', [
    req.body.id_pemesanan,
  ]);
  if (!ps) throw new HttpError(404, 'Pemesanan tidak ditemukan.');
  if (ps.status !== 'selesai') {
    throw new HttpError(409, 'Ulasan hanya bisa diberikan untuk pesanan yang selesai.');
  }
  const [ada] = await db.query('SELECT id_ulasan FROM ulasan WHERE id_pemesanan = ?', [
    req.body.id_pemesanan,
  ]);
  if (ada.length) throw new HttpError(409, 'Pesanan ini sudah memiliki ulasan.');

  const [hasil] = await db.query(
    'INSERT INTO ulasan (id_pemesanan, rating, komentar) VALUES (?, ?, ?)',
    [req.body.id_pemesanan, rating, String(req.body.komentar).trim()],
  );
  res.status(201).json(await ambilUlasan(hasil.insertId));
}));

// READ - GET /api/ulasan/:id
router.get('/:id', asyncHandler(async (req, res) => {
  res.json(await ambilUlasan(req.params.id));
}));

// UPDATE - PUT /api/ulasan/:id
router.put('/:id', asyncHandler(async (req, res) => {
  wajib(req.body, ['rating', 'komentar']);
  await ambilUlasan(req.params.id);
  await db.query(
    'UPDATE ulasan SET rating = ?, komentar = ?, tanggal = NOW() WHERE id_ulasan = ?',
    [cekRating(req.body.rating), String(req.body.komentar).trim(), req.params.id],
  );
  res.json(await ambilUlasan(req.params.id));
}));

// DELETE - DELETE /api/ulasan/:id
router.delete('/:id', asyncHandler(async (req, res) => {
  await ambilUlasan(req.params.id);
  await db.query('DELETE FROM ulasan WHERE id_ulasan = ?', [req.params.id]);
  res.json({ pesan: 'Ulasan berhasil dihapus.', id_ulasan: Number(req.params.id) });
}));

module.exports = router;
