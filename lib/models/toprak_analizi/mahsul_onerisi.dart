class MahsulOnerisi {
  final String mahsulAdi;
  final double skor;

  const MahsulOnerisi({
    required this.mahsulAdi,
    required this.skor,
  });

  factory MahsulOnerisi.fromJson(
    Map<String, dynamic> json,
  ) {
    return MahsulOnerisi(
      mahsulAdi: json['mahsul'] as String,
      skor: (json['skor'] as num).toDouble(),
    );
  }
}