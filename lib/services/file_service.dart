import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../data/remote/dio_client.dart';

/// Gambar yang dipilih pengguna (foto KTP atau bukti pembayaran).
class BerkasGambar {
  const BerkasGambar({required this.nama, required this.bytes});

  final String nama;
  final Uint8List bytes;

  /// Isi file dalam bentuk base64 untuk dikirim ke API lewat JSON.
  String get base64 => base64Encode(bytes);
}

class FileService {
  const FileService();

  static const _maksimal = 5 * 1024 * 1024; // 5 MB
  static const _ekstensi = ['jpg', 'jpeg', 'png', 'webp'];

  /// Membuka galeri / file explorer dan mengembalikan gambar yang dipilih.
  /// Mengembalikan null jika pengguna batal memilih.
  Future<BerkasGambar?> pilihGambar() async {
    final hasil = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: _ekstensi,
      withData: true, // supaya bytes tersedia di Android maupun Chrome
    );
    if (hasil == null || hasil.files.isEmpty) return null;

    final file = hasil.files.first;
    if (file.bytes == null) {
      throw const ApiException('File tidak bisa dibaca. Coba pilih file lain.');
    }
    if (file.size > _maksimal) {
      throw const ApiException('Ukuran file maksimal 5 MB.');
    }
    return BerkasGambar(nama: file.name, bytes: file.bytes!);
  }
}
