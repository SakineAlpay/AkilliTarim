import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../models/tarla/tarla.dart';
import '../kimlik/kimlik_api_servisi.dart';
import '../kimlik/oturum_servisi.dart';

class TarlaApiServisi {
  final String baseUrl;

  final OturumServisi _oturumServisi = OturumServisi();

  TarlaApiServisi({required this.baseUrl});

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
      durumKodu: response.statusCode,
      hataKodu: sonuc['hata_kodu']?.toString(),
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

  // Tarlaları listele
  Future<List<Tarla>> tarlalariGetir() async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.get(Uri.parse('$baseUrl/api/tarlalar'), headers: basliklar),
    );

    final liste = sonuc['veri'] as List<dynamic>;

    return liste
        .map((veri) => Tarla.fromJson(veri as Map<String, dynamic>))
        .toList();
  }

  // Tarla detaylarını getir
  Future<Tarla> tarlaGetir(int tarlaId) async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.get(
        Uri.parse('$baseUrl/api/tarlalar/$tarlaId'),
        headers: basliklar,
      ),
    );

    return Tarla.fromJson(sonuc['veri'] as Map<String, dynamic>);
  }

  // Yeni tarla ekle
  Future<int> tarlaEkle(Map<String, dynamic> veri) async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.post(
        Uri.parse('$baseUrl/api/tarlalar'),
        headers: basliklar,
        body: jsonEncode(veri),
      ),
    );

    return sonuc['veri']['tarla_id'] as int;
  }

  // Tarla bilgilerini güncelle
  Future<void> tarlaGuncelle(int tarlaId, Map<String, dynamic> veri) async {
    final basliklar = await _basliklar();

    await _istekYap(
      () => http.put(
        Uri.parse('$baseUrl/api/tarlalar/$tarlaId'),
        headers: basliklar,
        body: jsonEncode(veri),
      ),
    );
  }

  // Tarla sil
  Future<void> tarlaSil(int tarlaId) async {
    final basliklar = await _basliklar();

    await _istekYap(
      () => http.delete(
        Uri.parse('$baseUrl/api/tarlalar/$tarlaId'),
        headers: basliklar,
      ),
    );
  }

  // Mahsul seçeneklerini getir
  Future<List<TarlaMahsulu>> mahsulleriGetir() async {
    final basliklar = await _basliklar();

    final sonuc = await _istekYap(
      () => http.get(
        Uri.parse('$baseUrl/api/tarlalar/mahsuller'),
        headers: basliklar,
      ),
    );

    final liste = sonuc['veri'] as List<dynamic>;

    return liste
        .map((veri) => TarlaMahsulu.fromJson(veri as Map<String, dynamic>))
        .toList();
  }
}
