import '../utils/format.dart';

/// Kelas AreaGanjilGenap (class diagram) / tabel `area_ganjil_genap` (TRD).
class AreaGanjilGenap {
  const AreaGanjilGenap({
    required this.idArea,
    required this.namaArea,
    required this.kota,
    required this.jamMulai,
    required this.jamSelesai,
  });

  final int idArea;
  final String namaArea;
  final String kota;
  final String jamMulai; // "07:00:00"
  final String jamSelesai; // "10:00:00"

  factory AreaGanjilGenap.fromJson(Map<String, dynamic> json) =>
      AreaGanjilGenap(
        idArea: keInt(json['id_area']),
        namaArea: json['nama_area'] as String,
        kota: json['kota'] as String,
        jamMulai: json['jam_mulai'] as String,
        jamSelesai: json['jam_selesai'] as String,
      );

  /// Aturan ganjil-genap berlaku pada hari kerja (Senin–Jumat) dan saat
  /// jam berkendara beririsan dengan jam pembatasan area.
  bool isBerlaku(DateTime tanggal, String jamBerkendaraMulai, String jamBerkendaraSelesai) {
    final hariKerja = tanggal.weekday <= DateTime.friday;
    final mulai = menitDariJam(jamBerkendaraMulai);
    final selesai = menitDariJam(jamBerkendaraSelesai);
    final beririsan =
        mulai < menitDariJam(jamSelesai) && selesai > menitDariJam(jamMulai);
    return hariKerja && beririsan;
  }

  String get rentangJam => '${jamPendek(jamMulai)}–${jamPendek(jamSelesai)}';
}
