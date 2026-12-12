import '../data/local/draf_dao.dart';
import '../models/models.dart';

/// Mengelola draf pemesanan di SQLite (penyimpanan internal).
class DrafService {
  const DrafService();

  final _dao = const DrafDao();

  /// CREATE: dipanggil dari Detail Car ("Lanjutkan Pemesanan") dan
  /// My Bookings ("Sewa Lagi").
  Future<DrafPemesanan> buatDari(Mobil mobil) =>
      _dao.buat(DrafPemesanan.baru(mobil));

  /// READ: draf yang sedang disusun (null jika belum ada).
  Future<DrafPemesanan?> aktif() => _dao.ambilAktif();

  /// UPDATE: menyimpan perubahan draf.
  Future<DrafPemesanan> ubah(DrafPemesanan draf) => _dao.ubah(draf);

  /// UPDATE: mengganti mobil. Hasil kecocokan lama tidak berlaku lagi
  /// karena pelatnya berbeda, jadi dihapus dan dihitung ulang.
  Future<DrafPemesanan> gantiKendaraan(DrafPemesanan draf, Mobil mobilBaru) async {
    final hasil = await _dao.ubah(draf.copyWith(mobil: mobilBaru));
    return _dao.simpanKecocokan(hasil.idDraf!, const []);
  }

  /// UPDATE: menyimpan hasil cek kecocokan ke tabel draf_detail_kecocokan.
  Future<DrafPemesanan> simpanKecocokan(
    DrafPemesanan draf,
    List<DetailKecocokan> hasil,
  ) => _dao.simpanKecocokan(draf.idDraf!, hasil);

  /// DELETE: menghapus draf.
  Future<void> hapus(DrafPemesanan draf) => _dao.hapus(draf.idDraf!);
}
