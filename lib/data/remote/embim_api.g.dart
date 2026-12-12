// Implementasi EmbimApi (Retrofit) dengan format yang sama seperti hasil
// retrofit_generator. File ini ditulis manual supaya proyek bisa langsung
// dijalankan tanpa build_runner; jika `dart run build_runner build -d`
// dijalankan, file ini akan ditimpa dengan versi hasil generator.
// Isinya: setiap method mengirim request ke API lewat Dio.

part of 'embim_api.dart';

class _EmbimApi implements EmbimApi {
  _EmbimApi(this._dio, {this.baseUrl});

  final Dio _dio;

  String? baseUrl;

  String _url(String path) => '${baseUrl ?? _dio.options.baseUrl}$path';

  Future<Map<String, dynamic>> _objek(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
  }) async {
    query?.removeWhere((key, value) => value == null);
    final result = await _dio.request<Map<String, dynamic>>(
      _url(path),
      data: data,
      queryParameters: query,
      options: Options(method: method),
    );
    return result.data!;
  }

  Future<List<dynamic>> _daftar(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    query?.removeWhere((key, value) => value == null);
    final result = await _dio.request<List<dynamic>>(
      _url(path),
      queryParameters: query,
      options: Options(method: 'GET'),
    );
    return result.data!;
  }

  // ===== Akun =====
  @override
  Future<Map<String, dynamic>> register(Map<String, dynamic> body) =>
      _objek('POST', '/auth/register', data: body);

  @override
  Future<Map<String, dynamic>> login(Map<String, dynamic> body) =>
      _objek('POST', '/auth/login', data: body);

  @override
  Future<Map<String, dynamic>> ambilPengguna(int id) =>
      _objek('GET', '/auth/pengguna/$id');

  @override
  Future<Map<String, dynamic>> ubahPengguna(
    int id,
    Map<String, dynamic> body,
  ) => _objek('PUT', '/auth/pengguna/$id', data: body);

  // ===== Data master =====
  @override
  Future<List<dynamic>> daftarMobil({
    String? cari,
    String? bahanBakar,
    String? transmisi,
    int? kursi,
    String? pelat,
    int? hargaMin,
    int? hargaMax,
    int? kecuali,
  }) => _daftar(
    '/mobil',
    query: <String, dynamic>{
      'cari': cari,
      'bahan_bakar': bahanBakar,
      'transmisi': transmisi,
      'kursi': kursi,
      'pelat': pelat,
      'harga_min': hargaMin,
      'harga_max': hargaMax,
      'kecuali': kecuali,
    },
  );

  @override
  Future<Map<String, dynamic>> detailMobil(int id) =>
      _objek('GET', '/mobil/$id');

  @override
  Future<List<dynamic>> daftarArea() => _daftar('/area');

  @override
  Future<List<dynamic>> daftarMetodePembayaran() =>
      _daftar('/metode-pembayaran');

  @override
  Future<Map<String, dynamic>> statistik() => _objek('GET', '/statistik');

  @override
  Future<List<dynamic>> ulasanTerbaru() => _daftar('/ulasan/terbaru');

  // ===== Pemesanan =====
  @override
  Future<Map<String, dynamic>> buatPemesanan(Map<String, dynamic> body) =>
      _objek('POST', '/pemesanan', data: body);

  @override
  Future<List<dynamic>> daftarPemesanan(int idPengguna) => _daftar(
    '/pemesanan',
    query: <String, dynamic>{'id_pengguna': idPengguna},
  );

  @override
  Future<Map<String, dynamic>> detailPemesanan(int id) =>
      _objek('GET', '/pemesanan/$id');

  @override
  Future<Map<String, dynamic>> ubahPemesanan(
    int id,
    Map<String, dynamic> body,
  ) => _objek('PUT', '/pemesanan/$id', data: body);

  @override
  Future<Map<String, dynamic>> hapusPemesanan(int id) =>
      _objek('DELETE', '/pemesanan/$id');

  // ===== Pembayaran =====
  @override
  Future<Map<String, dynamic>> detailPembayaran(int id) =>
      _objek('GET', '/pembayaran/$id');

  @override
  Future<Map<String, dynamic>> ubahMetodePembayaran(
    int id,
    Map<String, dynamic> body,
  ) => _objek('PUT', '/pembayaran/$id', data: body);

  @override
  Future<Map<String, dynamic>> unggahBukti(
    int id,
    Map<String, dynamic> body,
  ) => _objek('PUT', '/pembayaran/$id/bukti', data: body);

  @override
  Future<Map<String, dynamic>> hapusBukti(int id) =>
      _objek('DELETE', '/pembayaran/$id/bukti');

  // ===== Ulasan =====
  @override
  Future<Map<String, dynamic>> buatUlasan(Map<String, dynamic> body) =>
      _objek('POST', '/ulasan', data: body);

  @override
  Future<Map<String, dynamic>> ubahUlasan(
    int id,
    Map<String, dynamic> body,
  ) => _objek('PUT', '/ulasan/$id', data: body);

  @override
  Future<Map<String, dynamic>> hapusUlasan(int id) =>
      _objek('DELETE', '/ulasan/$id');
}
