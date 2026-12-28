import '../../models/pengguna.dart';
import 'local_database.dart';

/// CRUD tabel SQLite `sesi_pengguna` (penyimpanan internal).
/// Menyimpan akun yang sedang login supaya pengguna tidak perlu login
/// ulang setiap kali aplikasi dibuka.
class SesiDao {
  const SesiDao();

  static const _tabel = 'sesi_pengguna';

  /// CREATE / UPDATE: simpan akun yang berhasil login (hanya satu baris).
  Future<void> simpan(Pengguna pengguna) async {
    final db = await LocalDatabase.instance.database;
    await db.transaction((txn) async {
      await txn.delete(_tabel);
      await txn.insert(_tabel, {
        ...pengguna.toJson(),
        'login_pada': DateTime.now().toIso8601String(),
      });
    });
  }

  /// READ: ambil akun yang sedang login, null jika belum login.
  Future<Pengguna?> ambil() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query(_tabel, limit: 1);
    if (rows.isEmpty) return null;
    return Pengguna.fromJson(Map<String, dynamic>.from(rows.first));
  }

  /// DELETE: hapus sesi saat pengguna keluar (logout).
  Future<void> hapus() async {
    final db = await LocalDatabase.instance.database;
    await db.delete(_tabel);
  }
}
