import '../data/local/draf_dao.dart';
import '../data/local/notifikasi_dao.dart';
import '../models/models.dart';
import '../utils/format.dart';
import 'api_service.dart';
import 'file_service.dart';

/// CRUD pemesanan di MySQL (penyimpanan external) lewat API.
class PemesananService {
  const PemesananService();

  final _drafDao = const DrafDao();
  final _notifikasiDao = const NotifikasiDao();

  /// CREATE: mengirim draf (SQLite) ke MySQL sebagai pemesanan baru,
  /// lalu menyimpan jadwal notifikasi dan menghapus draf.
  Future<Pemesanan> konfirmasi({
    required DrafPemesanan draf,
    required Pengguna pengguna,
    required int idMetode,
    BerkasGambar? fotoIdentitas,
  }) async {
    final json = await ApiService.panggil(
      (api) => api.buatPemesanan({
        'id_pengguna': pengguna.idPengguna,
        'id_mobil': draf.mobil.idMobil,
        'kota_asal': draf.kotaAsal,
        'tujuan': draf.tujuan,
        'tanggal_ambil': tanggalSql(draf.tanggalAmbil),
        'tanggal_kembali': tanggalSql(draf.tanggalKembali),
        'jam_mulai': draf.jamMulai,
        'jam_selesai': draf.jamSelesai,
        'catatan': draf.catatan.trim().isEmpty ? null : draf.catatan.trim(),
        'setuju_kecocokan': draf.setujuKecocokan,
        'ingatkan': draf.ingatkan,
        'id_metode': idMetode,
        'detail_kecocokan': draf.detailKecocokan.map((d) => d.toJson()).toList(),
        'nama_file_identitas': fotoIdentitas?.nama,
        'foto_identitas_base64': fotoIdentitas?.base64,
      }),
    );
    final pemesanan = Pemesanan.fromJson(json);

    // Method notifikasi() dari class diagram → disimpan ke SQLite.
    await _notifikasiDao.simpanSemua(pemesanan.notifikasi());
    // Draf sudah tersimpan di MySQL, jadi salinan lokalnya dihapus.
    await _drafDao.hapus(draf.idDraf!);
    return pemesanan;
  }

  /// READ: semua pemesanan milik pengguna yang sedang login.
  Future<List<Pemesanan>> daftar(int idPengguna) async {
    final rows = await ApiService.panggil((api) => api.daftarPemesanan(idPengguna));
    return rows
        .map((e) => Pemesanan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// READ: satu pemesanan lengkap dengan detail kecocokannya.
  Future<Pemesanan> detail(int idPemesanan) async {
    final json = await ApiService.panggil((api) => api.detailPemesanan(idPemesanan));
    return Pemesanan.fromJson(json);
  }

  /// UPDATE: mengubah catatan pemesanan.
  Future<Pemesanan> ubahCatatan(int idPemesanan, String catatan) async {
    final json = await ApiService.panggil(
      (api) => api.ubahPemesanan(idPemesanan, {'catatan': catatan.trim()}),
    );
    return Pemesanan.fromJson(json);
  }

  /// UPDATE: membatalkan pemesanan (status → dibatalkan) dan menghapus
  /// pengingatnya di SQLite.
  Future<Pemesanan> batalkan(int idPemesanan) async {
    final json = await ApiService.panggil(
      (api) => api.ubahPemesanan(idPemesanan, {'status': 'dibatalkan'}),
    );
    await _notifikasiDao.hapusUntukPemesanan(idPemesanan);
    return Pemesanan.fromJson(json);
  }

  /// DELETE: menghapus riwayat pemesanan yang sudah dibatalkan.
  Future<void> hapus(int idPemesanan) async {
    await ApiService.panggil((api) => api.hapusPemesanan(idPemesanan));
    await _notifikasiDao.hapusUntukPemesanan(idPemesanan);
  }
}
