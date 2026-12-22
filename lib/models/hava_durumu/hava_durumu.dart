class HavaDurumu {
  final String il;
  final String? ilce;
  final AnlikHavaDurumu anlik;
  final List<GunlukTahmin> haftalikTahmin;
  final List<HavaUyarisi> uyarilar;

  HavaDurumu({
    required this.il,
    this.ilce,
    required this.anlik,
    required this.haftalikTahmin,
    required this.uyarilar,
  });

  factory HavaDurumu.fromJson(Map<String, dynamic> json) {
    return HavaDurumu(
      il: json['konum']['il'],
      ilce: json['konum']['ilce'],
      anlik: AnlikHavaDurumu.fromJson(
        json['anlik_hava_durumu'],
      ),
      haftalikTahmin: (json['haftalik_tahmin'] as List)
          .map((e) => GunlukTahmin.fromJson(e))
          .toList(),
      uyarilar: (json['uyarilar'] as List)
          .map((e) => HavaUyarisi.fromJson(e))
          .toList(),
    );
  }
}

class AnlikHavaDurumu {
  final DateTime zaman;
  final double? sicaklik;
  final int? nem;
  final double? hissedilenSicaklik;
  final double? ruzgarHizi;
  final int? havaKodu;

  AnlikHavaDurumu({
    required this.zaman,
    this.sicaklik,
    this.nem,
    this.hissedilenSicaklik,
    this.ruzgarHizi,
    this.havaKodu,
  });

  factory AnlikHavaDurumu.fromJson(
    Map<String, dynamic> json,
  ) {
    return AnlikHavaDurumu(
      zaman: DateTime.parse(json['zaman']),
      sicaklik: (json['sicaklik'] as num?)?.toDouble(),
      nem: (json['nem'] as num?)?.toInt(),
      hissedilenSicaklik:
          (json['hissedilen_sicaklik'] as num?)?.toDouble(),
      ruzgarHizi:
          (json['ruzgar_hizi'] as num?)?.toDouble(),
      havaKodu: (json['hava_kodu'] as num?)?.toInt(),
    );
  }
}

class GunlukTahmin {
  final DateTime tarih;
  final double? maksimumSicaklik;
  final double? minimumSicaklik;
  final int? yagisIhtimali;
  final double? yagisMiktari;
  final int? havaKodu;

  GunlukTahmin({
    required this.tarih,
    this.maksimumSicaklik,
    this.minimumSicaklik,
    this.yagisIhtimali,
    this.yagisMiktari,
    this.havaKodu,
  });

  factory GunlukTahmin.fromJson(
    Map<String, dynamic> json,
  ) {
    return GunlukTahmin(
      tarih: DateTime.parse(json['tarih']),
      maksimumSicaklik:
          (json['maksimum_sicaklik'] as num?)?.toDouble(),
      minimumSicaklik:
          (json['minimum_sicaklik'] as num?)?.toDouble(),
      yagisIhtimali:
          (json['yagis_ihtimali'] as num?)?.toInt(),
      yagisMiktari:
          (json['yagis_miktari'] as num?)?.toDouble(),
      havaKodu: (json['hava_kodu'] as num?)?.toInt(),
    );
  }
}

class HavaUyarisi {
  final DateTime tarih;
  final String tur;
  final String seviye;
  final String baslik;
  final String mesaj;

  HavaUyarisi({
    required this.tarih,
    required this.tur,
    required this.seviye,
    required this.baslik,
    required this.mesaj,
  });

  factory HavaUyarisi.fromJson(
    Map<String, dynamic> json,
  ) {
    return HavaUyarisi(
      tarih: DateTime.parse(json['tarih']),
      tur: json['tur'],
      seviye: json['seviye'],
      baslik: json['baslik'],
      mesaj: json['mesaj'],
    );
  }
}