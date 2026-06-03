import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import '../model/doa_model.dart';

class DoaRepository {
  final http.Client _client;
  DoaRepository({http.Client? client}) : _client = client ?? http.Client();

  List<DoaModel> _cacheDoa = [];

  /// Ambil semua data doa dari API remote, dengan fallback ke aset lokal jika gagal (CORS/offline)
  Future<List<DoaModel>> getAllDoa() async {
    if (_cacheDoa.isNotEmpty) {
      return _cacheDoa;
    }

    try {
      final url = Uri.parse('https://doa-doa-api-ahmadramadhan.fly.dev/api');
      final res = await _client.get(url).timeout(const Duration(seconds: 5));

      if (res.statusCode != 200) {
        throw Exception('HTTP status code: ${res.statusCode}');
      }

      final List<dynamic> data = json.decode(res.body);
      _cacheDoa = data.map((e) => DoaModel.fromJson(e as Map<String, dynamic>)).toList();
      return _cacheDoa;
    } catch (e) {
      // Log/print fallback warning
      debugPrint('DoaRepository: Mengambil data dari API gagal ($e). Beralih ke data lokal...');
      
      try {
        final String response = await rootBundle.loadString('assets/data/doa.json');
        final List<dynamic> data = json.decode(response);
        _cacheDoa = data.map((e) => DoaModel.fromJson(e as Map<String, dynamic>)).toList();
        return _cacheDoa;
      } catch (localErr) {
        debugPrint('DoaRepository: Membaca database lokal juga gagal ($localErr)');
        throw Exception('Gagal memuat data doa dari internet maupun penyimpanan lokal.');
      }
    }
  }

  /// Ambil doa berdasarkan id
  Future<DoaModel?> getDoaById(String id) async {
    final list = await getAllDoa();
    try {
      return list.firstWhere((doa) => doa.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Cari doa berdasarkan judul
  Future<List<DoaModel>> searchDoa(String keyword) async {
    final list = await getAllDoa();
    return list
        .where((doa) =>
            doa.doa.toLowerCase().contains(keyword.toLowerCase()))
        .toList();
  }
}
