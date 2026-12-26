import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/besin/besin.dart';
import '../kimlik/oturum_servisi.dart';
import '../kimlik/kimlik_api_servisi.dart';

class BesinApiServisi {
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
      Uri.parse('${ApiConfig.temelAdres}/api/besin$yol'),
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
        'Sunucu yanıtı okunamadı. Besin API’sini kontrol edin.',
      );
    }
  }

  Future<List<Besin>> gecmis(int tarla) async {
    final veri =
        await _istek('GET', tarla == 0 ? '' : '?tarla_id=$tarla') as List;
    return veri.map((v) => Besin(v)).toList();
  }

  Future<Besin> kaydet(Map<String, dynamic> veri) async =>
      Besin(await _istek('POST', '', veri: veri));
  Future<Besin> detay(int id) async => Besin(await _istek('GET', '/$id'));
}
