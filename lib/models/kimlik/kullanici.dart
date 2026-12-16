class Kullanici {
  final int kullaniciId;
  final String ad;
  final String soyad;
  final String eposta;
  final String rol;
  final bool aktif;

  const Kullanici({
    required this.kullaniciId,
    required this.ad,
    required this.soyad,
    required this.eposta,
    required this.rol,
    required this.aktif,
  });

  String get tamAd => '$ad $soyad';

  bool get ciftciMi => rol == 'CIFTCI';

  bool get muhendisMi => rol == 'MUHENDIS';

  bool get adminMi => rol == 'ADMIN';

  factory Kullanici.fromJson(Map<String, dynamic> json) {
    return Kullanici(
      kullaniciId: json['kullanici_id'] as int,
      ad: json['ad'] as String,
      soyad: json['soyad'] as String,
      eposta: json['eposta'] as String,
      rol: json['rol'] as String,
      aktif: json['aktif'] as bool,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'kullanici_id': kullaniciId,
      'ad': ad,
      'soyad': soyad,
      'eposta': eposta,
      'rol': rol,
      'aktif': aktif,
    };
  }
}