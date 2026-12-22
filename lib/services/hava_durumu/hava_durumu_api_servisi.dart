import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/hava_durumu/hava_durumu.dart';

import '../kimlik/kimlik_api_servisi.dart';
import '../kimlik/oturum_servisi.dart';

class HavaDurumuApiServisi {
  final String baseUrl;

  final http.Client? _httpClient;

  final Future<String?> Function() _tokenGetir;

  HavaDurumuApiServisi({
    String? baseUrl,
    http.Client? httpClient,
    Future<String?> Function()? tokenGetir,
  }) : baseUrl = baseUrl ?? ApiConfig.temelAdres,
       _httpClient = httpClient,
       _tokenGetir = tokenGetir ?? OturumServisi().tokenGetir;

  // ============================================
  // ORTAK HTTP ISTEGI
  // ============================================

  Future<HavaDurumu> _istekYap(Uri uri) async {
    final token = await _tokenGetir();

    if (token == null || token.isEmpty) {
      throw const KimlikApiHatasi(
        'Oturum açmanız gerekiyor.',
        durumKodu: 401,
        hataKodu: 'TOKEN_EKSIK',
      );
    }

    final basliklar = {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };

    try {
      final response = await (
        _httpClient != null
            ? _httpClient.get(uri, headers: basliklar)
            : http.get(uri, headers: basliklar)
      ).timeout(const Duration(seconds: 25));

      final sonuc = jsonDecode(
        utf8.decode(response.bodyBytes),
      ) as Map<String, dynamic>;

      if (response.statusCode == 200 &&
          sonuc['basarili'] == true) {
        return HavaDurumu.fromJson(
          sonuc['veri'] as Map<String, dynamic>,
        );
      }

      throw KimlikApiHatasi(
        sonuc['mesaj']?.toString() ??
            'Hava durumu bilgileri alınamadı.',
        durumKodu: response.statusCode,
        hataKodu: sonuc['hata_kodu']?.toString(),
      );
    } on TimeoutException {
      throw const KimlikApiHatasi(
        'Bağlantı zaman aşımına uğradı.',
      );
    } on http.ClientException {
      throw const KimlikApiHatasi(
        'Sunucuya bağlanılamadı.',
      );
    } on FormatException {
      throw const KimlikApiHatasi(
        'Sunucudan geçersiz veri alındı.',
      );
    } on TypeError {
      throw const KimlikApiHatasi(
        'Hava durumu verileri işlenemedi.',
      );
    }
  }

  // ============================================
  // MANUEL KONUM ILE HAVA DURUMU
  // ============================================

  Future<HavaDurumu> havaDurumuGetir({
    required String il,
    String? ilce,
  }) async {
    if (il.trim().isEmpty) {
      throw const KimlikApiHatasi(
        'Lütfen bir il seçiniz.',
      );
    }

    final uri = Uri.parse(
      '$baseUrl/api/hava-durumu',
    ).replace(
      queryParameters: {
        'il': il.trim(),
        if (ilce != null && ilce.trim().isNotEmpty)
          'ilce': ilce.trim(),
      },
    );

    return _istekYap(uri);
  }

  // ============================================
  // TARLAYA GORE HAVA DURUMU
  // ============================================

  Future<HavaDurumu> tarlaHavaDurumuGetir(
    int tarlaId,
  ) async {
    if (tarlaId <= 0) {
      throw const KimlikApiHatasi(
        'Geçersiz tarla bilgisi.',
      );
    }

    final uri = Uri.parse(
      '$baseUrl/api/hava-durumu/tarla/$tarlaId',
    );

    return _istekYap(uri);
  }
}