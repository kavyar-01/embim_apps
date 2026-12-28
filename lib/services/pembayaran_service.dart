import '../models/models.dart';
import 'api_service.dart';
import 'file_service.dart';

/// Update dan Delete bukti pembayaran di MySQL (Payment Proof 1 & 2).
class PembayaranService {
  const PembayaranService();

  /// READ
  Future<Pembayaran> detail(int idPembayaran) async {
    final json = await ApiService.panggil((api) => api.detailPembayaran(idPembayaran));
    return Pembayaran.fromJson(json);
  }

  /// UPDATE: mengunggah / mengganti bukti, status menjadi lunas.
  Future<Pembayaran> unggahBukti(int idPembayaran, BerkasGambar bukti) async {
    final json = await ApiService.panggil(
      (api) => api.unggahBukti(idPembayaran, {
        'nama_file': bukti.nama,
        'data_base64': bukti.base64,
      }),
    );
    return Pembayaran.fromJson(json);
  }

  /// DELETE: menghapus bukti, status kembali menunggu.
  Future<Pembayaran> hapusBukti(int idPembayaran) async {
    final json = await ApiService.panggil((api) => api.hapusBukti(idPembayaran));
    return Pembayaran.fromJson(json);
  }
}
