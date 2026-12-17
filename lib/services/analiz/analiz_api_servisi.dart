import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/analiz/analiz.dart';
import '../kimlik/oturum_servisi.dart';
import '../kimlik/kimlik_api_servisi.dart';

class AnalizApiServisi {
  final String baseUrl;

  final OturumServisi _oturumServisi = OturumServisi();

  AnalizApiServisi({required this.baseUrl});

  static const Duration _zamanAsimi = Duration(seconds: 15);

  Future<Map<String, String>> _basliklar() async {
    final token = await _oturumServisi.tokenGetir();

    if (token == null || token.isEmpty) {
      throw const KimlikApiHatasi('Oturum açmanız gerekiyor.', durumKodu: 401);
    }

    return {'Accept': 'application/json', 'Authorization': 'Bearer $token'};
  }

  Future<Map<String, dynamic>> _getIstegi(Uri adres) async {
    try {
      final basliklar = await _basliklar();

      final yanit = await http
          .get(adres, headers: basliklar)
          .timeout(_zamanAsimi);

      final sonuc = jsonDecode(utf8.decode(yanit.bodyBytes));

      if (sonuc is! Map<String, dynamic>) {
        throw const KimlikApiHatasi('Sunucudan geçersiz bir yanıt alındı.');
      }

      if (yanit.statusCode >= 200 &&
          yanit.statusCode < 300 &&
          sonuc['basarili'] == true) {
        return sonuc;
      }

      throw KimlikApiHatasi(
        sonuc['mesaj']?.toString() ?? 'Analiz bilgileri alınamadı.',

        durumKodu: yanit.statusCode,

        hataKodu: sonuc['hata_kodu']?.toString(),
      );
    } on TimeoutException {
      throw const KimlikApiHatasi('Bağlantı zaman aşımına uğradı.');
    } on http.ClientException {
      throw const KimlikApiHatasi('Sunucuya bağlanılamadı.');
    } on FormatException {
      throw const KimlikApiHatasi('Sunucudan gelen yanıt okunamadı.');
    }
  }

  // ============================================
  // ANALIZ GECMISI
  // ============================================

  Future<List<AnalizOzeti>> analizleriGetir({int? tarlaId}) async {
    var adres = Uri.parse('$baseUrl/api/analizler');

    if (tarlaId != null) {
      adres = adres.replace(queryParameters: {'tarla_id': tarlaId.toString()});
    }

    final sonuc = await _getIstegi(adres);

    return (sonuc['veri'] as List<dynamic>)
        .map((veri) => AnalizOzeti.fromJson(veri as Map<String, dynamic>))
        .toList();
  }

  // ============================================
  // ANALIZ DETAYI
  // ============================================

  Future<AnalizDetayi> analizGetir(int analizId) async {
    final sonuc = await _getIstegi(
      Uri.parse('$baseUrl/api/analizler/$analizId'),
    );

    return AnalizDetayi.fromJson(sonuc['veri'] as Map<String, dynamic>);
  }
}
