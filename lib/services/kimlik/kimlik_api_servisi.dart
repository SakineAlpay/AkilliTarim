import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/kimlik/kullanici.dart';
import '../../models/kimlik/oturum.dart';

class KimlikApiHatasi implements Exception {
  final String mesaj;
  final String? hataKodu;
  final int? durumKodu;

  const KimlikApiHatasi(
    this.mesaj, {
    this.hataKodu,
    this.durumKodu,
  });

  @override
  String toString() => mesaj;
}

class KimlikApiServisi {
  final String baseUrl;

  const KimlikApiServisi({
    required this.baseUrl,
  });

  static const Duration _zamanAsimi = Duration(seconds: 15);

  Map<String, String> _basliklar({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null)
        'Authorization': 'Bearer $token',
    };
  }

  // API yanitlarini kontrol et
  Map<String, dynamic> _yanitiIsle(http.Response response) {
    Map<String, dynamic> sonuc;

    try {
      sonuc = jsonDecode(
        utf8.decode(response.bodyBytes),
      ) as Map<String, dynamic>;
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

  // HTTP baglanti hatalarini yonet
  Future<Map<String, dynamic>> _istekYap(
    Future<http.Response> Function() istek,
  ) async {
    try {
      final response = await istek().timeout(_zamanAsimi);

      return _yanitiIsle(response);
    } on TimeoutException {
      throw const KimlikApiHatasi(
        'Bağlantı zaman aşımına uğradı.',
      );
    } on http.ClientException {
      throw const KimlikApiHatasi(
        'Sunucuya bağlanılamadı. Bağlantınızı kontrol edin.',
      );
    }
  }

  // Kullanici kaydi
  Future<Map<String, dynamic>> kayitOl(
    Map<String, dynamic> veri,
  ) async {
    return _istekYap(
      () => http.post(
        Uri.parse('$baseUrl/api/kimlik/kayit'),
        headers: _basliklar(),
        body: jsonEncode(veri),
      ),
    );
  }

  // Kullanici girisi
  Future<Oturum> girisYap({
    required String eposta,
    required String sifre,
  }) async {
    final sonuc = await _istekYap(
      () => http.post(
        Uri.parse('$baseUrl/api/kimlik/giris'),
        headers: _basliklar(),
        body: jsonEncode({
          'eposta': eposta.trim().toLowerCase(),
          'sifre': sifre,
        }),
      ),
    );

    return Oturum.fromJson(
      sonuc['veri'] as Map<String, dynamic>,
    );
  }

  // Oturum kontrolu
  Future<Kullanici> oturumuKontrolEt(String token) async {
    final sonuc = await _istekYap(
      () => http.get(
        Uri.parse('$baseUrl/api/kimlik/oturum'),
        headers: _basliklar(token: token),
      ),
    );

    return Kullanici.fromJson(
      sonuc['veri'] as Map<String, dynamic>,
    );
  }

  // Guvenli cikis
  Future<void> cikisYap(String token) async {
    await _istekYap(
      () => http.post(
        Uri.parse('$baseUrl/api/kimlik/cikis'),
        headers: _basliklar(token: token),
      ),
    );
  }
}