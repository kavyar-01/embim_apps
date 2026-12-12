import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'embim_api.g.dart';

/// PENYIMPANAN EXTERNAL: daftar endpoint REST API EMBIM (Node.js + MySQL).
///
/// Retrofit membaca anotasi @GET/@POST/@PUT/@DELETE di bawah ini lalu
/// membuat kode pemanggil Dio di file embim_api.g.dart.
/// Jika interface ini diubah, buat ulang file .g.dart dengan:
///   dart run build_runner build --delete-conflicting-outputs
@RestApi()
abstract class EmbimApi {
  factory EmbimApi(Dio dio, {String? baseUrl}) = _EmbimApi;

  // ===== Akun (tabel pengguna) =====
  @POST('/auth/register')
  Future<Map<String, dynamic>> register(@Body() Map<String, dynamic> body);

  @POST('/auth/login')
  Future<Map<String, dynamic>> login(@Body() Map<String, dynamic> body);

  @GET('/auth/pengguna/{id}')
  Future<Map<String, dynamic>> ambilPengguna(@Path('id') int id);

  @PUT('/auth/pengguna/{id}')
  Future<Map<String, dynamic>> ubahPengguna(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  // ===== Data master =====
  @GET('/mobil')
  Future<List<dynamic>> daftarMobil({
    @Query('cari') String? cari,
    @Query('bahan_bakar') String? bahanBakar,
    @Query('transmisi') String? transmisi,
    @Query('kursi') int? kursi,
    @Query('pelat') String? pelat,
    @Query('harga_min') int? hargaMin,
    @Query('harga_max') int? hargaMax,
    @Query('kecuali') int? kecuali,
  });

  @GET('/mobil/{id}')
  Future<Map<String, dynamic>> detailMobil(@Path('id') int id);

  @GET('/area')
  Future<List<dynamic>> daftarArea();

  @GET('/metode-pembayaran')
  Future<List<dynamic>> daftarMetodePembayaran();

  @GET('/statistik')
  Future<Map<String, dynamic>> statistik();

  @GET('/ulasan/terbaru')
  Future<List<dynamic>> ulasanTerbaru();

  // ===== Pemesanan (CRUD) =====
  @POST('/pemesanan')
  Future<Map<String, dynamic>> buatPemesanan(@Body() Map<String, dynamic> body);

  @GET('/pemesanan')
  Future<List<dynamic>> daftarPemesanan(@Query('id_pengguna') int idPengguna);

  @GET('/pemesanan/{id}')
  Future<Map<String, dynamic>> detailPemesanan(@Path('id') int id);

  @PUT('/pemesanan/{id}')
  Future<Map<String, dynamic>> ubahPemesanan(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/pemesanan/{id}')
  Future<Map<String, dynamic>> hapusPemesanan(@Path('id') int id);

  // ===== Pembayaran =====
  @GET('/pembayaran/{id}')
  Future<Map<String, dynamic>> detailPembayaran(@Path('id') int id);

  @PUT('/pembayaran/{id}')
  Future<Map<String, dynamic>> ubahMetodePembayaran(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @PUT('/pembayaran/{id}/bukti')
  Future<Map<String, dynamic>> unggahBukti(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/pembayaran/{id}/bukti')
  Future<Map<String, dynamic>> hapusBukti(@Path('id') int id);

  // ===== Ulasan (CRUD) =====
  @POST('/ulasan')
  Future<Map<String, dynamic>> buatUlasan(@Body() Map<String, dynamic> body);

  @PUT('/ulasan/{id}')
  Future<Map<String, dynamic>> ubahUlasan(
    @Path('id') int id,
    @Body() Map<String, dynamic> body,
  );

  @DELETE('/ulasan/{id}')
  Future<Map<String, dynamic>> hapusUlasan(@Path('id') int id);
}
