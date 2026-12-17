import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/rehber/rehber.dart';

import '../kimlik/kimlik_api_servisi.dart';
import '../kimlik/oturum_servisi.dart';

class RehberApiServisi {
  final String baseUrl;

  final http.Client? _httpClient;

  final Future<String?> Function() _tokenGetir;

  RehberApiServisi({
    String? baseUrl,
    http.Client? httpClient,
    Future<String?> Function()? tokenGetir,
  }) : baseUrl = baseUrl ?? ApiConfig.temelAdres,
       _httpClient = httpClient,
       _tokenGetir = tokenGetir ?? OturumServisi().tokenGetir;

  // ============================================
  // ORTAK HTTP ISTEGI
  // ============================================

  Future<dynamic> _istekYap(
    String metot,
    String yol, {
    Map<String, dynamic>? veri,
    Map<String, String>? sorgu,
  }) async {
    final token = await _tokenGetir();

    if (token == null || token.isEmpty) {
      throw const KimlikApiHatasi(
        'Oturum açmanız gerekiyor.',
        durumKodu: 401,
        hataKodu: 'TOKEN_EKSIK',
      );
    }

    final adres = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;

    final uri = Uri.parse('$adres/api/rehberler$yol')
        .replace(queryParameters: sorgu);

    final istemci = _httpClient ?? http.Client();

    try {
      final istek = http.Request(metot, uri);

      istek.headers.addAll({
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      });

      if (veri != null) {
        istek.body = jsonEncode(veri);
      }

      final yanit = await (() async {
        final akis = await istemci.send(istek);

        return http.Response.fromStream(akis);
      })().timeout(ApiConfig.zamanAsimi);

      final sonuc = jsonDecode(utf8.decode(yanit.bodyBytes));

      if (sonuc is! Map<String, dynamic>) {
        throw const KimlikApiHatasi('Sunucudan geçersiz yanıt alındı.');
      }

      if (yanit.statusCode >= 200 &&
          yanit.statusCode < 300 &&
          sonuc['basarili'] == true) {
        return sonuc['veri'];
      }

      throw KimlikApiHatasi(
        sonuc['mesaj']?.toString() ?? 'Bir hata oluştu.',
        hataKodu: sonuc['hata_kodu']?.toString(),
        durumKodu: yanit.statusCode,
      );
    } on TimeoutException {
      throw const KimlikApiHatasi('Bağlantı zaman aşımına uğradı.');
    } on http.ClientException {
      throw const KimlikApiHatasi('Sunucuya bağlanılamadı.');
    } on FormatException {
      throw const KimlikApiHatasi('Sunucudan gelen yanıt okunamadı.');
    } finally {
      if (_httpClient == null) {
        istemci.close();
      }
    }
  }

  // ============================================
  // LISTE YANITINI OKUMA
  // ============================================

  List<T> _listeyiOku<T>(
    dynamic veri,
    T Function(Map<String, dynamic>) donustur,
  ) {
    try {
      return (veri as List)
          .map((eleman) => donustur(eleman as Map<String, dynamic>))
          .toList();
    } on TypeError {
      throw const KimlikApiHatasi('Sunucudan gelen liste okunamadı.');
    } on FormatException {
      throw const KimlikApiHatasi('Sunucudan gelen liste geçersiz.');
    }
  }

  // ============================================
  // MAHSULLERI LISTELE
  // ============================================

  Future<List<RehberMahsulu>> mahsulleriListele() async {
    final veri = await _istekYap('GET', '/mahsuller');

    return _listeyiOku(veri, RehberMahsulu.fromJson);
  }

  // ============================================
  // REHBERLERI LISTELE
  // ============================================

  Future<List<Rehber>> rehberleriListele({
    String? kapsam,
    String? durum,
    String? arama,
  }) async {
    final veri = await _istekYap(
      'GET',
      '',
      sorgu: {
        if (kapsam != null) 'kapsam': kapsam,
        if (durum != null) 'durum': durum,
        if (arama != null && arama.trim().isNotEmpty) 'arama': arama.trim(),
      },
    );

    return _listeyiOku(veri, Rehber.fromJson);
  }

  // ============================================
  // REHBER DETAYI
  // ============================================

  Future<Rehber> rehberGetir(int rehberId) async {
    final veri = await _istekYap('GET', '/$rehberId');

    try {
      return Rehber.fromJson(veri as Map<String, dynamic>);
    } on TypeError {
      throw const KimlikApiHatasi('Rehber bilgileri okunamadı.');
    } on FormatException {
      throw const KimlikApiHatasi('Rehber bilgileri geçersiz.');
    }
  }

  // ============================================
  // REHBER OLUSTURMA
  // ============================================

  Future<int> rehberOlustur(RehberIcerigi icerik) async {
    final veri = await _istekYap('POST', '', veri: icerik.toJson());

    if (veri is! Map<String, dynamic> || veri['rehber_id'] is! int) {
      throw const KimlikApiHatasi('Oluşturulan rehberin kimliği alınamadı.');
    }

    return veri['rehber_id'] as int;
  }

  // ============================================
  // REHBER GUNCELLEME
  // ============================================

  Future<void> rehberGuncelle(int rehberId, RehberIcerigi icerik) async {
    await _istekYap('PUT', '/$rehberId', veri: icerik.toJson());
  }

  // ============================================
  // REHBER SILME
  // ============================================

  Future<void> rehberSil(int rehberId) async {
    await _istekYap('DELETE', '/$rehberId');
  }

  // ============================================
  // ONAYA GONDERME
  // ============================================

  Future<void> onayaGonder(int rehberId) async {
    await _istekYap('PATCH', '/$rehberId/onaya-gonder');
  }

  // ============================================
  // ADMIN ONAYLAMA
  // ============================================

  Future<void> rehberOnayla(int rehberId) async {
    await _istekYap('PATCH', '/$rehberId/onayla');
  }

  // ============================================
  // ADMIN REDDETME
  // ============================================

  Future<void> rehberReddet(int rehberId, String redNedeni) async {
    await _istekYap(
      'PATCH',
      '/$rehberId/reddet',
      veri: {'red_nedeni': redNedeni.trim()},
    );
  }
}
