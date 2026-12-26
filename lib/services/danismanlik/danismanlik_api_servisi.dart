import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/danismanlik/talep.dart';
import '../kimlik/oturum_servisi.dart';
import '../kimlik/kimlik_api_servisi.dart';

class DanismanlikApiServisi {
  Future<List<Map<String, dynamic>>> bildirimler() async =>
      (await _istek('GET', '/bildirimler') as List)
          .cast<Map<String, dynamic>>();
  Future<void> oku(int no) async {
    await _istek('PATCH', '/bildirimler/$no/oku');
  }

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
      Uri.parse('${ApiConfig.temelAdres}/api/danismanlik$yol'),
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
        'Sunucu yanıtı okunamadı. Danismanlik API’sini kontrol edin.',
      );
    }
  }

  Future<List<Talep>> liste() async =>
      (await _istek('GET', '') as List).map((v) => Talep(v)).toList();
  Future<List<Muhendis>> muhendisler() async =>
      (await _istek('GET', '/muhendisler') as List)
          .map((v) => Muhendis(v))
          .toList();
  Future<Talep> detay(int id) async => Talep(await _istek('GET', '/$id'));
  Future<Map<String, dynamic>> analiz(int id) async =>
      await _istek('GET', '/$id/analiz');
  Future<void> olustur(int m, String baslik, String soru, int? a) async {
    await _istek(
      'POST',
      '',
      veri: {
        'muhendis_id': m,
        'baslik': baslik,
        'aciklama': soru,
        'analiz_id': a,
      },
    );
  }

  Future<void> iptal(int id) async {
    await _istek('PATCH', '/$id/iptal');
  }

  Future<void> karar(int id, bool kabul, String? neden) async {
    await _istek(
      'PATCH',
      '/$id/karar',
      veri: {'kabul': kabul, 'red_nedeni': neden},
    );
  }

  Future<void> yanitla(int id, String baslik, String metin) async {
    await _istek(
      'POST',
      '/$id/tavsiye',
      veri: {'baslik': baslik, 'tavsiye_metni': metin},
    );
  }
}
