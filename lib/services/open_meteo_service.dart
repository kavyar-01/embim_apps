import 'package:dio/dio.dart';

import '../models/cuaca.dart';

class OpenMeteoService {
  OpenMeteoService()
    : _dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 20),
          headers: const {'Accept': 'application/json'},
        ),
      );

  final Dio _dio;

  Future<List<LokasiCuaca>> cariLokasi(String nama) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://geocoding-api.open-meteo.com/v1/search',
        queryParameters: {
          'name': nama.trim(),
          'count': 5,
          'language': 'id',
          'format': 'json',
          'countryCode': 'ID',
        },
      );
      final results = response.data?['results'];
      if (results == null) return const [];
      if (results is! List) {
        throw const OpenMeteoException('Respons pencarian lokasi tidak valid.');
      }
      return results
          .whereType<Map>()
          .map((item) => LokasiCuaca.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    } on DioException {
      throw const OpenMeteoException(
        'Tidak dapat mencari kota. Periksa koneksi internet lalu coba lagi.',
      );
    }
  }

  Future<List<CuacaHarian>> prakiraan(LokasiCuaca lokasi) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        'https://api.open-meteo.com/v1/forecast',
        queryParameters: {
          'latitude': lokasi.latitude,
          'longitude': lokasi.longitude,
          'daily':
              'weather_code,temperature_2m_min,temperature_2m_max,'
              'precipitation_probability_max',
          'timezone': 'auto',
          'forecast_days': 16,
        },
      );
      final daily = response.data?['daily'];
      if (daily is! Map) {
        throw const OpenMeteoException('Data prakiraan cuaca tidak tersedia.');
      }
      final dates = daily['time'];
      final codes = daily['weather_code'];
      final minimums = daily['temperature_2m_min'];
      final maximums = daily['temperature_2m_max'];
      final rainChances = daily['precipitation_probability_max'];
      if (dates is! List ||
          codes is! List ||
          minimums is! List ||
          maximums is! List ||
          dates.length != codes.length ||
          dates.length != minimums.length ||
          dates.length != maximums.length ||
          (rainChances != null &&
              (rainChances is! List || dates.length != rainChances.length))) {
        throw const OpenMeteoException(
          'Format data prakiraan cuaca tidak valid.',
        );
      }

      return List<CuacaHarian>.generate(dates.length, (index) {
        final date = dates[index];
        final code = codes[index];
        final minimum = minimums[index];
        final maximum = maximums[index];
        final rainChance = rainChances == null ? null : rainChances[index];
        if (date is! String ||
            code is! num ||
            minimum is! num ||
            maximum is! num ||
            (rainChance != null && rainChance is! num)) {
          throw const OpenMeteoException('Nilai prakiraan cuaca tidak valid.');
        }
        return CuacaHarian(
          tanggal: DateTime.parse(date),
          kodeCuaca: code.toInt(),
          suhuMinimum: minimum.toDouble(),
          suhuMaksimum: maximum.toDouble(),
          peluangHujanMaksimum: (rainChance as num?)?.toInt(),
        );
      });
    } on DioException {
      throw const OpenMeteoException(
        'Tidak dapat memuat prakiraan cuaca. Periksa koneksi internet lalu coba lagi.',
      );
    } on FormatException {
      throw const OpenMeteoException(
        'Tanggal prakiraan cuaca dari layanan tidak valid.',
      );
    }
  }
}
