// Route pemesanan: CRUD lengkap untuk tabel pemesanan beserta
// detail_kecocokan (komposisi) dan pembayaran awal.
const router = require('express').Router();
const db = require('../db');
const { asyncHandler, HttpError, wajib, simpanFileBase64, hapusFile } = require('../helpers');

// Query dasar: pemesanan + mobil + pembayaran + metode + ulasan.
const SELECT_PEMESANAN = `
  SELECT ps.*,
         m.nama_mobil, m.tahun, m.gambar, m.no_pelat, m.transmisi,
         m.bahan_bakar, m.jumlah_kursi, m.harga_per_hari,
         pb.id_pembayaran, pb.id_metode, pb.jumlah, pb.bukti_pembayaran,
         pb.tanggal_bayar, pb.status_bayar,
         mp.nama_metode, mp.jenis AS jenis_metode, mp.no_tujuan, mp.nama_akun, mp.logo,
         u.id_ulasan, u.rating, u.komentar, u.tanggal AS tanggal_ulasan
    FROM pemesanan ps
    JOIN mobil m ON m.id_mobil = ps.id_mobil
    LEFT JOIN pembayaran pb ON pb.id_pemesanan = ps.id_pemesanan
    LEFT JOIN metode_pembayaran mp ON mp.id_metode = pb.id_metode
    LEFT JOIN ulasan u ON u.id_ulasan = (
      SELECT id_ulasan FROM ulasan WHERE id_pemesanan = ps.id_pemesanan LIMIT 1
    )`;

// Status pemesanan yang sudah lunas diperbarui otomatis sesuai tanggal:
// sebelum tanggal ambil = terkonfirmasi, selama sewa = berlangsung,
// setelah tanggal kembali = selesai. Pesanan dibatalkan tidak diubah.
async function sinkronStatus(idPengguna) {
  await db.query(
    `UPDATE pemesanan ps
       JOIN pembayaran pb ON pb.id_pemesanan = ps.id_pemesanan
        SET ps.status = CASE
              WHEN CURDATE() >= ps.tanggal_kembali THEN 'selesai'
              WHEN CURDATE() >= ps.tanggal_ambil THEN 'berlangsung'
              ELSE 'terkonfirmasi' END
      WHERE ps.status <> 'dibatalkan' AND pb.status_bayar = 'lunas'
        AND ps.id_pengguna = ?`,
    [idPengguna],
  );
}

async function ambilSatu(id) {
  const [rows] = await db.query(`${SELECT_PEMESANAN} WHERE ps.id_pemesanan = ?`, [id]);
  if (!rows.length) throw new HttpError(404, 'Pemesanan tidak ditemukan.');
  const [kecocokan] = await db.query(
    `SELECT dk.*, a.nama_area, a.kota, a.jam_mulai AS area_jam_mulai,
            a.jam_selesai AS area_jam_selesai
       FROM detail_kecocokan dk
       JOIN area_ganjil_genap a ON a.id_area = dk.id_area
      WHERE dk.id_pemesanan = ?
      ORDER BY dk.tanggal, a.id_area`,
    [id],
  );
  return { ...rows[0], detail_kecocokan: kecocokan };
}

// CREATE - POST /api/pemesanan
// Body: data pemesanan + detail_kecocokan[] + id_metode (+ foto identitas base64).
router.post('/', asyncHandler(async (req, res) => {
  wajib(req.body, [
    'id_pengguna', 'id_mobil', 'kota_asal', 'tujuan', 'tanggal_ambil', 'tanggal_kembali',
    'jam_mulai', 'jam_selesai', 'id_metode',
  ]);
  const b = req.body;
  if (b.tanggal_kembali <= b.tanggal_ambil) {
    throw new HttpError(400, 'Tanggal kembali harus setelah tanggal ambil.');
  }

  const [[mobil]] = await db.query('SELECT * FROM mobil WHERE id_mobil = ?', [b.id_mobil]);
  if (!mobil) throw new HttpError(404, 'Mobil tidak ditemukan.');
  if (mobil.stok < 1) throw new HttpError(409, 'Stok mobil sedang habis.');

  // Total dihitung ulang di server supaya tidak bisa dimanipulasi aplikasi.
  const hari = Math.round(
    (new Date(b.tanggal_kembali) - new Date(b.tanggal_ambil)) / 86400000,
  );
  const total = hari * mobil.harga_per_hari;
  const foto = simpanFileBase64('identitas', b.nama_file_identitas, b.foto_identitas_base64);

  const conn = await db.getConnection();
  try {
    await conn.beginTransaction();
    const [hasil] = await conn.query(
      `INSERT INTO pemesanan
         (id_pengguna, id_mobil, kota_asal, tujuan, tanggal_ambil, tanggal_kembali,
          jam_mulai, jam_selesai, catatan, foto_identitas,
          setuju_kecocokan, ingatkan, total_bayar)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
      [
        b.id_pengguna, b.id_mobil, b.kota_asal, b.tujuan, b.tanggal_ambil, b.tanggal_kembali,
        b.jam_mulai, b.jam_selesai, b.catatan || null, foto,
        b.setuju_kecocokan ? 1 : 0, b.ingatkan ? 1 : 0, total,
      ],
    );
    const id = hasil.insertId;

    for (const k of b.detail_kecocokan || []) {
      await conn.query(
        `INSERT INTO detail_kecocokan (id_pemesanan, id_area, tanggal, status_kecocokan)
         VALUES (?, ?, ?, ?)`,
        [id, k.id_area, k.tanggal, k.status_kecocokan],
      );
    }

    // Pembayaran dibuat dengan status "menunggu" sampai bukti diunggah.
    await conn.query(
      'INSERT INTO pembayaran (id_pemesanan, id_metode, jumlah) VALUES (?, ?, ?)',
      [id, b.id_metode, total],
    );
    await conn.commit();

    res.status(201).json(await ambilSatu(id));
  } catch (err) {
    await conn.rollback();
    hapusFile(foto);
    throw err;
  } finally {
    conn.release();
  }
}));

// READ - GET /api/pemesanan?id_pengguna=1  (hanya milik pengguna yang login)
router.get('/', asyncHandler(async (req, res) => {
  wajib(req.query, ['id_pengguna']);
  await sinkronStatus(req.query.id_pengguna);
  const [rows] = await db.query(
    `${SELECT_PEMESANAN} WHERE ps.id_pengguna = ? ORDER BY ps.id_pemesanan DESC`,
    [req.query.id_pengguna],
  );
  res.json(rows);
}));

// READ - GET /api/pemesanan/:id
router.get('/:id', asyncHandler(async (req, res) => {
  res.json(await ambilSatu(req.params.id));
}));

// UPDATE - PUT /api/pemesanan/:id  (ubah catatan atau batalkan pesanan)
router.put('/:id', asyncHandler(async (req, res) => {
  const lama = await ambilSatu(req.params.id);
  const { catatan, status } = req.body;

  if (status !== undefined) {
    if (status !== 'dibatalkan') {
      throw new HttpError(400, 'Status hanya bisa diubah menjadi dibatalkan.');
    }
    if (lama.status !== 'terkonfirmasi') {
      throw new HttpError(409, 'Hanya pesanan terkonfirmasi yang bisa dibatalkan.');
    }
    await db.query('UPDATE pemesanan SET status = ? WHERE id_pemesanan = ?', [
      'dibatalkan', req.params.id,
    ]);
  }
  if (catatan !== undefined) {
    await db.query('UPDATE pemesanan SET catatan = ? WHERE id_pemesanan = ?', [
      catatan || null, req.params.id,
    ]);
  }
  res.json(await ambilSatu(req.params.id));
}));

// DELETE - DELETE /api/pemesanan/:id  (hanya riwayat yang sudah dibatalkan)
router.delete('/:id', asyncHandler(async (req, res) => {
  const lama = await ambilSatu(req.params.id);
  if (lama.status !== 'dibatalkan') {
    throw new HttpError(409, 'Batalkan pesanan terlebih dahulu sebelum menghapus.');
  }
  // detail_kecocokan, pembayaran, dan ulasan ikut terhapus (ON DELETE CASCADE).
  await db.query('DELETE FROM pemesanan WHERE id_pemesanan = ?', [req.params.id]);
  hapusFile(lama.foto_identitas);
  hapusFile(lama.bukti_pembayaran);
  res.json({ pesan: 'Pemesanan berhasil dihapus.', id_pemesanan: Number(req.params.id) });
}));

module.exports = router;
