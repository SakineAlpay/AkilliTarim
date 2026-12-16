class ApiConfig {
  ApiConfig._();

  // Backend adresi
  static const String temelAdres = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:5000',
  );

  // Sunucu saglik kontrolu
  static const String saglikAdresi =
      '$temelAdres/api/saglik';

  // Mahsul tahmin adresi
  static const String mahsulTahminAdresi =
      '$temelAdres/api/mahsul/tahmin';

  // Akilli mahsul degerlendirme adresi
  static const String mahsulDegerlendirmeAdresi =
      '$temelAdres/api/mahsul/degerlendir';

  // Kullanici kaydi
  static const String kayitAdresi =
      '$temelAdres/api/kimlik/kayit';

  // Kullanici girisi
  static const String girisAdresi =
      '$temelAdres/api/kimlik/giris';

  // Oturum kontrolu
  static const String oturumAdresi =
      '$temelAdres/api/kimlik/oturum';

  // Guvenli cikis
  static const String cikisAdresi =
      '$temelAdres/api/kimlik/cikis';

  // Profil islemleri
  static const String profilAdresi =
      '$temelAdres/api/profil';

  // Sifre degistirme
  static const String sifreDegistirmeAdresi =
      '$temelAdres/api/profil/sifre';

  // Maksimum istek bekleme suresi
  static const Duration zamanAsimi =
      Duration(seconds: 15);
}