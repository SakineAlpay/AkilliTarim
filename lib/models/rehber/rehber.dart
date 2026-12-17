class RehberMahsulu {
  final int mahsulId;
  final String mahsulAdi;
  final String mahsulKodu;
  final String gorselYolu;

  const RehberMahsulu({
    required this.mahsulId,
    required this.mahsulAdi,
    required this.mahsulKodu,
    required this.gorselYolu,
  });

  factory RehberMahsulu.fromJson(Map<String, dynamic> json) {
    return RehberMahsulu(
      mahsulId: json['mahsul_id'] as int,
      mahsulAdi: json['mahsul_adi'] as String,
      mahsulKodu: json['mahsul_kodu'] as String,
      gorselYolu: json['gorsel_yolu'] as String,
    );
  }
}

// ============================================
// REHBER FORM VERILERI
// ============================================

class RehberIcerigi {
  final int mahsulId;
  final String baslik;
  final String ekimBilgisi;
  final String hasatBilgisi;
  final String sulamaBilgisi;
  final String toprakGereksinimi;
  final String? gubrelemeBilgisi;
  final String? hastalikVeZararlilar;
  final String? genelAciklama;
  final String kaynaklar;

  const RehberIcerigi({
    required this.mahsulId,
    required this.baslik,
    required this.ekimBilgisi,
    required this.hasatBilgisi,
    required this.sulamaBilgisi,
    required this.toprakGereksinimi,
    this.gubrelemeBilgisi,
    this.hastalikVeZararlilar,
    this.genelAciklama,
    required this.kaynaklar,
  });

  factory RehberIcerigi.fromJson(Map<String, dynamic> json) {
    return RehberIcerigi(
      mahsulId: json['mahsul_id'] as int,
      baslik: json['baslik'] as String,
      ekimBilgisi: json['ekim_bilgisi'] as String,
      hasatBilgisi: json['hasat_bilgisi'] as String,
      sulamaBilgisi: json['sulama_bilgisi'] as String,
      toprakGereksinimi: json['toprak_gereksinimi'] as String,
      gubrelemeBilgisi: json['gubreleme_bilgisi'] as String?,
      hastalikVeZararlilar: json['hastalik_ve_zararlilar'] as String?,
      genelAciklama: json['genel_aciklama'] as String?,
      kaynaklar: json['kaynaklar'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mahsul_id': mahsulId,
      'baslik': baslik,
      'ekim_bilgisi': ekimBilgisi,
      'hasat_bilgisi': hasatBilgisi,
      'sulama_bilgisi': sulamaBilgisi,
      'toprak_gereksinimi': toprakGereksinimi,
      'gubreleme_bilgisi': gubrelemeBilgisi,
      'hastalik_ve_zararlilar': hastalikVeZararlilar,
      'genel_aciklama': genelAciklama,
      'kaynaklar': kaynaklar,
    };
  }
}

// ============================================
// MAHSUL REHBERI MODELI
// ============================================

class Rehber {
  final int rehberId;
  final int muhendisId;
  final String muhendisAdi;
  final String mahsulAdi;
  final String mahsulKodu;
  final String gorselYolu;

  final RehberIcerigi icerik;

  final String onayDurumu;
  final int? onaylayanId;
  final DateTime? onayTarihi;
  final String? redNedeni;

  final DateTime olusturmaTarihi;
  final DateTime guncellemeTarihi;

  const Rehber({
    required this.rehberId,
    required this.muhendisId,
    required this.muhendisAdi,
    required this.mahsulAdi,
    required this.mahsulKodu,
    required this.gorselYolu,
    required this.icerik,
    required this.onayDurumu,
    this.onaylayanId,
    this.onayTarihi,
    this.redNedeni,
    required this.olusturmaTarihi,
    required this.guncellemeTarihi,
  });

  int get mahsulId => icerik.mahsulId;

  String get baslik => icerik.baslik;

  bool get taslakMi => onayDurumu == 'taslak';

  bool get bekliyorMu => onayDurumu == 'bekliyor';

  bool get onaylandiMi => onayDurumu == 'onaylandi';

  bool get reddedildiMi => onayDurumu == 'reddedildi';

  bool get duzenlenebilir => taslakMi || reddedildiMi || onaylandiMi;

  bool get silinebilir => taslakMi || reddedildiMi;

  bool get onayaGonderilebilir => taslakMi || reddedildiMi;

  String get durumMetni {
    switch (onayDurumu) {
      case 'taslak':
        return 'Taslak';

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

  factory Rehber.fromJson(Map<String, dynamic> json) {
    return Rehber(
      rehberId: json['rehber_id'] as int,
      muhendisId: json['muhendis_id'] as int,
      muhendisAdi: json['muhendis_adi'] as String,
      mahsulAdi: json['mahsul_adi'] as String,
      mahsulKodu: json['mahsul_kodu'] as String,
      gorselYolu: json['gorsel_yolu'] as String,
      icerik: RehberIcerigi.fromJson(json),
      onayDurumu: json['onay_durumu'] as String,
      onaylayanId: json['onaylayan_id'] as int?,
      onayTarihi: json['onay_tarihi'] == null
          ? null
          : DateTime.parse(json['onay_tarihi'] as String),
      redNedeni: json['red_nedeni'] as String?,
      olusturmaTarihi: DateTime.parse(json['olusturma_tarihi'] as String),
      guncellemeTarihi: DateTime.parse(json['guncelleme_tarihi'] as String),
    );
  }
}
