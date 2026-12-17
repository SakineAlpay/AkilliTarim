import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/profil/profil.dart';
import '../kimlik/kimlik_api_servisi.dart';
import '../kimlik/oturum_servisi.dart';

class ProfilApiServisi {
  final String baseUrl;

  final OturumServisi _oturumServisi = OturumServisi();

  ProfilApiServisi({required this.baseUrl});

  static const Duration _zamanAsimi = Duration(seconds: 15);

  Future<Map<String, String>> _basliklar() async {
    final token = await _oturumServisi.tokenGetir();

    if (token == null || token.isEmpty) {
      throw const KimlikApiHatasi(
        'Oturum açmanız gerekiyor.',
        durumKodu: 401,
        hataKodu: 'TOKEN_EKSIK',
      );
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _yanitiIsle(http.Response response) {
    Map<String, dynamic> sonuc;

    try {
      sonuc =
          jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw KimlikApiHatasi(
        'Sunucudan geçersiz yanıt alındı.',
        durumKodu: response.statusCode,
      );
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300 &&
        sonuc['basarili'] == true) {
      return sonuc;
    }

    throw KimlikApiHatasi(
      sonuc['mesaj']?.toString() ?? 'Bir hata oluştu.',
      hataKodu: sonuc['hata_kodu']?.toString(),
      durumKodu: response.statusCode,
    );
  }

  Future<Map<String, dynamic>> _istekYap(
    Future<http.Response> Function() istek,
  ) async {
    try {
      final response = await istek().timeout(_zamanAsimi);

      return _yanitiIsle(response);
    } on TimeoutException {
      throw const KimlikApiHatasi('Bağlantı zaman aşımına uğradı.');
    } on http.ClientException {
      throw const KimlikApiHatasi('Sunucuya bağlanılamadı.');
    }
  }

  // Profil bilgilerini getir
  Future<Profil> profilGetir() async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.get(Uri.parse('$baseUrl/api/profil'), headers: basliklar),
    );

    return Profil.fromJson(sonuc['veri'] as Map<String, dynamic>);
  }

  // Profil bilgilerini güncelle
  Future<void> profilGuncelle(Map<String, dynamic> veri) async {
    final basliklar = await _basliklar();

    await _istekYap(
      () => http.patch(
        Uri.parse('$baseUrl/api/profil'),
        headers: basliklar,
        body: jsonEncode(veri),
      ),
    );
  }

  // Şifre değiştir
  Future<bool> sifreDegistir({
    required String mevcutSifre,
    required String yeniSifre,
    required String yeniSifreTekrar,
  }) async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.patch(
        Uri.parse('$baseUrl/api/profil/sifre'),
        headers: basliklar,
        body: jsonEncode({
          'mevcut_sifre': mevcutSifre,
          'yeni_sifre': yeniSifre,
          'yeni_sifre_tekrar': yeniSifreTekrar,
        }),
      ),
    );

    final veri = sonuc['veri'] as Map<String, dynamic>;

    return veri['yeniden_giris_gerekli'] == true;
  }
}
