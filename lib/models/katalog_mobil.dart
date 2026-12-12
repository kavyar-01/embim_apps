import '../services/mobil_service.dart';
import 'mobil.dart';

/// Kelas KatalogMobil (class diagram): menampung daftar mobil hasil
/// pencarian beserta filter yang sedang dipakai di halaman Car Catalog.
/// Relasi agregasi: KatalogMobil ◇— Mobil (data mobil tetap ada di MySQL
/// walaupun katalog ini dibuang).
class KatalogMobil {
  KatalogMobil({MobilService service = const MobilService()}) : _service = service;

  final MobilService _service;

  List<Mobil> daftarMobil = [];
  String kataKunci = '';
  String filterBahanBakar = 'Semua';
  String filterTransmisi = 'Semua';
  String filterKursi = 'Semua';
  String filterPelat = 'Semua';
  int? hargaMin;
  int? hargaMax;

  String? _nilai(String filter) => filter == 'Semua' ? null : filter;

  /// READ dari MySQL dengan kata kunci dan seluruh filter aktif.
  Future<List<Mobil>> cariMobil() async {
    daftarMobil = await _service.daftar(
      cari: kataKunci.trim(),
      bahanBakar: _nilai(filterBahanBakar),
      transmisi: _nilai(filterTransmisi),
      kursi: int.tryParse(filterKursi.split(' ').first),
      pelat: _nilai(filterPelat)?.toLowerCase(),
      hargaMin: hargaMin,
      hargaMax: hargaMax,
    );
    return daftarMobil;
  }

  /// Mengatur ulang semua filter lalu membaca ulang data.
  Future<List<Mobil>> resetFilter() {
    kataKunci = '';
    filterBahanBakar = 'Semua';
    filterTransmisi = 'Semua';
    filterKursi = 'Semua';
    filterPelat = 'Semua';
    hargaMin = null;
    hargaMax = null;
    return cariMobil();
  }
}
