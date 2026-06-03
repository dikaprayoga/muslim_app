import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/shalat_schedule_response.dart';
import '../model/city_model.dart';

class ShalatRepository {
  final http.Client _client;
  ShalatRepository({http.Client? client}) : _client = client ?? http.Client();

  /// Ambil jadwal shalat bulanan
  Future<ShalatScheduleResponse> getMonthlySchedule({
    required int cityId,
    required int year,
    required int month,
  }) async {
    final url =
        Uri.parse('https://api.myquran.com/v2/sholat/jadwal/$cityId/$year/$month');

    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: gagal ambil data jadwal shalat');
    }

    final Map<String, dynamic> jsonMap = json.decode(res.body);
    final parsed = ShalatScheduleResponse.fromJson(jsonMap);

    if (!parsed.status) {
      throw Exception(parsed.message ?? 'API status = false');
    }

    return parsed;
  }

  /// Cari kota berdasarkan kata kunci
  Future<List<CityModel>> searchCity(String keyword) async {
    if (keyword.trim().isEmpty) return [];

    final url = Uri.parse('https://api.myquran.com/v2/sholat/kota/cari/$keyword');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: gagal mencari kota');
    }

    final Map<String, dynamic> jsonMap = json.decode(res.body);
    final bool status = jsonMap['status'] as bool? ?? false;
    
    if (!status) {
      return [];
    }

    final List<dynamic> data = jsonMap['data'] ?? [];
    return data.map((e) => CityModel.fromJson(e as Map<String, dynamic>)).toList();
  }
}