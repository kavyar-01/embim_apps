import '../utils/format.dart';

/// Kelas Pengguna (class diagram) / tabel `pengguna` (TRD).
/// Kata sandi tidak disimpan di objek ini: hash-nya hanya ada di MySQL.
class 
Pengguna {
  const Pengguna({
    required this.idPengguna,
    required this.nama,
    required this.email,
    required this.noTelepon,
  });

  final int idPengguna;
  final String nama;
  final String email;
  final String noTelepon;

  factory Pengguna.fromJson(Map<String, dynamic> json) => Pengguna(
    idPengguna: keInt(json['id_pengguna']),
    nama: json['nama'] as String,
    email: json['email'] as String,
    noTelepon: json['no_telepon'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id_pengguna': idPengguna,
    'nama': nama,
    'email': email,
    'no_telepon': noTelepon,
  };

  /// Nama depan untuk header, contoh "Wibi Raouf" -> "Wibi".
  String get namaDepan => nama.trim().split(' ').first;
}
