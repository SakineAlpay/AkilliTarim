# Akıllı Tarım - Teknik Mimari

## 1. Sistem Mimarisi

Uygulama istemci-sunucu mimarisiyle geliştirilecektir.

Sistem dört temel bileşenden oluşacaktır:

- Flutter mobil uygulaması
- Python Flask backend
- PostgreSQL veritabanı
- Makine öğrenmesi tahmin sistemi

Mobil uygulama veritabanına doğrudan erişmeyecektir.
Tüm veri işlemleri REST API üzerinden gerçekleştirilecektir.

## 2. Teknolojiler ve Kütüphaneler

### Mobil Uygulama
- Flutter
- Dart
- Material Design
- http
- flutter_secure_storage

### Backend
- Python
- Flask
- Flask-CORS
- Flask-JWT-Extended
- psycopg2-binary
- python-dotenv
- Werkzeug
- Flask-Limiter

### Makine Öğrenmesi
- Scikit-learn
- NumPy
- Pandas
- Joblib
- Random Forest

### Veritabanı
- PostgreSQL

## 3. Mobil Uygulama Mimarisi

Katmanlı mimari kullanılacaktır.

Mevcut klasör yapısı korunacak ve ihtiyaç duyulduğunda
aşağıdaki sorumluluklara uygun klasörler eklenecektir.

- core: Ortak yapılandırmalar ve sabitler
- models: Veri modelleri
- services: API iletişimi
- repositories: Veri erişim işlemleri
- providers: Uygulama durum yönetimi
- screens: Kullanıcı ekranları
- widgets: Tekrar kullanılabilir arayüz bileşenleri

Ekranlara ait iş mantığı mümkün olduğunca arayüz
kodlarından ayrılmalıdır.

## 4. Backend Mimarisi

Backend katmanları aşağıdaki sorumluluklara sahip olacaktır:

- routes: API endpointleri
- services: İş kuralları
- repositories: Veritabanı işlemleri
- database: Veritabanı bağlantısı ve SQL dosyaları
- models: Veri modelleri
- utils: Yardımcı fonksiyonlar
- middleware: Kimlik doğrulama ve yetkilendirme
- tests: Backend testleri

Mevcut makine öğrenmesi dosyaları ve çalışan API
servisleri korunmalıdır.

## 5. Veri Akışı

1. Kullanıcı Flutter ekranından işlem başlatır.
2. Mobil uygulama form verilerini doğrular.
3. API servisi Flask backend'e HTTP isteği gönderir.
4. Backend kimlik doğrulama ve yetki kontrolü yapar.
5. İstek verileri backend tarafından doğrulanır.
6. İlgili iş kuralları uygulanır.
7. Gerektiğinde PostgreSQL veya makine öğrenmesi
   modeli kullanılır.
8. Sonuç JSON formatında mobil uygulamaya döndürülür.
9. Mobil uygulama sonucu kullanıcıya gösterir.

## 6. API Standartları

- API adresleri /api/ ile başlamalıdır.
- Veri alışverişinde JSON kullanılmalıdır.
- GET: Veri görüntüleme
- POST: Veri oluşturma
- PUT veya PATCH: Veri güncelleme
- DELETE: Veri silme
- Korumalı isteklerde Authorization başlığı kullanılmalıdır.

### HTTP Durum Kodları

- 200: Başarılı işlem
- 201: Başarılı kayıt
- 400: Geçersiz istek
- 401: Kimlik doğrulama hatası
- 403: Yetkisiz işlem
- 404: Kayıt bulunamadı
- 409: Çakışan kayıt
- 500: Sunucu hatası

Mevcut API sözleşmeleri korunmalıdır.
Yeni endpointlerin istek ve yanıt modelleri ilgili
modül dokümanlarında ayrıntılı tanımlanmalıdır.

## 7. Kimlik Doğrulama

- Ortak giriş ekranı kullanılacaktır.
- Ortak kayıt ekranı kullanılacaktır.
- Kayıt sırasında rol açılır listeden seçilecektir.
- Kullanıcı rolleri CIFTCI, MUHENDIS ve ADMIN olacaktır.
- JWT tabanlı kimlik doğrulama kullanılacaktır.
- Şifreler güvenli hash algoritmasıyla saklanacaktır.
- Token bilgileri flutter_secure_storage ile saklanacaktır.
- Backend tarafında rol ve veri sahipliği kontrol edilecektir.
- JWT erişim tokenının varsayılan geçerlilik süresi 60 dakikadır.
- İlk sürümde refresh token kullanılmayacaktır.
- Token sürümü kontrolü uygulanacaktır.
- Flask-Limiter ile istekler sınırlandırılacaktır.
- Giriş işlemi dakikada 5 istekle sınırlandırılacaktır.
- Kayıt işlemi dakikada 3 istekle sınırlandırılacaktır.
- Şifre değiştirme işlemi dakikada 3 istekle sınırlandırılacaktır.

Admin hesabı backend tarafındaki admin_olustur.py
dosyasıyla güvenli biçimde oluşturulacaktır.

## 8. Makine Öğrenmesi Entegrasyonu

- Mevcut Random Forest modeli korunacaktır.
- Model backend başlatılırken belleğe yüklenecektir.
- Model girdileri eğitimde kullanılan sırayla hazırlanacaktır:
  - Azot
  - Fosfor
  - Potasyum
  - Sıcaklık
  - Nem
  - pH
  - Yağış
- Tahmin sonuçları API üzerinden sunulacaktır.
- Her API isteğinde model yeniden eğitilmeyecektir.
- Model dosyaları ve eğitim süreci dokümante edilecektir.

## 9. Ortam Yapılandırması

- Geliştirme ortamında yerel backend kullanılacaktır.
- Android emülatöründen yerel backend'e erişim için
  10.0.2.2 adresi kullanılacaktır.
- Nihai uygulamada uzaktan erişilebilir backend kullanılacaktır.
- Üretim ortamında HTTPS kullanılacaktır.
- API adresi merkezi bir yapılandırmadan yönetilecektir.
- Veritabanı şifresi ve JWT anahtarı .env dosyasında tutulacaktır.
- Gizli bilgiler GitHub deposuna yüklenmeyecektir.
- .env.example dosyası hazırlanacaktır.

## 10. Hata ve Durum Yönetimi

Tüm veri kullanan ekranlarda aşağıdaki durumlar
ele alınmalıdır:

- Başlangıç durumu
- Yükleniyor durumu
- Başarılı işlem durumu
- Boş veri durumu
- Hata durumu
- İnternet bağlantısı hatası
- Oturum süresinin dolması

## 11. Kodlama Standartları

- Değişken, metot ve sınıf isimleri Türkçe olmalıdır.
- Kod isimlendirmelerinde Türkçe özel karakter kullanılmamalıdır.
- Flutter sınıflarında PascalCase kullanılmalıdır.
- Dart değişken ve metotlarında camelCase kullanılmalıdır.
- Python değişken ve fonksiyonlarında snake_case kullanılmalıdır.
- Tekrarlanan kodlar ortak bileşenlere ayrılmalıdır.
- Sabit veriler merkezi olarak yönetilmelidir.
- Mevcut çalışan özellikler korunmalıdır.

## 12. Test Stratejisi

- Python birim testleri
- API entegrasyon testleri
- Flutter widget testleri
- Form validasyon testleri
- Kimlik doğrulama testleri
- Rol bazlı yetkilendirme testleri
- Veri sahipliği testleri
- Makine öğrenmesi tahmin testleri
- Android emülatör kullanıcı senaryoları

## 13. PDD Geliştirme Kuralları

- Her modülün gereksinimleri kodlamadan önce hazırlanmalıdır.
- Prompt dosyalarında ilgili gereksinim kodları belirtilmelidir.
- Oluşturulacak ve değiştirilecek dosyalar tanımlanmalıdır.
- Kütüphanelerin sürümleri kayıt altına alınmalıdır.
- Ekran tasarımları ölçüler ve renk kodlarıyla açıklanmalıdır.
- API sözleşmeleri ayrıntılı tanımlanmalıdır.
- Her modül için kabul kriterleri oluşturulmalıdır.
- Üretilen kodlar incelenmeli ve test edilmelidir.
- Dokümanlar uygulamanın güncel durumuyla uyumlu tutulmalıdır.
- Promptlar farklı yapay zekâ araçlarında benzer sonuçlar
  üretmeye uygun hazırlanmalıdır.
- Uygulamanın yeniden üretiminde %80-90 benzerlik
  hedeflenmeli ve test edilmelidir.

## 14. Gerçek API yüzeyi ve kurulum

[Başlangıç istemi](prompts/00-baslangic.md) bağımlılıkları ve ortam değişkenlerini içerir. [Yol ve yetki listesi](06-kimlik-dogrulama-yetkilendirme.md) servislere giriş koşulunu gösterir. Flask rol kontrolü sonrasında kaynak sahipliğini de doğrula.

- Oturumlu kayıtlı analiz yolu /api/analizler altındadır. /api/mahsul yolları kişisel geçmiş tutmayan ayrı hesaplardır.
- Genel yanıt biçimi basarili, mesaj ve veri alanlarıdır. Tahmin ve katalog sonuçlarının kök alanlarını P-05 ve P-14 belirler.
- Kamera ve galeri için image_picker, ağ için http, token için flutter_secure_storage, sunucu görselleri için Pillow kullanılır. Yüklenen fotoğraflar backend/static/mahsuller içinde tutulur ve Git'e girmez. Uzak ortamda bu klasörün kalıcı depolama karşılığı olmalıdır.
- Yerel geliştirme adresine ulaşılması internet üzerinden merkezi erişim kanıtı değildir. Üretim testi için HTTPS adresi ve test veritabanı ayırın.
- [Tekrar üretim kontrolü](ekler/02-yeniden-uretim-kontrolu.md) ölçüm tasarımıdır. Henüz bağımsız üretim başarısı kaydedilmedi.
