import 'package:flutter/foundation.dart';

import '../data/local/sesi_dao.dart';
import '../models/pengguna.dart';
import 'api_service.dart';

/// Mengatur akun: Register & Login ke MySQL (external), lalu menyimpan
/// sesi login di SQLite (internal) supaya tetap masuk saat aplikasi dibuka
/// kembali.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final _sesi = const SesiDao();

  /// Akun yang sedang login. Widget bisa "mendengarkan" perubahan ini.
  final ValueNotifier<Pengguna?> penggunaAktif = ValueNotifier(null);

  Pengguna? get pengguna => penggunaAktif.value;
  bool get sudahLogin => penggunaAktif.value != null;

  /// READ (internal): dipanggil sekali di main() saat aplikasi dibuka.
  Future<void> muatSesi() async {
    try {
      penggunaAktif.value = await _sesi.ambil();
    } catch (e) {
      debugPrint('Gagal membaca sesi lokal: $e');
    }
  }

  /// CREATE (external): mendaftarkan akun baru ke tabel `pengguna`.
  Future<Pengguna> register({
    required String nama,
    required String email,
    required String noTelepon,
    required String kataSandi,
  }) async {
    final json = await ApiService.panggil(
      (api) => api.register({
        'nama': nama,
        'email': email,
        'no_telepon': noTelepon,
        'kata_sandi': kataSandi,
      }),
    );
    return Pengguna.fromJson(json);
  }

  /// READ (external) lalu CREATE (internal): login dan simpan sesi.
  Future<Pengguna> login(String email, String kataSandi) async {
    final json = await ApiService.panggil(
      (api) => api.login({'email': email, 'kata_sandi': kataSandi}),
    );
    final akun = Pengguna.fromJson(json);
    await _sesi.simpan(akun);
    penggunaAktif.value = akun;
    return akun;
  }

  /// DELETE (internal): keluar dari akun.
  Future<void> logout() async {
    await _sesi.hapus();
    penggunaAktif.value = null;
  }
}
