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