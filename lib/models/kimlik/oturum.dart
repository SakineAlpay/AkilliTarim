import 'kullanici.dart';

class Oturum {
  final String accessToken;
  final String tokenTuru;
  final int gecerlilikSuresi;
  final Kullanici kullanici;

  const Oturum({
    required this.accessToken,
    required this.tokenTuru,
    required this.gecerlilikSuresi,
    required this.kullanici,
  });

  factory Oturum.fromJson(Map<String, dynamic> json) {
    return Oturum(
      accessToken: json['access_token'] as String,
      tokenTuru: json['token_turu'] as String,
      gecerlilikSuresi: json['gecerlilik_suresi'] as int,
      kullanici: Kullanici.fromJson(
        json['kullanici'] as Map<String, dynamic>,
      ),
    );
  }

  String get yetkilendirmeBasligi =>
      '$tokenTuru $accessToken';
}