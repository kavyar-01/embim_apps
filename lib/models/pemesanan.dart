import '../utils/format.dart';
import 'detail_kecocokan.dart';
import 'metode_pembayaran.dart';
import 'mobil.dart';
import 'notifikasi.dart';
import 'pembayaran.dart';
import 'ulasan.dart';

/// Enumerasi StatusPemesanan (class diagram), sama dengan ENUM kolom
/// `status` di tabel `pemesanan`.
enum StatusPemesanan {
  terkonfirmasi,
  berlangsung,
  selesai,
  dibatalkan;

  static StatusPemesanan dariDb(String nilai) => StatusPemesanan.values
      .firstWhere((s) => s.name == nilai, orElse: () => terkonfirmasi);
}

/// Perhitungan yang dipakai bersama oleh Pemesanan (MySQL) dan
/// DrafPemesanan (SQLite): durasi, total, dan jadwal notifikasi.
mixin PerhitunganSewa {
  Mobil get mobil;
  DateTime get tanggalAmbil;
  DateTime get tanggalKembali;
  String get jamMulai;

  /// Lama sewa dalam hari (13 Mei → 15 Mei = 2 hari).
  int hitungDurasi() {
    final awal = DateTime.utc(tanggalAmbil.year, tanggalAmbil.month, tanggalAmbil.day);
    final akhir = DateTime.utc(tanggalKembali.year, tanggalKembali.month, tanggalKembali.day);
    return akhir.difference(awal).inDays;
  }

  int hitungTotal() => hitungDurasi() * mobil.hargaPerHari;

  /// Semua tanggal yang dilalui perjalanan (termasuk tanggal kembali).
  List<DateTime> tanggalPerjalanan() => [
    for (var i = 0; i <= hitungDurasi(); i++)
      DateTime(tanggalAmbil.year, tanggalAmbil.month, tanggalAmbil.day + i),
  ];

  /// Waktu berangkat = tanggal ambil + jam mulai berkendara.
  DateTime get waktuBerangkat {
    final menit = menitDariJam(jamMulai);
    return DateTime(
      tanggalAmbil.year,
      tanggalAmbil.month,
      tanggalAmbil.day,
      menit ~/ 60,
      menit % 60,
    );
  }
}

/// Kelas Pemesanan (class diagram) / tabel `pemesanan` (TRD).
/// Data diambil dari API MySQL beserta mobil, pembayaran, dan ulasannya.
class Pemesanan with PerhitunganSewa {
  Pemesanan({
    required this.idPemesanan,
    required this.idPengguna,
    required this.mobil,
    required this.kotaAsal,
    required this.tujuan,
    required this.tanggalAmbil,
    required this.tanggalKembali,
    required this.jamMulai,
    required this.jamSelesai,
    required this.status,
    required this.totalBayar,
    this.catatan,
    this.fotoIdentitas,
    this.setujuKecocokan = false,
    this.ingatkan = false,
    this.denda = 0,
    this.dataPembayaran,
    this.dataUlasan,
    this.detailKecocokan = const [],
  });

  final int idPemesanan;
  final int idPengguna;
  @override
  final Mobil mobil;
  final String kotaAsal;
  final String tujuan;
  @override
  final DateTime tanggalAmbil;
  @override
  final DateTime tanggalKembali;
  @override
  final String jamMulai;
  final String jamSelesai;
  final StatusPemesanan status;
  final int totalBayar;
  final String? catatan;
  final String? fotoIdentitas;
  final bool setujuKecocokan;
  final bool ingatkan;
  final int denda;
  final Pembayaran? dataPembayaran;
  final Ulasan? dataUlasan;
  final List<DetailKecocokan> detailKecocokan;

  /// Nomor yang tampil di aplikasi, contoh 7 -> "#0007".
  String get nomor => '#${idPemesanan.toString().padLeft(4, '0')}';

  bool get isLunas => dataPembayaran?.isLunas ?? false;
  bool get bisaDibatalkan => status == StatusPemesanan.terkonfirmasi;
  bool get bisaDihapus => status == StatusPemesanan.dibatalkan;
  bool get bisaDiulas => status == StatusPemesanan.selesai;

  // ===== Method tambahan sesuai revisi class diagram =====

  /// pembayaran(): membuat objek Pembayaran untuk pemesanan ini dengan
  /// jumlah sesuai total sewa. Disimpan ke MySQL oleh PembayaranService.
  Pembayaran pembayaran(MetodePembayaran metode) => Pembayaran(
    idPembayaran: dataPembayaran?.idPembayaran ?? 0,
    idPemesanan: idPemesanan,
    metode: metode,
    jumlah: hitungTotal(),
  );

  /// ulasan(): membuat objek Ulasan untuk pemesanan ini.
  /// Disimpan ke MySQL oleh UlasanService (Create/Update).
  Ulasan ulasan({required int rating, required String komentar}) => Ulasan(
    idUlasan: dataUlasan?.idUlasan,
    idPemesanan: idPemesanan,
    rating: rating,
    komentar: komentar.trim(),
  );

  /// notifikasi(): jadwal pengingat H-1 dan 60 menit sebelum berangkat.
  /// Disimpan ke SQLite oleh NotifikasiDao jika [ingatkan] bernilai true.
  List<Notifikasi> notifikasi() {
    if (!ingatkan) return const [];
    final berangkat = waktuBerangkat;
    return [
      Notifikasi(
        idPemesanan: idPemesanan,
        judul: 'Besok berangkat dengan ${mobil.nama}',
        pesan: 'Pemesanan $nomor dimulai ${formatTanggal(tanggalAmbil)} '
            'pukul ${jamPendek(jamMulai)} menuju $tujuan.',
        waktuKirim: berangkat.subtract(const Duration(days: 1)),
      ),
      Notifikasi(
        idPemesanan: idPemesanan,
        judul: '60 menit lagi berangkat',
        pesan: 'Siapkan identitas. ${mobil.nama} (${mobil.noPelat}) '
            'siap digunakan pukul ${jamPendek(jamMulai)}.',
        waktuKirim: berangkat.subtract(const Duration(minutes: 60)),
      ),
    ];
  }

  factory Pemesanan.fromJson(Map<String, dynamic> json) {
    final adaPembayaran = json['id_pembayaran'] != null;
    final adaUlasan = json['id_ulasan'] != null;
    return Pemesanan(
      idPemesanan: keInt(json['id_pemesanan']),
      idPengguna: keInt(json['id_pengguna']),
      mobil: Mobil.fromJson(json),
      kotaAsal: json['kota_asal'] as String? ?? '-',
      tujuan: json['tujuan'] as String? ?? '-',
      tanggalAmbil: parseTanggal(json['tanggal_ambil'] as String),
      tanggalKembali: parseTanggal(json['tanggal_kembali'] as String),
      jamMulai: json['jam_mulai'] as String? ?? '07:00:00',
      jamSelesai: json['jam_selesai'] as String? ?? '10:00:00',
      status: StatusPemesanan.dariDb(json['status'] as String? ?? ''),
      totalBayar: keInt(json['total_bayar']),
      catatan: json['catatan'] as String?,
      fotoIdentitas: json['foto_identitas'] as String?,
      setujuKecocokan: keBool(json['setuju_kecocokan']),
      ingatkan: keBool(json['ingatkan']),
      denda: keInt(json['denda']),
      dataPembayaran: adaPembayaran ? Pembayaran.fromJson(json) : null,
      dataUlasan: adaUlasan
          ? Ulasan(
              idUlasan: keInt(json['id_ulasan']),
              idPemesanan: keInt(json['id_pemesanan']),
              rating: keInt(json['rating']),
              komentar: json['komentar'] as String? ?? '',
              tanggal: json['tanggal_ulasan'] == null
                  ? null
                  : parseTanggal(json['tanggal_ulasan'] as String),
            )
          : null,
      detailKecocokan: [
        for (final item in (json['detail_kecocokan'] as List<dynamic>? ?? const []))
          DetailKecocokan.fromJson(item as Map<String, dynamic>),
      ],
    );
  }
}
