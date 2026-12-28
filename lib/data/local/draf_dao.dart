import '../../models/models.dart';
import '../../utils/format.dart';
import 'local_database.dart';

/// CRUD tabel SQLite `draf_pemesanan` dan `draf_detail_kecocokan`
/// (penyimpanan internal).
class DrafDao {
  const DrafDao();

  static const _tabel = 'draf_pemesanan';
  static const _tabelKecocokan = 'draf_detail_kecocokan';

  /// CREATE: membuat draf baru. Draf lama dihapus dulu karena aplikasi
  /// hanya menyusun satu pemesanan dalam satu waktu.
  Future<DrafPemesanan> buat(DrafPemesanan draf) async {
    final db = await LocalDatabase.instance.database;
    final id = await db.transaction((txn) async {
      await txn.delete(_tabel); // draf_detail_kecocokan ikut terhapus (CASCADE)
      return txn.insert(_tabel, {
        ...draf.toMap(),
        'dibuat_pada': DateTime.now().toIso8601String(),
      });
    });
    return (await ambil(id))!;
  }

  /// READ: draf aktif (yang terakhir dibuat) beserta hasil kecocokannya.
  Future<DrafPemesanan?> ambilAktif() async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query(_tabel, orderBy: 'id_draf DESC', limit: 1);
    if (rows.isEmpty) return null;
    return ambil(keInt(rows.first['id_draf']));
  }

  /// READ: draf berdasarkan id.
  Future<DrafPemesanan?> ambil(int idDraf) async {
    final db = await LocalDatabase.instance.database;
    final rows = await db.query(
      _tabel,
      where: 'id_draf = ?',
      whereArgs: [idDraf],
    );
    if (rows.isEmpty) return null;
    final kecocokan = await db.query(
      _tabelKecocokan,
      where: 'id_draf = ?',
      whereArgs: [idDraf],
      orderBy: 'tanggal, id_area',
    );
    return DrafPemesanan.fromMap(
      rows.first,
      detailKecocokan: kecocokan.map(DetailKecocokan.fromMap).toList(),
    );
  }

  /// UPDATE: menyimpan perubahan draf (tujuan, tanggal, mobil, centang, dll).
  Future<DrafPemesanan> ubah(DrafPemesanan draf) async {
    final db = await LocalDatabase.instance.database;
    await db.update(
      _tabel,
      draf.toMap(),
      where: 'id_draf = ?',
      whereArgs: [draf.idDraf],
    );
    return (await ambil(draf.idDraf!))!;
  }

  /// UPDATE: mengganti seluruh hasil cek kecocokan milik draf.
  Future<DrafPemesanan> simpanKecocokan(
    int idDraf,
    List<DetailKecocokan> hasil,
  ) async {
    final db = await LocalDatabase.instance.database;
    await db.transaction((txn) async {
      await txn.delete(_tabelKecocokan, where: 'id_draf = ?', whereArgs: [idDraf]);
      for (final item in hasil) {
        await txn.insert(_tabelKecocokan, {
          'id_draf': idDraf,
          'id_area': item.idArea,
          'nama_area': item.namaArea,
          'kota': item.kota,
          'tanggal': tanggalSql(item.tanggal),
          'status_kecocokan': item.status.nilaiDb,
        });
      }
    });
    return (await ambil(idDraf))!;
  }

  /// DELETE: menghapus draf (saat dibatalkan atau setelah dikirim ke MySQL).
  Future<void> hapus(int idDraf) async {
    final db = await LocalDatabase.instance.database;
    await db.delete(_tabel, where: 'id_draf = ?', whereArgs: [idDraf]);
  }
}
