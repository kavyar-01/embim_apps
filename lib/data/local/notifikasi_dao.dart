import '../../models/notifikasi.dart';
import 'local_database.dart';

/// CRUD tabel SQLite `notifikasi` (penyimpanan internal).
class NotifikasiDao {
  const NotifikasiDao();

  static const _tabel = 'notifikasi';

  /// CREATE: menyimpan jadwal pengingat dari Pemesanan.notifikasi().
  Future<void> simpanSemua(List<Notifikasi> daftar) async {
    final db = await LocalDatabase.instance.database;
    final batch = db.batch();
    for (final n in daftar) {
      batch.insert(_tabel, n.toMap());
    }
    await batch.commit(noResult: true);
  }

  /// READ: semua pengingat, yang paling dekat waktunya di atas.
  Future<List<Notifikasi>> ambilSemua() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query(_tabel, orderBy: 'waktu_kirim ASC');
    return rows.map(Notifikasi.fromMap).toList();
  }

  /// UPDATE: tandai pengingat sudah dibaca.
  Future<void> tandaiDibaca(int idNotifikasi) async {
    final db = await LocalDatabase.instance.database;
    await db.update(
      _tabel,
      {'sudah_dibaca': 1},
      where: 'id_notifikasi = ?',
      whereArgs: [idNotifikasi],
    );
  }

  /// DELETE: hapus satu pengingat.
  Future<void> hapus(int idNotifikasi) async {
    final db = await LocalDatabase.instance.database;
    await db.delete(_tabel, where: 'id_notifikasi = ?', whereArgs: [idNotifikasi]);
  }

  /// DELETE: hapus pengingat milik pesanan tertentu (mis. saat dibatalkan).
  Future<void> hapusUntukPemesanan(int idPemesanan) async {
    final db = await LocalDatabase.instance.database;
    await db.delete(_tabel, where: 'id_pemesanan = ?', whereArgs: [idPemesanan]);
  }
}
