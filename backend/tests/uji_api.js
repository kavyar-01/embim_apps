// Uji otomatis semua CRUD API EMBIM.
// Cara pakai (API harus sudah jalan dengan `npm start` di terminal lain):
//   npm test
// Data uji (akun penguji_<waktu>@embim.test beserta pesanannya) dihapus lagi
// di akhir pengujian, jadi database tetap bersih.

const BASE = process.env.API_URL || 'http://localhost:3000/api';
const GAMBAR_PNG = // PNG 1x1 piksel, dipakai sebagai foto identitas & bukti bayar
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

let lulus = 0;
let gagal = 0;

async function panggil(method, path, body) {
  const res = await fetch(BASE + path, {
    method,
    headers: { 'Content-Type': 'application/json' },
    body: body ? JSON.stringify(body) : undefined,
  });
  const teks = await res.text();
  let data;
  try { data = JSON.parse(teks); } catch { data = teks; }
  return { status: res.status, data };
}

function cek(nama, kondisi, info = '') {
  if (kondisi) { lulus++; console.log(`  LULUS  ${nama}`); }
  else { gagal++; console.log(`  GAGAL  ${nama} ${info}`); }
}

const tgl = (tambahHari) => {
  const d = new Date();
  d.setDate(d.getDate() + tambahHari);
  return d.toISOString().slice(0, 10);
};

(async () => {
  console.log(`Menguji ${BASE}\n`);

  // ---------- Koneksi ----------
  console.log('Koneksi');
  try {
    const r = await panggil('GET', '');
    cek('API hidup & terhubung ke MySQL', r.status === 200, JSON.stringify(r.data));
  } catch (e) {
    console.log(`  GAGAL  API tidak bisa dihubungi (${e.message}). Jalankan dulu: npm start`);
    process.exit(1);
  }

  // ---------- Master data ----------
  console.log('\nData master');
  let r = await panggil('GET', '/mobil');
  cek('daftar mobil (13 data awal)', r.status === 200 && r.data.length >= 13, `dapat ${r.data.length}`);
  r = await panggil('GET', '/mobil?pelat=genap&transmisi=Manual');
  const genap = r.status === 200 && r.data.every((m) => Number(m.no_pelat.split(' ')[1].slice(-1)) % 2 === 0);
  cek('filter pelat genap + Manual', genap && r.data.length > 0, JSON.stringify(r.data.map((m) => m.no_pelat)));
  r = await panggil('GET', '/mobil?pelat=ganjil&bahan_bakar=Bensin');
  const ganjil = r.status === 200 && r.data.every((m) => Number(m.no_pelat.split(' ')[1].slice(-1)) % 2 === 1);
  cek('filter pelat ganjil + Bensin', ganjil && r.data.length > 0);
  r = await panggil('GET', '/mobil?cari=toyota&harga_max=800000');
  cek('cari + harga maksimum', r.status === 200 && r.data.every((m) => m.harga_per_hari <= 800000));
  r = await panggil('GET', '/mobil/1');
  const mobil = r.data;
  cek('detail mobil', r.status === 200 && mobil.id_mobil === 1);
  r = await panggil('GET', '/mobil/99999');
  cek('mobil tidak ada -> 404', r.status === 404);
  r = await panggil('GET', '/area');
  const area = r.data;
  cek('daftar area ganjil-genap', r.status === 200 && area.length >= 5);
  r = await panggil('GET', '/metode-pembayaran');
  const metode = r.data;
  cek('daftar metode pembayaran', r.status === 200 && metode.length >= 9);
  r = await panggil('GET', '/statistik');
  cek('statistik landing page', r.status === 200 && 'jumlah_mobil' in r.data);

  // ---------- Akun ----------
  console.log('\nAkun (Register / Login)');
  const email = `penguji_${Date.now()}@embim.test`;
  r = await panggil('POST', '/auth/register', {
    nama: 'Penguji Otomatis', email, no_telepon: '81200000000', kata_sandi: 'RahasiaKu123',
  });
  const pengguna = r.data;
  cek('register akun baru', r.status === 201 || r.status === 200, JSON.stringify(r.data));
  r = await panggil('POST', '/auth/register', {
    nama: 'Penguji Otomatis', email, no_telepon: '81200000000', kata_sandi: 'RahasiaKu123',
  });
  cek('email duplikat -> 409', r.status === 409);
  r = await panggil('POST', '/auth/login', { email, kata_sandi: 'salah-sandi-nya' });
  cek('sandi salah -> 401', r.status === 401);
  r = await panggil('POST', '/auth/login', { email, kata_sandi: 'RahasiaKu123' });
  cek('login berhasil', r.status === 200 && r.data.id_pengguna === pengguna.id_pengguna);
  r = await panggil('PUT', `/auth/pengguna/${pengguna.id_pengguna}`, { nama: 'Penguji Diubah', no_telepon: '81211111111' });
  cek('ubah profil', r.status === 200);

  // ---------- Pemesanan ----------
  console.log('\nPemesanan');
  const ambil = tgl(10);
  const kembali = tgl(12);
  const dataPesan = {
    id_pengguna: pengguna.id_pengguna,
    id_mobil: mobil.id_mobil,
    kota_asal: 'Bandung',
    tujuan: 'Jakarta Pusat',
    tanggal_ambil: ambil,
    tanggal_kembali: kembali,
    jam_mulai: '07:00',
    jam_selesai: '10:00',
    catatan: 'Uji otomatis',
    setuju_kecocokan: true,
    ingatkan: true,
    id_metode: metode[0].id_metode,
    nama_file_identitas: 'ktp.png',
    foto_identitas_base64: GAMBAR_PNG,
    detail_kecocokan: [
      { id_area: area[0].id_area, tanggal: ambil, status_kecocokan: 'sesuai' },
      { id_area: area[1].id_area, tanggal: kembali, status_kecocokan: 'tidak_sesuai' },
    ],
  };
  r = await panggil('POST', '/pemesanan', { ...dataPesan, tanggal_kembali: ambil });
  cek('tanggal kembali = tanggal ambil -> 400', r.status === 400);
  r = await panggil('POST', '/pemesanan', dataPesan);
  const pesanan = r.data;
  cek('buat pemesanan', r.status === 201, JSON.stringify(r.data));
  cek('total dihitung server (2 hari x harga)', pesanan.total_bayar === 2 * mobil.harga_per_hari, `${pesanan.total_bayar}`);
  cek('detail kecocokan tersimpan', (pesanan.detail_kecocokan || []).length === 2);
  cek('pembayaran dibuat "menunggu"', pesanan.status_bayar === 'menunggu');
  r = await panggil('GET', `/pemesanan?id_pengguna=${pengguna.id_pengguna}`);
  cek('daftar pesanan milik pengguna', r.status === 200 && r.data.length === 1);
  r = await panggil('PUT', `/pemesanan/${pesanan.id_pemesanan}`, { catatan: 'Catatan baru' });
  cek('ubah catatan', r.status === 200 && r.data.catatan === 'Catatan baru');

  // ---------- Pembayaran ----------
  console.log('\nPembayaran');
  const idBayar = pesanan.id_pembayaran;
  r = await panggil('PUT', `/pembayaran/${idBayar}`, { id_metode: metode[5].id_metode });
  cek('ganti metode pembayaran', r.status === 200);
  r = await panggil('PUT', `/pembayaran/${idBayar}/bukti`, { nama_file: 'bukti.png', data_base64: GAMBAR_PNG });
  cek('unggah bukti -> lunas', r.status === 200 && r.data.status_bayar === 'lunas', JSON.stringify(r.data));
  if (r.data.bukti_pembayaran) {
    const f = await fetch(BASE.replace(/\/api$/, '') + '/' + r.data.bukti_pembayaran);
    cek('file bukti bisa dibuka', f.status === 200);
  }
  r = await panggil('DELETE', `/pembayaran/${idBayar}/bukti`);
  cek('hapus bukti -> menunggu', r.status === 200 && r.data.status_bayar === 'menunggu');

  // ---------- Ulasan (butuh pesanan selesai) ----------
  console.log('\nUlasan');
  r = await panggil('POST', '/ulasan', { id_pemesanan: pesanan.id_pemesanan, rating: 5, komentar: 'Belum selesai' });
  cek('ulasan untuk pesanan belum selesai ditolak', r.status === 409 || r.status === 400);
  const lalu = { ...dataPesan, tanggal_ambil: tgl(-5), tanggal_kembali: tgl(-3), detail_kecocokan: [] };
  r = await panggil('POST', '/pemesanan', lalu);
  const pesananLalu = r.data;
  await panggil('PUT', `/pembayaran/${pesananLalu.id_pembayaran}/bukti`, { nama_file: 'b.png', data_base64: GAMBAR_PNG });
  r = await panggil('GET', `/pemesanan?id_pengguna=${pengguna.id_pengguna}`);
  const selesai = r.data.find((p) => p.id_pemesanan === pesananLalu.id_pemesanan);
  cek('pesanan lunas yang sudah lewat -> selesai', selesai && selesai.status === 'selesai', selesai && selesai.status);
  r = await panggil('POST', '/ulasan', { id_pemesanan: pesananLalu.id_pemesanan, rating: 7, komentar: 'Rating salah' });
  cek('rating 7 -> 400', r.status === 400);
  r = await panggil('POST', '/ulasan', { id_pemesanan: pesananLalu.id_pemesanan, rating: 4, komentar: 'Mobil bersih' });
  const ulasan = r.data;
  cek('buat ulasan', r.status === 201, JSON.stringify(r.data));
  r = await panggil('POST', '/ulasan', { id_pemesanan: pesananLalu.id_pemesanan, rating: 4, komentar: 'Lagi' });
  cek('ulasan ganda -> 409', r.status === 409);
  r = await panggil('PUT', `/ulasan/${ulasan.id_ulasan}`, { rating: 5, komentar: 'Mobil bersih sekali' });
  cek('ubah ulasan', r.status === 200 && r.data.rating === 5);
  r = await panggil('GET', '/ulasan/terbaru');
  cek('ulasan muncul di testimoni', r.data.some((u) => u.id_ulasan === ulasan.id_ulasan));
  r = await panggil('DELETE', `/ulasan/${ulasan.id_ulasan}`);
  cek('hapus ulasan', r.status === 200 || r.status === 204);

  // ---------- Batal & hapus ----------
  console.log('\nBatal & hapus');
  r = await panggil('DELETE', `/pemesanan/${pesanan.id_pemesanan}`);
  cek('hapus sebelum dibatalkan -> 409', r.status === 409);
  r = await panggil('PUT', `/pemesanan/${pesanan.id_pemesanan}`, { status: 'dibatalkan' });
  cek('batalkan pesanan', r.status === 200 && r.data.status === 'dibatalkan');
  r = await panggil('DELETE', `/pemesanan/${pesanan.id_pemesanan}`);
  cek('hapus pesanan dibatalkan', r.status === 200 || r.status === 204);
  r = await panggil('GET', `/pemesanan/${pesanan.id_pemesanan}`);
  cek('pesanan sudah tidak ada -> 404', r.status === 404);

  // ---------- Bersih-bersih: hapus akun uji (CASCADE ke pesanannya) ----------
  await panggil('DELETE', `/auth/pengguna/${pengguna.id_pengguna}`);

  console.log(`\nSelesai: ${lulus} lulus, ${gagal} gagal`);
  process.exit(gagal ? 1 : 0);
})();
