import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'kimlik/oturum_servisi.dart';
import 'kimlik/kimlik_api_servisi.dart';

typedef MahsulSatiri = Map<String, dynamic>;

class KatalogApi {
  Future<List<MahsulSatiri>> liste() async =>
      ((await _istek('GET', ''))['mahsuller'] as List).cast<MahsulSatiri>();
  Future<MahsulSatiri> kaydet(int? id, MahsulSatiri veri) async =>
      (await _istek(
        id == null ? 'POST' : 'PUT',
        id == null ? '' : '/$id',
        veri: veri,
      ))['mahsul'];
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
      Uri.parse('${ApiConfig.temelAdres}/api/admin/mahsuller$yol'),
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
      if (yanit.statusCode >= 300) {
        throw KimlikApiHatasi(
          j['mesaj'] ?? 'İşlem başarısız.',
          durumKodu: yanit.statusCode,
        );
      }
      return j;
    } on TimeoutException {
      throw const KimlikApiHatasi(
        'Zaman aşımı. Tekrar denemeden önce listeyi yenileyin.',
      );
    } on http.ClientException {
      throw const KimlikApiHatasi('Sunucuya bağlanılamadı.');
    } on FormatException {
      throw const KimlikApiHatasi('Sunucu yanıtı okunamadı.');
    }
  }
}
