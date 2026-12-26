import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import 'kimlik/oturum_servisi.dart';
import 'kimlik/kimlik_api_servisi.dart';

const seviyeler = {'dusuk': 'Düşük', 'orta': 'Orta', 'yuksek': 'Yüksek'};
String gun(DateTime d) => d.toIso8601String().split('T').first;
String tarihYaz(String s) => s.split('-').reversed.join('.');

class Uyari {
  final int id, surum;
  final String il, baslik, mesaj, seviye, bitis;
  final String? ilce;
  final bool aktif, okundu;
  Uyari(Map<String, dynamic> v)
    : id = v['id'],
      surum = v['surum'],
      il = v['il'],
      ilce = v['ilce'],
      baslik = v['baslik'],
      mesaj = v['mesaj'],
      seviye = v['seviye'],
      bitis = v['bitis'],
      aktif = v['aktif'] ?? true,
      okundu = v['okundu'] ?? false;
  String get yer => [il, ilce ?? 'Tüm ilçeler'].join(' / ');
  String get ozet => '$yer · ${seviyeler[seviye]} · Bitiş ${tarihYaz(bitis)}';
}

class BolgeApi {
  Future<List<Uyari>> liste() async =>
      (await _istek('GET', '') as List).map((e) => Uyari(e)).toList();
  Future<void> kaydet(Map<String, dynamic> v, Uyari? u) async {
    await _istek(
      u == null ? 'POST' : 'PUT',
      u == null ? '' : '/${u.id}',
      veri: {...v, if (u != null) 'surum': u.surum},
    );
  }

  Future<void> sil(Uyari u) async {
    await _istek('DELETE', '/${u.id}/${u.surum}');
  }

  Future<void> oku(Uyari u) async {
    await _istek('PATCH', '/${u.id}/${u.surum}/oku');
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
      Uri.parse('${ApiConfig.temelAdres}/api/bolge-uyarilari$yol'),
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
      throw const KimlikApiHatasi('Sunucu yanıtı okunamadı.');
    }
  }
}
