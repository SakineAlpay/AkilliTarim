class SistemIstatistikleri {
  final int toplamKullanici;
  final int aktifKullanici;
  final int pasifKullanici;
  final int toplamCiftci;
  final int toplamMuhendis;
  final int bekleyenBasvuru;
  final int onaylananMuhendis;
  final int reddedilenBasvuru;
  final int toplamTarla;
  final int toplamAnaliz;
  final int toplamMahsul;
  final int toplamDanismanlik;

  const SistemIstatistikleri({
    required this.toplamKullanici,
    required this.aktifKullanici,
    required this.pasifKullanici,
    required this.toplamCiftci,
    required this.toplamMuhendis,
    required this.bekleyenBasvuru,
    required this.onaylananMuhendis,
    required this.reddedilenBasvuru,
    required this.toplamTarla,
    required this.toplamAnaliz,
    required this.toplamMahsul,
    required this.toplamDanismanlik,
  });

  double get aktifKullaniciOrani {
    if (toplamKullanici == 0) return 0;

    return aktifKullanici / toplamKullanici * 100;
  }

  double get muhendisOnayOrani {
    if (toplamMuhendis == 0) return 0;

    return onaylananMuhendis / toplamMuhendis * 100;
  }

  factory SistemIstatistikleri.fromJson(
    Map<String, dynamic> json,
  ) {
    return SistemIstatistikleri(
      toplamKullanici: json['toplam_kullanici'] as int,
      aktifKullanici: json['aktif_kullanici'] as int,
      pasifKullanici: json['pasif_kullanici'] as int,
      toplamCiftci: json['toplam_ciftci'] as int,
      toplamMuhendis: json['toplam_muhendis'] as int,
      bekleyenBasvuru: json['bekleyen_basvuru'] as int,
      onaylananMuhendis: json['onaylanan_muhendis'] as int,
      reddedilenBasvuru: json['reddedilen_basvuru'] as int,
      toplamTarla: json['toplam_tarla'] as int,
      toplamAnaliz: json['toplam_analiz'] as int,
      toplamMahsul: json['toplam_mahsul'] as int,
      toplamDanismanlik: json['toplam_danismanlik'] as int,
    );
  }
}