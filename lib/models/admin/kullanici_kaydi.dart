class KullaniciKaydi {
  final int kullaniciId;
  final String ad;
  final String soyad;
  final String eposta;
  final String telefon;
  final bool aktif;
  final String rol;
  final String olusturmaTarihi;
  final String? il;
  final String? ilce;
  final String? onayDurumu;

  const KullaniciKaydi({
    required this.kullaniciId,
    required this.ad,
    required this.soyad,
    required this.eposta,
    required this.telefon,
    required this.aktif,
    required this.rol,
    required this.olusturmaTarihi,
    this.il,
    this.ilce,
    this.onayDurumu,
  });

  String get tamAd => '$ad $soyad';

  bool get ciftciMi => rol == 'CIFTCI';

  bool get muhendisMi => rol == 'MUHENDIS';

  String get rolMetni {
    switch (rol) {
      case 'CIFTCI':
        return 'Çiftçi';
      case 'MUHENDIS':
        return 'Ziraat Mühendisi';
      case 'ADMIN':
        return 'Yönetici';
      default:
        return 'Bilinmiyor';
    }
  }

  String get durumMetni => aktif ? 'Aktif' : 'Pasif';

  String get konum {
    final bilgiler = [
      if (il != null && il!.isNotEmpty) il!,
      if (ilce != null && ilce!.isNotEmpty) ilce!,
    ];

    return bilgiler.isEmpty
        ? 'Konum belirtilmemiş'
        : bilgiler.join(', ');
  }

  String get onayDurumuMetni {
    switch (onayDurumu) {
      case 'bekliyor':
        return 'Onay Bekliyor';
      case 'onaylandi':
        return 'Onaylandı';
      case 'reddedildi':
        return 'Reddedildi';
      default:
        return 'Onay gerekmiyor';
    }
  }

  factory KullaniciKaydi.fromJson(
    Map<String, dynamic> json,
  ) {
    return KullaniciKaydi(
      kullaniciId: json['kullanici_id'] as int,
      ad: json['ad'] as String,
      soyad: json['soyad'] as String,
      eposta: json['eposta'] as String,
      telefon: json['telefon'] as String,
      aktif: json['aktif'] as bool,
      rol: json['rol'] as String,
      olusturmaTarihi: json['olusturma_tarihi'] as String,
      il: json['il'] as String?,
      ilce: json['ilce'] as String?,
      onayDurumu: json['onay_durumu'] as String?,
    );
  }
}