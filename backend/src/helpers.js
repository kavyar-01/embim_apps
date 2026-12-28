// Fungsi bantu yang dipakai bersama oleh semua route.
const fs = require('fs');
const path = require('path');

const UPLOAD_DIR = path.join(__dirname, '..', 'uploads');

// Membungkus handler async supaya error otomatis diteruskan ke
// error handler Express (tidak perlu try/catch di setiap route).
const asyncHandler = (fn) => (req, res, next) =>
  Promise.resolve(fn(req, res, next)).catch(next);

// Error dengan kode HTTP tertentu (misalnya 400 atau 404).
class HttpError extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}

// Memastikan field wajib ada di body request.
function wajib(body, fields) {
  const kosong = fields.filter(
    (f) => body[f] === undefined || body[f] === null || body[f] === '',
  );
  if (kosong.length) {
    throw new HttpError(400, `Field wajib belum diisi: ${kosong.join(', ')}`);
  }
}

// Menyimpan file yang dikirim Flutter dalam bentuk base64 ke folder
// uploads/, lalu mengembalikan path relatifnya untuk disimpan di tabel.
function simpanFileBase64(prefix, namaFile, dataBase64) {
  if (!dataBase64) return null;
  const ext = (path.extname(namaFile || '') || '.jpg').toLowerCase();
  const izin = ['.jpg', '.jpeg', '.png', '.webp'];
  if (!izin.includes(ext)) {
    throw new HttpError(400, 'Format file harus JPG, PNG, atau WebP.');
  }
  const buffer = Buffer.from(dataBase64, 'base64');
  if (buffer.length > 5 * 1024 * 1024) {
    throw new HttpError(400, 'Ukuran file maksimal 5 MB.');
  }
  fs.mkdirSync(UPLOAD_DIR, { recursive: true });
  const nama = `${prefix}_${Date.now()}${ext}`;
  fs.writeFileSync(path.join(UPLOAD_DIR, nama), buffer);
  return `uploads/${nama}`;
}

// Menghapus file upload lama (misalnya saat bukti pembayaran diganti).
function hapusFile(relPath) {
  if (!relPath) return;
  const full = path.join(__dirname, '..', relPath);
  if (full.startsWith(UPLOAD_DIR) && fs.existsSync(full)) fs.unlinkSync(full);
}

module.exports = { asyncHandler, HttpError, wajib, simpanFileBase64, hapusFile };
