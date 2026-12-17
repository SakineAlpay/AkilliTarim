import '../toprak_analizi/toprak_verisi.dart';

class AnalizOzeti {
  final int analizId;
  final int? tarlaId;
  final String? tarlaAdi;
  final String analizTuru;
  final String algoritma;
  final DateTime analizTarihi;
  final String? onerilenMahsul;
  final double? oneriSkoru;
  final String? secilenMahsul;
  final double? secilenMahsulSkoru;
  final String? durum;
  final bool? uyari;

  const AnalizOzeti({
    required this.analizId,
    this.tarlaId,
    this.tarlaAdi,
    required this.analizTuru,
    required this.algoritma,
    required this.analizTarihi,
    this.onerilenMahsul,
    this.oneriSkoru,
    this.secilenMahsul,
    this.secilenMahsulSkoru,
    this.durum,
    this.uyari,
  });

  bool get toprakAnaliziMi => analizTuru == 'toprak_analizi';

  String get turAdi => toprakAnaliziMi ? 'Toprak Analizi' : 'Mahsul Kontrolü';

  String get tarihMetni {
    final tarih = analizTarihi.toLocal();

    final gun = tarih.day.toString().padLeft(2, '0');
    final ay = tarih.month.toString().padLeft(2, '0');
    final saat = tarih.hour.toString().padLeft(2, '0');
    final dakika = tarih.minute.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year} • $saat:$dakika';
  }

  factory AnalizOzeti.fromJson(Map<String, dynamic> json) {
    return AnalizOzeti(
      analizId: json['analiz_id'] as int,
      tarlaId: json['tarla_id'] as int?,
      tarlaAdi: json['tarla_adi'] as String?,
      analizTuru: json['analiz_turu'] as String,
      algoritma: json['algoritma'] as String,

      analizTarihi: DateTime.parse(json['analiz_tarihi'] as String),

      onerilenMahsul: json['onerilen_mahsul'] as String?,
      oneriSkoru: (json['oneri_skoru'] as num?)?.toDouble(),
      secilenMahsul: json['secilen_mahsul'] as String?,

      secilenMahsulSkoru: (json['secilen_mahsul_skoru'] as num?)?.toDouble(),

      durum: json['durum'] as String?,
      uyari: json['uyari'] as bool?,
    );
  }
}

// ============================================
// ANALIZ ONERILERI
// ============================================

class AnalizOnerisi {
  final int mahsulId;
  final String mahsulKodu;
  final String mahsulAdi;
  final double skor;
  final int sira;

  const AnalizOnerisi({
    required this.mahsulId,
    required this.mahsulKodu,
    required this.mahsulAdi,
    required this.skor,
    required this.sira,
  });

  factory AnalizOnerisi.fromJson(Map<String, dynamic> json) {
    return AnalizOnerisi(
      mahsulId: json['mahsul_id'] as int,
      mahsulKodu: json['mahsul_kodu'] as String,
      mahsulAdi: json['mahsul_adi'] as String,
      skor: (json['skor'] as num).toDouble(),
      sira: json['sira'] as int,
    );
  }
}

// ============================================
// MAHSUL DEGERLENDIRMESI
// ============================================

class AnalizDegerlendirmesi {
  final int mahsulId;
  final String mahsulKodu;
  final String mahsulAdi;
  final double modelSkoru;
  final String durum;
  final bool uyari;
  final String mesaj;

  const AnalizDegerlendirmesi({
    required this.mahsulId,
    required this.mahsulKodu,
    required this.mahsulAdi,
    required this.modelSkoru,
    required this.durum,
    required this.uyari,
    required this.mesaj,
  });

  String get durumAdi {
    switch (durum) {
      case 'yuksek':
        return 'Yüksek';
      case 'orta':
        return 'Orta';
      case 'dusuk':
        return 'Düşük';
      default:
        return 'Bilinmiyor';
    }
  }

  factory AnalizDegerlendirmesi.fromJson(Map<String, dynamic> json) {
    return AnalizDegerlendirmesi(
      mahsulId: json['mahsul_id'] as int,
      mahsulKodu: json['mahsul_kodu'] as String,
      mahsulAdi: json['mahsul_adi'] as String,
      modelSkoru: (json['model_skoru'] as num).toDouble(),
      durum: json['durum'] as String,
      uyari: json['uyari'] as bool,
      mesaj: json['mesaj'] as String,
    );
  }
}

// ============================================
// ANALIZ DETAYI
// ============================================

class AnalizDetayi {
  final AnalizOzeti ozet;
  final ToprakVerisi toprakVerisi;
  final List<AnalizOnerisi> oneriler;
  final AnalizDegerlendirmesi? degerlendirme;

  const AnalizDetayi({
    required this.ozet,
    required this.toprakVerisi,
    required this.oneriler,
    this.degerlendirme,
  });

  factory AnalizDetayi.fromJson(Map<String, dynamic> json) {
    return AnalizDetayi(
      ozet: AnalizOzeti.fromJson(json),

      toprakVerisi: ToprakVerisi(
        azot: (json['azot'] as num).toDouble(),
        fosfor: (json['fosfor'] as num).toDouble(),
        potasyum: (json['potasyum'] as num).toDouble(),
        sicaklik: (json['sicaklik'] as num).toDouble(),
        nem: (json['nem'] as num).toDouble(),
        ph: (json['ph'] as num).toDouble(),
        yagis: (json['yagis'] as num).toDouble(),
      ),

      oneriler: (json['oneriler'] as List<dynamic>)
          .map((veri) => AnalizOnerisi.fromJson(veri as Map<String, dynamic>))
          .toList(),

      degerlendirme: json['degerlendirme'] == null
          ? null
          : AnalizDegerlendirmesi.fromJson(
              json['degerlendirme'] as Map<String, dynamic>,
            ),
    );
  }
}
