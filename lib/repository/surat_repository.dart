import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/surat_model.dart';

class SuratRepository {
  final http.Client _client;
  SuratRepository({http.Client? client}) : _client = client ?? http.Client();

  Future<List<SuratModel>> getSuratList() async {
    final url = Uri.parse('https://equran.id/api/v2/surat');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: gagal mengambil daftar surat');
    }

    final Map<String, dynamic> jsonMap = json.decode(res.body);
    if (jsonMap['code'] != 200) {
      throw Exception(jsonMap['message'] ?? 'Gagal mengambil daftar surat');
    }

    final List<dynamic> data = jsonMap['data'] ?? [];
    return data.map((e) => SuratModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<SuratDetailModel> getSuratDetail(int nomor) async {
    final url = Uri.parse('https://equran.id/api/v2/surat/$nomor');
    final res = await _client.get(url);

    if (res.statusCode != 200) {
      throw Exception('HTTP ${res.statusCode}: gagal mengambil detail surat');
    }

    final Map<String, dynamic> jsonMap = json.decode(res.body);
    if (jsonMap['code'] != 200) {
      throw Exception(jsonMap['message'] ?? 'Gagal mengambil detail surat');
    }

    final Map<String, dynamic> data = jsonMap['data'] ?? {};
    return SuratDetailModel.fromJson(data);
  }
}
