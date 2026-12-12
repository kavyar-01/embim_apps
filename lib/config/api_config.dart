import 'package:flutter/foundation.dart';

/// Alamat server API EMBIM (Node.js + MySQL) yang berjalan di laptop.
///
/// - Chrome (Flutter Web)      : http://localhost:3000/api
/// - Emulator Android          : http://10.0.2.2:3000/api
///   (10.0.2.2 adalah alamat laptop jika dilihat dari dalam emulator)
/// - HP Android asli (satu WiFi dengan laptop): isi [alamatLaptop] dengan
///   IP laptop, misalnya '192.168.1.5'. Cek IP lewat perintah `ipconfig`.
///
/// Alamat juga bisa diganti saat menjalankan aplikasi tanpa mengubah kode:
/// flutter run --dart-define=API_URL=http://192.168.1.5:3000/api
class ApiConfig {
  ApiConfig._();

  static const int port = 3000;

  /// Kosongkan jika memakai Chrome atau emulator.
  static const String alamatLaptop = '';

  static const String _dariDartDefine = String.fromEnvironment('API_URL');

  /// Alamat dasar seluruh endpoint, contoh: http://localhost:3000/api
  static String get baseUrl {
    if (_dariDartDefine.isNotEmpty) return _dariDartDefine;
    if (alamatLaptop.isNotEmpty) return 'http://$alamatLaptop:$port/api';
    if (kIsWeb) return 'http://localhost:$port/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:$port/api';
    }
    return 'http://localhost:$port/api';
  }

  /// Alamat server tanpa "/api", dipakai untuk menampilkan file upload.
  static String get hostUrl => baseUrl.replaceFirst(RegExp(r'/api/?$'), '');

  /// URL lengkap untuk file hasil upload, contoh: uploads/bukti_123.png
  static String fileUrl(String pathRelatif) => '$hostUrl/$pathRelatif';
}
