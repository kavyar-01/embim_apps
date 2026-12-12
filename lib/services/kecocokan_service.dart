import '../models/models.dart';
import 'draf_service.dart';
import 'mobil_service.dart';

/// Menghitung kecocokan ganjil-genap sebuah draf pemesanan.
/// Hasilnya disimpan ke SQLite (draf) lalu dikirim ke MySQL saat pemesanan
/// dikonfirmasi.
class KecocokanService {
  const KecocokanService();

  /// Satu baris hasil untuk setiap tanggal perjalanan × area yang dipilih.
  List<DetailKecocokan> hitung(DrafPemesanan draf, List<AreaGanjilGenap> semuaArea) {
    final areaDipilih = semuaArea
        .where((a) => draf.areaDipilih.contains(a.idArea))
        .toList();
    final digit = draf.mobil.digitAkhirPelat();

    return [
      for (final tanggal in draf.tanggalPerjalanan())
        for (final area in areaDipilih)
          DetailKecocokan(
            idArea: area.idArea,
            namaArea: area.namaArea,
            kota: area.kota,
            tanggal: tanggal,
            status: DetailKecocokan.tentukanStatus(
              digitPelat: digit,
              tanggal: tanggal,
              aturanBerlaku: area.isBerlaku(tanggal, draf.jamMulai, draf.jamSelesai),
            ),
          ),
    ];
  }
}

/// Menghitung ulang kecocokan lalu menyimpannya ke draf SQLite.
/// Dipakai Detail Kecocokan (saat dibuka) dan Review Pemesanan (saat
/// kendaraan diganti).
Future<DrafPemesanan> hitungDanSimpanKecocokan(DrafPemesanan draf) async {
  final area = await const MobilService().daftarArea(); // READ external
  final hasil = const KecocokanService().hitung(draf, area);
  return const DrafService().simpanKecocokan(draf, hasil); // UPDATE internal
}
