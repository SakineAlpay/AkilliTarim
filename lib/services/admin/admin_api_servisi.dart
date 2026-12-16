import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

import '../../models/admin/muhendis_basvurusu.dart';
import '../../models/admin/kullanici_kaydi.dart';
import '../../models/admin/sistem_istatistikleri.dart';

import '../kimlik/kimlik_api_servisi.dart';
import '../kimlik/oturum_servisi.dart';

class AdminApiServisi {
  final OturumServisi _oturumServisi = OturumServisi();

  static const String _baseUrl = ApiConfig.temelAdres;

  // ============================================
  // YETKILENDIRME BASLIKLARI
  // ============================================

  Future<Map<String, String>> _basliklar() async {
    final token = await _oturumServisi.tokenGetir();

    if (token == null || token.isEmpty) {
      throw const KimlikApiHatasi(
        'Oturum açmanız gerekiyor.',
        hataKodu: 'TOKEN_EKSIK',
        durumKodu: 401,
      );
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ============================================
  // API YANITINI ISLEME
  // ============================================

  Map<String, dynamic> _yanitiIsle(
    http.Response response,
  ) {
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

  // ============================================
  // HTTP ISTEGI
  // ============================================

  Future<Map<String, dynamic>> _istekYap(
    Future<http.Response> Function() istek,
  ) async {
    try {
      final response = await istek().timeout(
        ApiConfig.zamanAsimi,
      );

      return _yanitiIsle(response);
    } on TimeoutException {
      throw const KimlikApiHatasi(
        'Bağlantı zaman aşımına uğradı.',
      );
    } on http.ClientException {
      throw const KimlikApiHatasi(
        'Sunucuya bağlanılamadı.',
      );
    }
  }

  // ============================================
  // MUHENDIS BASVURULARINI LISTELEME
  // ============================================

  Future<List<MuhendisBasvurusu>>
      muhendisBasvurulariniGetir({
    String? onayDurumu,
  }) async {
    final basliklar = await _basliklar();

    final uri = Uri.parse(
      '$_baseUrl/api/admin/muhendis-basvurulari',
    ).replace(
      queryParameters: {
        if (onayDurumu != null)
          'onay_durumu': onayDurumu,
      },
    );

    final sonuc = await _istekYap(
      () => http.get(
        uri,
        headers: basliklar,
      ),
    );

    final veri =
        sonuc['veri'] as Map<String, dynamic>;

    final basvurular = veri['basvurular'] as List;

    return basvurular
        .map(
          (kayit) => MuhendisBasvurusu.fromJson(
            kayit as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // ============================================
  // MUHENDIS BASVURUSUNU ONAYLAMA
  // ============================================

  Future<String> muhendisOnayla(
    int muhendisId,
  ) async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.patch(
        Uri.parse(
          '$_baseUrl/api/admin/'
          'muhendis-basvurulari/$muhendisId/onayla',
        ),
        headers: basliklar,
      ),
    );

    return sonuc['mesaj'] as String;
  }

  // ============================================
  // MUHENDIS BASVURUSUNU REDDETME
  // ============================================

  Future<String> muhendisReddet({
    required int muhendisId,
    required String redNedeni,
  }) async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.patch(
        Uri.parse(
          '$_baseUrl/api/admin/'
          'muhendis-basvurulari/$muhendisId/reddet',
        ),
        headers: basliklar,
        body: jsonEncode({
          'red_nedeni': redNedeni.trim(),
        }),
      ),
    );

    return sonuc['mesaj'] as String;
  }

  // ============================================
  // KULLANICILARI LISTELEME
  // ============================================

  Future<List<KullaniciKaydi>> kullanicilariGetir({
    String? rol,
    bool? aktif,
    String? arama,
  }) async {
    final basliklar = await _basliklar();

    final uri = Uri.parse(
      '$_baseUrl/api/admin/kullanicilar',
    ).replace(
      queryParameters: {
        if (rol != null) 'rol': rol,

        if (aktif != null)
          'aktif': aktif.toString(),

        if (arama != null && arama.trim().isNotEmpty)
          'arama': arama.trim(),
      },
    );

    final sonuc = await _istekYap(
      () => http.get(
        uri,
        headers: basliklar,
      ),
    );

    final veri =
        sonuc['veri'] as Map<String, dynamic>;

    final kullanicilar = veri['kullanicilar'] as List;

    return kullanicilar
        .map(
          (kayit) => KullaniciKaydi.fromJson(
            kayit as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // ============================================
  // KULLANICI AKTIFLIK DURUMUNU DEGISTIRME
  // ============================================

  Future<String> kullaniciDurumunuGuncelle({
    required int kullaniciId,
    required bool aktif,
  }) async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.patch(
        Uri.parse(
          '$_baseUrl/api/admin/'
          'kullanicilar/$kullaniciId/durum',
        ),
        headers: basliklar,
        body: jsonEncode({
          'aktif': aktif,
        }),
      ),
    );

    return sonuc['mesaj'] as String;
  }

  // ============================================
  // SISTEM ISTATISTIKLERINI GETIRME
  // ============================================

  Future<SistemIstatistikleri>
      istatistikleriGetir() async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.get(
        Uri.parse(
          '$_baseUrl/api/admin/istatistikler',
        ),
        headers: basliklar,
      ),
    );

    return SistemIstatistikleri.fromJson(
      sonuc['veri'] as Map<String, dynamic>,
    );
  }
}