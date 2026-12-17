import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';
import '../../models/toprak_analizi/toprak_verisi.dart';
import '../../models/toprak_analizi/mahsul_tahmin_sonucu.dart';
import '../../models/toprak_analizi/mahsul_degerlendirme_sonucu.dart';

import '../kimlik/oturum_servisi.dart';

class MahsulApiServisi {
  final OturumServisi _oturumServisi = OturumServisi();

  // ============================================
  // TOPRAK VERILERINI HAZIRLA
  // ============================================

  Map<String, dynamic> _verileriHazirla(
    ToprakVerisi toprakVerisi, {
    int? tarlaId,
  }) {
    return {
      'N': toprakVerisi.azot,
      'P': toprakVerisi.fosfor,
      'K': toprakVerisi.potasyum,
      'temperature': toprakVerisi.sicaklik,
      'humidity': toprakVerisi.nem,
      'ph': toprakVerisi.ph,
      'rainfall': toprakVerisi.yagis,
      'tarla_id': tarlaId,
    };
  }

  // ============================================
  // JWT BASLIKLARI
  // ============================================

  Future<Map<String, String>> _basliklariGetir() async {
    final token = await _oturumServisi.tokenGetir();

    if (token == null || token.isEmpty) {
      throw Exception('Analiz yapabilmek için oturum açmalısınız.');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ============================================
  // SUNUCU KONTROLU
  // ============================================

  Future<bool> sunucuKontrolu() async {
    try {
      final yanit = await http
          .get(Uri.parse(ApiConfig.saglikAdresi))
          .timeout(ApiConfig.zamanAsimi);

      if (yanit.statusCode != 200) {
        return false;
      }

      final sonuc = jsonDecode(utf8.decode(yanit.bodyBytes));

      return sonuc is Map<String, dynamic> &&
          sonuc['basarili'] == true &&
          sonuc['model_durumu'] == 'hazir';
    } catch (_) {
      return false;
    }
  }

  // ============================================
  // TOPRAK ANALIZI VE KAYIT
  // ============================================

  Future<MahsulTahminSonucu> mahsulTahminiYap(
    ToprakVerisi toprakVerisi, {
    int? tarlaId,
  }) async {
    final veriler = _verileriHazirla(toprakVerisi, tarlaId: tarlaId);

    final sonuc = await _postIstegiGonder(
      '${ApiConfig.temelAdres}/api/analizler/toprak',
      veriler,
    );

    try {
      return MahsulTahminSonucu.fromJson(sonuc);
    } on TypeError {
      throw Exception('Mahsul tahmin sonucu okunamadı.');
    }
  }

  // ============================================
  // MAHSUL KONTROLU VE KAYIT
  // ============================================

  Future<MahsulDegerlendirmeSonucu> mahsulDegerlendir(
    ToprakVerisi toprakVerisi,
    String secilenMahsul, {
    int? tarlaId,
  }) async {
    final veriler = _verileriHazirla(toprakVerisi, tarlaId: tarlaId);

    veriler['secilen_mahsul'] = secilenMahsul;

    final sonuc = await _postIstegiGonder(
      '${ApiConfig.temelAdres}/api/analizler/mahsul-kontrolu',
      veriler,
    );

    try {
      return MahsulDegerlendirmeSonucu.fromJson(sonuc);
    } on TypeError {
      throw Exception('Mahsul değerlendirme sonucu okunamadı.');
    }
  }

  // ============================================
  // ORTAK HTTP POST ISTEGI
  // ============================================

  Future<Map<String, dynamic>> _postIstegiGonder(
    String adres,
    Map<String, dynamic> veriler,
  ) async {
    try {
      final basliklar = await _basliklariGetir();

      final yanit = await http
          .post(Uri.parse(adres), headers: basliklar, body: jsonEncode(veriler))
          .timeout(ApiConfig.zamanAsimi);

      final sonuc = jsonDecode(utf8.decode(yanit.bodyBytes));

      if (sonuc is! Map<String, dynamic>) {
        throw Exception('Sunucudan geçersiz bir yanıt alındı.');
      }

      if (yanit.statusCode >= 200 &&
          yanit.statusCode < 300 &&
          sonuc['basarili'] == true) {
        return sonuc;
      }

      throw Exception(sonuc['mesaj'] ?? 'Analiz sırasında bir hata oluştu.');
    } on TimeoutException {
      throw Exception(
        'Sunucu zamanında yanıt vermedi. '
        'Lütfen tekrar deneyiniz.',
      );
    } on http.ClientException {
      throw Exception(
        'Sunucuya bağlanılamadı. '
        'Lütfen bağlantınızı kontrol ediniz.',
      );
    } on FormatException {
      throw Exception('Sunucudan gelen yanıt okunamadı.');
    }
  }
}
