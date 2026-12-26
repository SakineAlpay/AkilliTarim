import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/takvim/etkinlik.dart';
import '../kimlik/oturum_servisi.dart';
import '../kimlik/kimlik_api_servisi.dart';

class TakvimApiServisi {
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
      Uri.parse('${ApiConfig.temelAdres}/api/takvim$yol'),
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
        'Zaman aşımı. Tekrar denemeden önce takvimi yenileyin.',
      );
    } on http.ClientException {
      throw const KimlikApiHatasi('Sunucuya bağlanılamadı.');
    } on FormatException {
      throw const KimlikApiHatasi(
        'Sunucu yanıtı okunamadı. Takvim API’sini kontrol edin.',
      );
    }
  }

  Future<List<Etkinlik>> getir(DateTime ay) async {
    final ilk = iso(DateTime(ay.year, ay.month)),
        son = iso(DateTime(ay.year, ay.month + 1, 0));
    final liste = await _istek('GET', '?baslangic=$ilk&bitis=$son') as List;
    return liste.map((j) => Etkinlik.fromJson(j)).toList();
  }

  Future<void> kaydet(int? id, Map<String, dynamic> veri) async {
    await _istek(
      id == null ? 'POST' : 'PATCH',
      id == null ? '' : '/$id',
      veri: veri,
    );
  }

  Future<void> durum(Etkinlik e) async {
    await _istek('PATCH', '/${e.id}/durum', veri: {'tamamlandi': !e.bitti});
  }

  Future<void> sil(int id) async {
    await _istek('DELETE', '/$id');
  }
}
