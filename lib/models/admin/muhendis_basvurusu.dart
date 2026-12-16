class MuhendisBasvurusu {
  final int kullaniciId;
  final String ad;
  final String soyad;
  final String eposta;
  final String telefon;
  final bool aktif;
  final DateTime olusturmaTarihi;
  final String uzmanlikAlani;
  final String diplomaNumarasi;
  final String onayDurumu;
  final DateTime? onayTarihi;
  final int? onaylayanId;
  final String? redNedeni;

  const MuhendisBasvurusu({
    required this.kullaniciId,
    required this.ad,
    required this.soyad,
    required this.eposta,
    required this.telefon,
    required this.aktif,
    required this.olusturmaTarihi,
    required this.uzmanlikAlani,
    required this.diplomaNumarasi,
    required this.onayDurumu,
    this.onayTarihi,
    this.onaylayanId,
    this.redNedeni,
  });

  String get tamAd => '$ad $soyad';

  bool get bekliyorMu => onayDurumu == 'bekliyor';

  bool get onaylandiMi => onayDurumu == 'onaylandi';

  bool get reddedildiMi => onayDurumu == 'reddedildi';

  String get durumMetni {
    switch (onayDurumu) {
      case 'bekliyor':
        return 'Onay Bekliyor';
      case 'onaylandi':
        return 'Onaylandı';
      case 'reddedildi':
        return 'Reddedildi';
      default:
        return 'Bilinmiyor';
    }
  }

  factory MuhendisBasvurusu.fromJson(
    Map<String, dynamic> json,
  ) {
    return MuhendisBasvurusu(
      kullaniciId: json['kullanici_id'] as int,
      ad: json['ad'] as String,
      soyad: json['soyad'] as String,
      eposta: json['eposta'] as String,
      telefon: json['telefon'] as String,
      aktif: json['aktif'] as bool,
      olusturmaTarihi: _tarihDonustur(
        json['olusturma_tarihi'] as String,
      ),
      uzmanlikAlani: json['uzmanlik_alani'] as String,
      diplomaNumarasi: json['diploma_numarasi'] as String,
      onayDurumu: json['onay_durumu'] as String,
      onayTarihi: json['onay_tarihi'] != null
          ? _tarihDonustur(json['onay_tarihi'] as String)
          : null,
      onaylayanId: json['onaylayan_id'] as int?,
      redNedeni: json['red_nedeni'] as String?,
    );
  }

  static DateTime _tarihDonustur(String tarih) {
    final isoTarih = DateTime.tryParse(tarih);

    if (isoTarih != null) {
      return isoTarih.toLocal();
    }

    // Flask tarafindan donen HTTP tarih bicimi.
    final aylar = {
      'Jan': 1,
      'Feb': 2,
      'Mar': 3,
      'Apr': 4,
      'May': 5,
      'Jun': 6,
      'Jul': 7,
      'Aug': 8,
      'Sep': 9,
      'Oct': 10,
      'Nov': 11,
      'Dec': 12,
    };

    final parcalar = tarih.trim().split(RegExp(r'\s+'));

    if (parcalar.length != 6) {
      throw FormatException('Geçersiz tarih biçimi', tarih);
    }

    final saat = parcalar[4].split(':');

    return DateTime.utc(
      int.parse(parcalar[3]),
      aylar[parcalar[2]]!,
      int.parse(parcalar[1]),
      int.parse(saat[0]),
      int.parse(saat[1]),
      int.parse(saat[2]),
    ).toLocal();
  }
}