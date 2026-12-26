class Tarla {
  final int tarlaId;
  final int kullaniciId;
  final int? mahsulId;
  final String? mahsulAdi;
  final String? mahsulKodu;
  final String tarlaAdi;
  final String il;
  final String? ilce;
  final double alanDekar;
  final String? aciklama;
  final bool aktif;
  final DateTime olusturmaTarihi;
  final DateTime guncellemeTarihi;

  const Tarla({
    required this.tarlaId,
    required this.kullaniciId,
    this.mahsulId,
    this.mahsulAdi,
    this.mahsulKodu,
    required this.tarlaAdi,
    required this.il,
    this.ilce,
    required this.alanDekar,
    this.aciklama,
    required this.aktif,
    required this.olusturmaTarihi,
    required this.guncellemeTarihi,
  });

  String get konum {
    if (ilce == null || ilce!.isEmpty) {
      return il;
    }

    return '$il, $ilce';
  }

  factory Tarla.fromJson(Map<String, dynamic> json) {
    return Tarla(
      tarlaId: json['tarla_id'] as int,
      kullaniciId: json['kullanici_id'] as int,
      mahsulId: json['mahsul_id'] as int?,
      mahsulAdi: json['mahsul_adi'] as String?,
      mahsulKodu: json['mahsul_kodu'] as String?,
      tarlaAdi: json['tarla_adi'] as String,
      il: json['il'] as String,
      ilce: json['ilce'] as String?,
      alanDekar: (json['alan_dekar'] as num).toDouble(),
      aciklama: json['aciklama'] as String?,
      aktif: json['aktif'] as bool,
      olusturmaTarihi: DateTime.parse(json['olusturma_tarihi'] as String),
      guncellemeTarihi: DateTime.parse(json['guncelleme_tarihi'] as String),
    );
  }
}

class TarlaMahsulu {
  final int mahsulId;
  final String mahsulAdi;
  final String mahsulKodu;

  const TarlaMahsulu({
    required this.mahsulId,
    required this.mahsulAdi,
    required this.mahsulKodu,
  });

  factory TarlaMahsulu.fromJson(Map<String, dynamic> json) {
    return TarlaMahsulu(
      mahsulId: json['mahsul_id'] as int,
      mahsulAdi: json['mahsul_adi'] as String,
      mahsulKodu: json['mahsul_kodu'] as String,
    );
  }
}
