class Profil {
  final int kullaniciId;
  final String ad;
  final String soyad;
  final String eposta;
  final String telefon;
  final String rol;
  final bool aktif;
  final bool bildirimIzni;

  // Çiftçiye özel bilgiler
  final String? il;
  final String? ilce;

  // Ziraat mühendisine özel bilgiler
  final String? uzmanlikAlani;
  final String? diplomaNumarasi;
  final String? onayDurumu;

  const Profil({
    required this.kullaniciId,
    required this.ad,
    required this.soyad,
    required this.eposta,
    required this.telefon,
    required this.rol,
    required this.aktif,
    required this.bildirimIzni,
    this.il,
    this.ilce,
    this.uzmanlikAlani,
    this.diplomaNumarasi,
    this.onayDurumu,
  });

  String get tamAd => '$ad $soyad';

  bool get ciftciMi => rol == 'CIFTCI';

  bool get muhendisMi => rol == 'MUHENDIS';

  bool get adminMi => rol == 'ADMIN';

  String get rolAdi {
    switch (rol) {
      case 'CIFTCI':
        return 'Çiftçi';

      case 'MUHENDIS':
        return 'Ziraat Mühendisi';

      case 'ADMIN':
        return 'Sistem Yöneticisi';

      default:
        return 'Bilinmeyen Rol';
    }
  }

  factory Profil.fromJson(Map<String, dynamic> json) {
    final rolBilgileri =
        json['rol_bilgileri'] as Map<String, dynamic>? ?? <String, dynamic>{};

    return Profil(
      kullaniciId: json['kullanici_id'] as int,
      ad: json['ad'] as String,
      soyad: json['soyad'] as String,
      eposta: json['eposta'] as String,
      telefon: json['telefon'] as String,
      rol: json['rol'] as String,
      aktif: json['aktif'] as bool,
      bildirimIzni: json['bildirim_izni'] as bool,

      // Çiftçi bilgileri
      il: rolBilgileri['il'] as String?,
      ilce: rolBilgileri['ilce'] as String?,

      // Mühendis bilgileri
      uzmanlikAlani: rolBilgileri['uzmanlik_alani'] as String?,
      diplomaNumarasi: rolBilgileri['diploma_numarasi'] as String?,
      onayDurumu: rolBilgileri['onay_durumu'] as String?,
    );
  }
}
