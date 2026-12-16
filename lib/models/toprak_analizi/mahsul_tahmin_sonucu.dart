import 'mahsul_onerisi.dart';

class MahsulTahminSonucu {
  final bool basarili;
  final String algoritma;
  final String tahmin;
  final List<MahsulOnerisi> oneriler;
  final Map<String, dynamic> girilenVeriler;

  const MahsulTahminSonucu({
    required this.basarili,
    required this.algoritma,
    required this.tahmin,
    required this.oneriler,
    required this.girilenVeriler,
  });

  factory MahsulTahminSonucu.fromJson(
    Map<String, dynamic> json,
  ) {
    return MahsulTahminSonucu(
      basarili: json['basarili'] as bool,

      algoritma: json['algoritma'] as String,

      tahmin: json['tahmin'] as String,

      oneriler: (json['oneriler'] as List)
          .map(
            (veri) => MahsulOnerisi.fromJson(
              veri as Map<String, dynamic>,
            ),
          )
          .toList(),

      girilenVeriler:
          json['girilen_veriler'] as Map<String, dynamic>,
    );
  }
}