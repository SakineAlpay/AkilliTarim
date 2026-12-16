import 'dart:convert';
import 'dart:async';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

import '../../models/toprak_analizi/toprak_verisi.dart';
import '../../models/toprak_analizi/mahsul_tahmin_sonucu.dart';
import '../../models/toprak_analizi/mahsul_degerlendirme_sonucu.dart';


class MahsulApiServisi {

  // Toprak verilerini JSON formatina hazirlar.
  Map<String, dynamic> _verileriHazirla(
    ToprakVerisi toprakVerisi,
  ) {

    return {
      'N': toprakVerisi.azot,
      'P': toprakVerisi.fosfor,
      'K': toprakVerisi.potasyum,
      'temperature': toprakVerisi.sicaklik,
      'humidity': toprakVerisi.nem,
      'ph': toprakVerisi.ph,
      'rainfall': toprakVerisi.yagis,
    };
  }


  // Backend sunucusunun durumunu kontrol eder.
  Future<bool> sunucuKontrolu() async {

    try {

      final yanit = await http.get(
        Uri.parse(ApiConfig.saglikAdresi),
      ).timeout(ApiConfig.zamanAsimi);

      if (yanit.statusCode != 200) {
        return false;
      }

      final sonuc = jsonDecode(
        utf8.decode(yanit.bodyBytes),
      );

      return sonuc is Map<String, dynamic> &&
          sonuc['basarili'] == true &&
          sonuc['model_durumu'] == 'hazir';

    } catch (_) {

      return false;
    }
  }


  // En uygun mahsulleri tahmin eder.
  Future<MahsulTahminSonucu> mahsulTahminiYap(
    ToprakVerisi toprakVerisi,
  ) async {

    final veriler = _verileriHazirla(toprakVerisi);

    final sonuc = await _postIstegiGonder(
      ApiConfig.mahsulTahminAdresi,
      veriler,
    );

    try {

      return MahsulTahminSonucu.fromJson(sonuc);

    } on TypeError {

      throw Exception(
        'Mahsul tahmin sonucu okunamadı.',
      );
    }
  }


  // Kullanicinin sectigi mahsulu degerlendirir.
  Future<MahsulDegerlendirmeSonucu> mahsulDegerlendir(
    ToprakVerisi toprakVerisi,
    String secilenMahsul,
  ) async {

    final veriler = _verileriHazirla(toprakVerisi);

    veriler['secilen_mahsul'] = secilenMahsul;

    final sonuc = await _postIstegiGonder(
      ApiConfig.mahsulDegerlendirmeAdresi,
      veriler,
    );

    try {

      return MahsulDegerlendirmeSonucu.fromJson(sonuc);

    } on TypeError {

      throw Exception(
        'Mahsul değerlendirme sonucu okunamadı.',
      );
    }
  }


  // Ortak HTTP POST istegi
  Future<Map<String, dynamic>> _postIstegiGonder(
    String adres,
    Map<String, dynamic> veriler,
  ) async {

    try {

      final yanit = await http.post(
        Uri.parse(adres),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(veriler),
      ).timeout(ApiConfig.zamanAsimi);

      final sonuc = jsonDecode(
        utf8.decode(yanit.bodyBytes),
      );

      if (sonuc is! Map<String, dynamic>) {

        throw Exception(
          'Sunucudan geçersiz bir yanıt alındı.',
        );
      }

      if (yanit.statusCode == 200 &&
          sonuc['basarili'] == true) {

        return sonuc;
      }

      throw Exception(
        sonuc['mesaj'] ??
            'Analiz sırasında bir hata oluştu.',
      );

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

      throw Exception(
        'Sunucudan gelen yanıt okunamadı.',
      );
    }
  }
}