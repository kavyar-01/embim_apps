import '../models/models.dart';
import 'api_service.dart';

/// Data statistik untuk kotak biru di Landing Page.
class StatistikEmbim {
  const StatistikEmbim({
    required this.jumlahMobil,
    required this.jumlahPelanggan,
    this.ratingRataRata,
  });

  final int jumlahMobil;
  final int jumlahPelanggan;
  final double? ratingRataRata;
}

/// READ data master dari MySQL: mobil, area ganjil-genap, metode
/// pembayaran, statistik, dan ulasan terbaru.
class MobilService {
  const MobilService();

  /// Daftar mobil dengan filter (dipakai Car Catalog).
  Future<List<Mobil>> daftar({
    String? cari,
    String? bahanBakar,
    String? transmisi,
    int? kursi,
    String? pelat, // 'ganjil' / 'genap'
    int? hargaMin,
    int? hargaMax,
    int? kecuali,
  }) async {
    final rows = await ApiService.panggil(
      (api) => api.daftarMobil(
        cari: (cari == null || cari.isEmpty) ? null : cari,
        bahanBakar: bahanBakar,
        transmisi: transmisi,
        kursi: kursi,
        pelat: pelat,
        hargaMin: hargaMin,
        hargaMax: hargaMax,
        kecuali: kecuali,
      ),
    );
    return rows.map((e) => Mobil.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Mobil> detail(int idMobil) async {
    final json = await ApiService.panggil((api) => api.detailMobil(idMobil));
    return Mobil.fromJson(json);
  }

  /// Mobil dengan pelat kebalikan (alternatif di Detail Kecocokan).
  Future<List<Mobil>> alternatif(Mobil mobil, {int jumlah = 2}) async {
    final hasil = await daftar(
      pelat: mobil.isPelatGanjil() ? 'genap' : 'ganjil',
      kecuali: mobil.idMobil,
    );
    return hasil.where((m) => m.isTersedia()).take(jumlah).toList();
  }

  Future<List<AreaGanjilGenap>> daftarArea() async {
    final rows = await ApiService.panggil((api) => api.daftarArea());
    return rows
        .map((e) => AreaGanjilGenap.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<MetodePembayaran>> daftarMetodePembayaran() async {
    final rows = await ApiService.panggil((api) => api.daftarMetodePembayaran());
    return rows
        .map((e) => MetodePembayaran.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<StatistikEmbim> statistik() async {
    final json = await ApiService.panggil((api) => api.statistik());
    final rating = json['rating_rata_rata'];
    return StatistikEmbim(
      jumlahMobil: (json['jumlah_mobil'] as num).toInt(),
      jumlahPelanggan: (json['jumlah_pelanggan'] as num).toInt(),
      ratingRataRata: rating == null ? null : (rating as num).toDouble(),
    );
  }

  Future<List<Ulasan>> ulasanTerbaru() async {
    final rows = await ApiService.panggil((api) => api.ulasanTerbaru());
    return rows.map((e) => Ulasan.fromJson(e as Map<String, dynamic>)).toList();
  }
}
