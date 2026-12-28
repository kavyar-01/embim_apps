import '../data/remote/dio_client.dart';
import '../data/remote/embim_api.dart';

/// Satu objek EmbimApi untuk seluruh aplikasi (dibuat sekali saja).
class ApiService {
  ApiService._();

  static final EmbimApi api = EmbimApi(DioClient.buat());

  /// Menjalankan pemanggilan API dan menerjemahkan error Dio menjadi
  /// ApiException dengan pesan berbahasa Indonesia.
  static Future<T> panggil<T>(Future<T> Function(EmbimApi api) aksi) async {
    try {
      return await aksi(api);
    } catch (e) {
      throw ApiException.dari(e);
    }
  }
}
