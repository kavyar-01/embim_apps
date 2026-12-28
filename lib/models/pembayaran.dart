import '../utils/format.dart';
import 'metode_pembayaran.dart';

/// Kelas Pembayaran (class diagram) / tabel `pembayaran` (TRD).
class Pembayaran {
  const Pembayaran({
    required this.idPembayaran,
    required this.idPemesanan,
    required this.metode,
    required this.jumlah,
    this.buktiPembayaran,
    this.tanggalBayar,
    this.isLunas = false,
  });

  final int idPembayaran;
  final int idPemesanan;
  final MetodePembayaran metode;
  final int jumlah;
  final String? buktiPembayaran; // path file di server, mis. uploads/bukti_1.png
  final DateTime? tanggalBayar;
  final bool isLunas;

  bool get punyaBukti => buktiPembayaran != null && buktiPembayaran!.isNotEmpty;

  factory Pembayaran.fromJson(Map<String, dynamic> json) => Pembayaran(
    idPembayaran: keInt(json['id_pembayaran']),
    idPemesanan: keInt(json['id_pemesanan']),
    metode: MetodePembayaran.fromJson(json),
    jumlah: keInt(json['jumlah']),
    buktiPembayaran: json['bukti_pembayaran'] as String?,
    tanggalBayar: json['tanggal_bayar'] == null
        ? null
        : parseTanggal(json['tanggal_bayar'] as String),
    isLunas: json['status_bayar'] == 'lunas',
  );
}
