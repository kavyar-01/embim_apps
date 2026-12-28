import '../models/models.dart';
import 'api_service.dart';

/// CRUD ulasan di MySQL (tombol "Beri Ulasan" di My Bookings).
class UlasanService {
  const UlasanService();

  /// CREATE jika ulasan belum ada, UPDATE jika sudah ada.
  Future<Ulasan> simpan(Ulasan ulasan) async {
    final json = await ApiService.panggil(
      (api) => ulasan.idUlasan == null
          ? api.buatUlasan(ulasan.toJson())
          : api.ubahUlasan(ulasan.idUlasan!, ulasan.toJson()),
    );
    return Ulasan.fromJson(json);
  }

  /// DELETE
  Future<void> hapus(int idUlasan) async {
    await ApiService.panggil((api) => api.hapusUlasan(idUlasan));
  }
}
