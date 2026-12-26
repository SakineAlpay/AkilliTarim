# Akıllı Tarım - UI/UX Tasarım Dokümanı

## 1. Genel Tasarım Yaklaşımı

- Doğa ve tarım temalı modern bir arayüz kullanılmalıdır.
- Yeşil renk ağırlıklı mevcut tasarım korunmalıdır.
- Flutter Material 3 kullanılmalıdır.
- Uygulama dili Türkçe olmalıdır.
- Açık tema kullanılmalıdır.
- Arayüz sade, anlaşılır ve kullanıcı dostu olmalıdır.
- Mevcut mahsul ve tarım görselleri korunmalıdır.
- Bütün kullanıcı rollerinde ortak tasarım dili kullanılmalıdır.

## 2. Renk Paleti

Renkler UygulamaRenkleri sınıfında merkezi olarak
tanımlanmalıdır.

Dosya adı: renkler.dart

| Sabit adı | HEX kodu | Kullanım amacı |
|---|---|---|
| anaRenk | #205B39 | Ana butonlar ve başlıklar |
| yardimciRenk | #81AD68 | İkincil bileşenler ve kenarlıklar |
| arkaPlan | #F5F7EE | Ekran arka planı |
| beyaz | #FFFFFF | Kartlar ve form alanları |
| mavi | #4B8FB8 | Bilgilendirme bileşenleri |
| uyari | #D5A34F | Uyarılar |
| hata | #C94C4C | Hata mesajları |
| yaziRengi | #26382B | Genel metinler |

Renkler ekran içerisinde tekrar tanımlanmamalıdır.
UygulamaRenkleri sınıfı üzerinden kullanılmalıdır.

## 3. Tema Yapılandırması

Dosya adı: tema.dart
Sınıf adı: UygulamaTemasi
Tema değişkeni: acikTema

ThemeData özellikleri:

- useMaterial3: true
- primaryColor: anaRenk
- scaffoldBackgroundColor: arkaPlan

ColorScheme.fromSeed özellikleri:

- seedColor: anaRenk
- primary: anaRenk
- secondary: yardimciRenk
- surface: beyaz
- error: hata

## 4. Tipografi

| Metin türü | Boyut | Kalınlık | Renk |
|---|---|---|---|
| headlineLarge | 28 | bold | #26382B |
| titleLarge | 22 | bold | #26382B |
| bodyMedium | 15 | Varsayılan | #26382B |
| AppBar başlığı | 22 | bold | #205B39 |
| Buton metni | 16 | w600 | #FFFFFF |

Özel yazı tipi tanımlanmamıştır.
Flutter Material varsayılan yazı tipi kullanılmalıdır.

Tüm ölçüler Flutter logical pixel birimindedir.

## 5. AppBar Tasarımı

- Arka plan rengi: #F5F7EE
- Ön plan rengi: #205B39
- Başlık boyutu: 22
- Başlık kalınlığı: bold
- elevation: 0
- centerTitle: false
- Başlık sola hizalanmalıdır.

## 6. Ana Buton Tasarımı

ElevatedButtonThemeData kullanılmalıdır.

| Özellik | Değer |
|---|---|
| Arka plan | #205B39 |
| Metin rengi | #FFFFFF |
| Minimum genişlik | 0 |
| Minimum yükseklik | 52 |
| Köşe yuvarlaklığı | 14 |
| elevation | 0 |
| Metin boyutu | 16 |
| Metin kalınlığı | w600 |

Yeni ekranlar için kurallar:

- Form gönderim butonları tam genişlikte olmalıdır.
- İşlem sırasında yükleniyor göstergesi kullanılmalıdır.
- İşlem sırasında buton pasif hale getirilmelidir.
- Silme işlemlerinde kullanıcıdan onay alınmalıdır.

## 7. Form Alanları

InputDecorationTheme kullanılmalıdır.

| Özellik | Değer |
|---|---|
| filled | true |
| Dolgu rengi | #FFFFFF |
| İç boşluk | 16 |
| Köşe yuvarlaklığı | 12 |
| Normal kenarlık | #81AD68 |
| Odaklanmış kenarlık | #205B39 |
| Odaklanmış kenarlık kalınlığı | 2 |

Yeni form ekranları için kurallar:

- TextFormField kullanılmalıdır.
- Form ve GlobalKey ile validasyon yapılmalıdır.
- Zorunlu alanlar boş bırakılamamalıdır.
- Hata mesajları Türkçe olmalıdır.
- Şifre alanlarında gösterme ve gizleme bulunmalıdır.
- Rol seçiminde DropdownButtonFormField kullanılmalıdır.
- Seçilen role göre gerekli alanlar dinamik gösterilmelidir.

## 8. Responsive Tasarım Kuralları

- Ekran taşmaları engellenmelidir.
- Gerekli ekranlarda SafeArea kullanılmalıdır.
- Uzun formlarda SingleChildScrollView kullanılmalıdır.
- Dinamik listelerde ListView.builder kullanılmalıdır.
- Gerekli yerlerde Expanded ve Flexible kullanılmalıdır.
- Klavye açıldığında form alanlarına erişilebilmelidir.
- Sabit ekran genişliğine bağımlı tasarım yapılmamalıdır.
- Farklı Android ekran boyutlarında test yapılmalıdır.

## 9. Ekran Durumları

Veri kullanan ekranlarda aşağıdaki durumlar yönetilmelidir.

### Loading State
- CircularProgressIndicator kullanılmalıdır.
- Ana tema rengi kullanılmalıdır.
- Tekrarlanan istekler engellenmelidir.

### Empty State
- Veri bulunmadığını açıklayan metin gösterilmelidir.
- Uygun bir ikon kullanılmalıdır.
- Gerekirse yeni kayıt oluşturma butonu bulunmalıdır.

### Error State
- Hata kullanıcıya Türkçe olarak açıklanmalıdır.
- Hata rengi #C94C4C olmalıdır.
- Uygun işlemlerde tekrar deneme butonu bulunmalıdır.
- Teknik hata ayrıntıları kullanıcıya gösterilmemelidir.

### Success State
- İşlemin başarılı olduğu kullanıcıya bildirilmelidir.
- Gerektiğinde SnackBar kullanılmalıdır.
- İlgili ekranın verileri güncellenmelidir.

## 10. Görsel Kullanım Kuralları

- Mevcut assets klasörü korunmalıdır.
- Mahsul görselleri ilgili mahsul kodlarıyla eşleşmelidir.
- Görsellerin en-boy oranları bozulmamalıdır.
- Eksik görseller için alternatif bileşen gösterilmelidir.
- Yerel görseller pubspec.yaml dosyasında tanımlanmalıdır.
- Mevcut görseller gereksiz yere değiştirilmemelidir.

## 11. PDD Tasarım Kuralları

- Yapay zekâ mevcut renk paletini değiştirmemelidir.
- Ortak tema sınıfları kullanılmalıdır.
- Mevcut çalışan ekranların tasarımı korunmalıdır.
- Her ekranın bileşenleri, yerleşimi ve davranışları
  ilgili modül dokümanında ayrıntılı tanımlanmalıdır.
- Ekranlara ait referans görseller dokümante edilmelidir.
- Yeni ekranlar mevcut tasarım diliyle uyumlu olmalıdır.
- Yeniden üretilen ekranlar referans ekranlarla
  karşılaştırılarak değerlendirilmelidir.

## 12. Navigasyon ve mobil kabul

| Rol | İlk görünüm | Ana rota | Sonuç |
|---|---|---|---|
| Çiftçi | Kullanıcı adı, hava ve araçlar | Tarla → Analiz → Sonuç → Geçmiş | Kayıt açılır ve danışmanlıkta seçilir |
| Mühendis | İş kartları | Gelen talep → Kabul → Analiz → Tavsiye | Tamamlananlarda görünür |
| Admin | Yönetim paneli | Başvuru → Karar → İstatistikler | Sayaçlar güncellenir |

360 ve 800 mantıksal pikselde, büyütülmüş metinle ve klavye açıkken formu sınayın. Mahsul kodunun yardım satırı açıklama etiketine taşmamalıdır. Onay öncesi iptal durumunda alanlar korunmalıdır. Başarısız yüklemede önceki fotoğraf silinmemelidir.

## Ekran ve form eşleştirmesi

Yollar lib/screens altındadır. Ortak form ve ekran sarmalayıcıları bağımsız işlev olarak saymayın.

| Bileşen | Dosya | İstem |
|---|---|---|
| AdminAnaEkrani | `admin/admin_ana_ekrani.dart` | P-16 |
| BolgeUyariEkrani | `admin/bolge_uyari_ekrani.dart` | P-15 |
| KatalogEkrani | `admin/katalog_ekrani.dart` | P-14 |
| KullaniciYonetimiEkrani | `admin/kullanici_yonetimi_ekrani.dart` | P-13 |
| MuhendisBasvurulariEkrani | `admin/muhendis_basvurulari_ekrani.dart` | P-13 |
| SistemIstatistikleriEkrani | `admin/sistem_istatistikleri_ekrani.dart` | P-17 |
| AnaEkran | `ana_ekran.dart` | P-16 |
| AnaSayfa | `ana_sayfa.dart` | P-16 |
| AnalizDetayEkrani | `analiz/analiz_detay_ekrani.dart` | P-05 |
| AnalizFormu | `analiz/analiz_formu.dart` | P-05 |
| AnalizGecmisiEkrani | `analiz/analiz_gecmisi_ekrani.dart` | P-05 |
| BesinEkrani | `besin/besin_ekrani.dart` | P-11 |
| BildirimlerEkrani | `bildirimler_ekrani.dart` | P-18 |
| DanismanlikEkrani | `danismanlik/danismanlik_ekrani.dart` | P-12 |
| GelirGiderEkrani | `gelir_gider/gelir_gider_ekrani.dart` | P-09 |
| HavaDurumuEkrani | `hava_durumu/hava_durumu_ekrani.dart` | P-07 |
| BaslangicEkrani | `kimlik/baslangic_ekrani.dart` | P-02 |
| GirisEkrani | `kimlik/giris_ekrani.dart` | P-02 |
| KayitEkrani | `kimlik/kayit_ekrani.dart` | P-02 |
| MahsulKontrolEkrani | `mahsul_kontrolu/mahsul_kontrol_ekrani.dart` | P-05 |
| MahsulKontrolSonucEkrani | `mahsul_kontrolu/mahsul_kontrol_sonuc_ekrani.dart` | P-05 |
| MuhendisAnaEkrani | `muhendis/muhendis_ana_ekrani.dart` | P-16 |
| BildirimAyarlariEkrani | `profil/bildirim_ayarlari_ekrani.dart` | P-18 |
| ProfilDuzenlemeEkrani | `profil/profil_duzenleme_ekrani.dart` | P-03 |
| ProfilEkrani | `profil/profil_ekrani.dart` | P-03 |
| SifreDegistirmeEkrani | `profil/sifre_degistirme_ekrani.dart` | P-03 |
| RehberDetayEkrani | `rehber/rehber_detay_ekrani.dart` | P-06 |
| RehberFormEkrani | `rehber/rehber_form_ekrani.dart` | P-06 |
| RehberListeEkrani | `rehber/rehber_liste_ekrani.dart` | P-06 |
| SulamaEkrani | `sulama/sulama_ekrani.dart` | P-10 |
| TakvimEkrani | `takvim/takvim_ekrani.dart` | P-08 |
| TarlaDetayEkrani | `tarla/tarla_detay_ekrani.dart` | P-04 |
| TarlaFormEkrani | `tarla/tarla_form_ekrani.dart` | P-04 |
| TarlalarimEkrani | `tarla/tarlalarim_ekrani.dart` | P-04 |
| ToprakAnaliziEkrani | `toprak_analizi/toprak_analizi_ekrani.dart` | P-05 |
| ToprakAnaliziSonucEkrani | `toprak_analizi/toprak_analizi_sonuc_ekrani.dart` | P-05 |
| YardimEkrani | `uygulama_bilgileri.dart` | P-16 |
| HakkindaEkrani | `uygulama_bilgileri.dart` | P-16 |
