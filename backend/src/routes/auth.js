// Route akun pengguna: Register (Create), Login (Read + validasi),
// lihat profil (Read), ubah profil (Update), dan hapus akun (Delete).
const router = require('express').Router();
const bcrypt = require('bcryptjs');
const db = require('../db');
const { asyncHandler, HttpError, wajib, hapusFile } = require('../helpers');

// Kolom yang boleh dikirim ke aplikasi (kata_sandi TIDAK ikut dikirim).
const KOLOM_PUBLIK = 'id_pengguna, nama, email , no_telepon, dibuat_pada';

// CREATE - POST /api/auth/register
router.post('/register', asyncHandler(async (req, res) => {
  wajib(req.body, ['nama', 'email', 'no_telepon', 'kata_sandi']);
  const { nama, email, no_telepon, kata_sandi } = req.body;

  if (String(kata_sandi).length < 10) {
    throw new HttpError(400, 'Kata sandi minimal 10 karakter.');
  }
  const [ada] = await db.query('SELECT id_pengguna FROM pengguna WHERE email = ?', [email]);
  if (ada.length) throw new HttpError(409, 'Email sudah terdaftar.');

  const hash = await bcrypt.hash(String(kata_sandi), 10);
  const [hasil] = await db.query(
    'INSERT INTO pengguna (nama, email, no_telepon, kata_sandi) VALUES (?, ?, ?, ?)',
    [nama.trim(), email.trim().toLowerCase(), no_telepon, hash],
  );
  const [rows] = await db.query(
    `SELECT ${KOLOM_PUBLIK} FROM pengguna WHERE id_pengguna = ?`, [hasil.insertId],
  );
  res.status(201).json(rows[0]);
}));

// READ - POST /api/auth/login
router.post('/login', asyncHandler(async (req, res) => {
  wajib(req.body, ['email', 'kata_sandi']);
  const [rows] = await db.query('SELECT * FROM pengguna WHERE email = ?', [
    String(req.body.email).trim().toLowerCase(),
  ]);
  const akun = rows[0];
  const cocok = akun && (await bcrypt.compare(String(req.body.kata_sandi), akun.kata_sandi));
  if (!cocok) throw new HttpError(401, 'Email atau kata sandi salah.');

  delete akun.kata_sandi;
  res.json(akun);
}));

// READ - GET /api/auth/pengguna/:id
router.get('/pengguna/:id', asyncHandler(async (req, res) => {
  const [rows] = await db.query(
    `SELECT ${KOLOM_PUBLIK} FROM pengguna WHERE id_pengguna = ?`, [req.params.id],
  );
  if (!rows.length) throw new HttpError(404, 'Pengguna tidak ditemukan.');
  res.json(rows[0]);
}));

// UPDATE - PUT /api/auth/pengguna/:id
router.put('/pengguna/:id', asyncHandler(async (req, res) => {
  wajib(req.body, ['nama', 'no_telepon']);
  await db.query('UPDATE pengguna SET nama = ?, no_telepon = ? WHERE id_pengguna = ?', [
    req.body.nama, req.body.no_telepon, req.params.id,
  ]);
  const [rows] = await db.query(
    `SELECT ${KOLOM_PUBLIK} FROM pengguna WHERE id_pengguna = ?`, [req.params.id],
  );
  if (!rows.length) throw new HttpError(404, 'Pengguna tidak ditemukan.');
  res.json(rows[0]);
}));

// DELETE - DELETE /api/auth/pengguna/:id
// Menghapus akun beserta semua pesanannya (ON DELETE CASCADE) dan file gambarnya.
router.delete('/pengguna/:id', asyncHandler(async (req, res) => {
  const [[akun]] = await db.query('SELECT id_pengguna FROM pengguna WHERE id_pengguna = ?', [req.params.id]);
  if (!akun) throw new HttpError(404, 'Pengguna tidak ditemukan.');
  const [berkas] = await db.query(
    `SELECT p.foto_identitas, b.bukti_pembayaran
       FROM pemesanan p LEFT JOIN pembayaran b ON b.id_pemesanan = p.id_pemesanan
      WHERE p.id_pengguna = ?`,
    [req.params.id],
  );
  await db.query('DELETE FROM pengguna WHERE id_pengguna = ?', [req.params.id]);
  for (const f of berkas) {
    hapusFile(f.foto_identitas);
    hapusFile(f.bukti_pembayaran);
  }
  res.json({ pesan: 'Akun berhasil dihapus.', id_pengguna: Number(req.params.id) });
}));

module.exports = router;
