import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/gelir_gider/kayit.dart';
import '../kimlik/oturum_servisi.dart';
import '../kimlik/kimlik_api_servisi.dart';

class GelirGiderApiServisi {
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
      Uri.parse('${ApiConfig.temelAdres}/api/gelir-gider$yol'),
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
          .timeout(const Duration(seconds: 15));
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
        'Sunucu yanıtı okunamadı. Gelir-Gider API’sini kontrol edin.',
      );
    }
  }

  Future<Rapor> getir(int yil, int ay, int tarla) async {
    final q = Uri(
      queryParameters: {
        'yil': '$yil',
        if (ay > 0) 'ay': '$ay',
        if (tarla > 0) 'tarla_id': '$tarla',
      },
    ).query;
    return Rapor(await _istek('GET', '?$q'));
  }

  Future<void> kaydet(int? id, Map<String, dynamic> veri) async {
    await _istek(
      id == null ? 'POST' : 'PATCH',
      id == null ? '' : '/$id',
      veri: veri,
    );
  }

  Future<void> sil(int id) async {
    await _istek('DELETE', '/$id');
  }
}
