// Route pembayaran: membaca pembayaran, mengunggah bukti (Update),
// dan menghapus bukti (Delete) untuk halaman Payment Proof 1 & 2.
const router = require('express').Router();
const db = require('../db');
const { asyncHandler, HttpError, wajib, simpanFileBase64, hapusFile } = require('../helpers');

async function ambilPembayaran(id) {
  const [rows] = await db.query(
    `SELECT pb.*, mp.nama_metode, mp.jenis AS jenis_metode, mp.no_tujuan,
            mp.nama_akun, mp.logo
       FROM pembayaran pb
       JOIN metode_pembayaran mp ON mp.id_metode = pb.id_metode
      WHERE pb.id_pembayaran = ?`,
    [id],
  );
  if (!rows.length) throw new HttpError(404, 'Pembayaran tidak ditemukan.');
  return rows[0];
}

// READ - GET /api/pembayaran/:id
router.get('/:id', asyncHandler(async (req, res) => {
  res.json(await ambilPembayaran(req.params.id));
}));

// UPDATE - PUT /api/pembayaran/:id  (ganti metode pembayaran sebelum lunas)
router.put('/:id', asyncHandler(async (req, res) => {
  wajib(req.body, ['id_metode']);
  const lama = await ambilPembayaran(req.params.id);
  if (lama.status_bayar === 'lunas') {
    throw new HttpError(409, 'Pembayaran sudah lunas, metode tidak bisa diganti.');
  }
  await db.query('UPDATE pembayaran SET id_metode = ? WHERE id_pembayaran = ?', [
    req.body.id_metode, req.params.id,
  ]);
  res.json(await ambilPembayaran(req.params.id));
}));

// UPDATE - PUT /api/pembayaran/:id/bukti  (unggah atau ganti bukti pembayaran)
router.put('/:id/bukti', asyncHandler(async (req, res) => {
  wajib(req.body, ['nama_file', 'data_base64']);
  const lama = await ambilPembayaran(req.params.id);
  const path = simpanFileBase64('bukti', req.body.nama_file, req.body.data_base64);

  await db.query(
    `UPDATE pembayaran
        SET bukti_pembayaran = ?, tanggal_bayar = NOW(), status_bayar = 'lunas'
      WHERE id_pembayaran = ?`,
    [path, req.params.id],
  );
  hapusFile(lama.bukti_pembayaran); // file lama dibuang setelah diganti
  res.json(await ambilPembayaran(req.params.id));
}));

// DELETE - DELETE /api/pembayaran/:id/bukti  (hapus bukti, status kembali menunggu)
router.delete('/:id/bukti', asyncHandler(async (req, res) => {
  const lama = await ambilPembayaran(req.params.id);
  await db.query(
    `UPDATE pembayaran
        SET bukti_pembayaran = NULL, tanggal_bayar = NULL, status_bayar = 'menunggu'
      WHERE id_pembayaran = ?`,
    [req.params.id],
  );
  hapusFile(lama.bukti_pembayaran);
  res.json(await ambilPembayaran(req.params.id));
}));

module.exports = router;
