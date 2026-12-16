import 'mahsul_onerisi.dart';

class MahsulDegerlendirmeSonucu {
  final bool basarili;
  final String algoritma;
  final String secilenMahsul;
  final double secilenMahsulSkoru;
  final String durum;
  final bool uyari;
  final String mesaj;
  final MahsulOnerisi enIyiMahsul;
  final List<MahsulOnerisi> alternatifler;
  final Map<String, dynamic> girilenVeriler;
  final String bilgilendirme;

  const MahsulDegerlendirmeSonucu({
    required this.basarili,
    required this.algoritma,
    required this.secilenMahsul,
    required this.secilenMahsulSkoru,
    required this.durum,
    required this.uyari,
    required this.mesaj,
    required this.enIyiMahsul,
    required this.alternatifler,
    required this.girilenVeriler,
    required this.bilgilendirme,
  });

  factory MahsulDegerlendirmeSonucu.fromJson(
    Map<String, dynamic> json,
  ) {
    return MahsulDegerlendirmeSonucu(
      basarili: json['basarili'] as bool,

      algoritma: json['algoritma'] as String,

      secilenMahsul:
          json['secilen_mahsul'] as String,

      secilenMahsulSkoru:
          (json['secilen_mahsul_skoru'] as num)
              .toDouble(),

      durum: json['durum'] as String,

      uyari: json['uyari'] as bool,

      mesaj: json['mesaj'] as String,

      enIyiMahsul: MahsulOnerisi.fromJson(
        json['en_iyi_mahsul'] as Map<String, dynamic>,
      ),

      alternatifler: (json['alternatifler'] as List)
          .map(
            (veri) => MahsulOnerisi.fromJson(
              veri as Map<String, dynamic>,
            ),
          )
          .toList(),

      girilenVeriler:
          json['girilen_veriler'] as Map<String, dynamic>,

      bilgilendirme: json['bilgilendirme'] as String,
    );
  }
}