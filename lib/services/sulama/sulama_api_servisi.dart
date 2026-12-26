import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/sulama/plan.dart';
import '../kimlik/oturum_servisi.dart';
import '../kimlik/kimlik_api_servisi.dart';

class SulamaApiServisi {
  final oturum = OturumServisi();
  Future<dynamic> _istek(
    String metot,
    String yol, {
    Map<String, dynamic>? veri,
  }) async {
    final token = await oturum.tokenGetir();
    if (token == null || token.isEmpty) {
      throw const KimlikApiHatasi('Tekrar giriş yapın.');
    }
    final istek = http.Request(
      metot,
      Uri.parse('${ApiConfig.temelAdres}/api/sulama$yol'),
    );
    istek.headers['Authorization'] = 'Bearer $token';
    if (veri != null) {
      istek.headers['Content-Type'] = 'application/json; charset=utf-8';
      istek.body = jsonEncode(veri);
    }
    try {
      final yanit = await istek
          .send()
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 30));
      final j =
          jsonDecode(utf8.decode(yanit.bodyBytes)) as Map<String, dynamic>;
      if (j['basarili'] != true) {
        throw KimlikApiHatasi(
          j['mesaj'] ?? 'İşlem başarısız.',
          durumKodu: yanit.statusCode,
        );
      }
      return j['veri'];
    } on TimeoutException {
      throw const KimlikApiHatasi(
        'Zaman aşımı. Tekrar denemeden önce listeyi yenileyin.',
      );
    } on http.ClientException {
      throw const KimlikApiHatasi('Sunucuya bağlanılamadı.');
    } on FormatException {
      throw const KimlikApiHatasi(
        'Sunucu yanıtı okunamadı. Sulama API’sini kontrol edin.',
      );
    }
  }

  Future<List<Plan>> liste() async {
    final veri = await _istek('GET', '') as List;
    return veri.map((v) => Plan(v)).toList();
  }

  Future<Plan> olustur(Map<String, dynamic> veri) async =>
      Plan(await _istek('POST', '', veri: veri));
  Future<void> durum(int id, String durum) async {
    await _istek('PATCH', '/$id/durum', veri: {'durum': durum});
  }
}
