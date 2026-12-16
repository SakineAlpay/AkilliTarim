# PROMPT-002 - Kimlik Doğrulama ve Yetkilendirme

## 1. Yapay Zekânın Rolü

Python, Flask, PostgreSQL, JWT, Flutter ve güvenli
yazılım geliştirme konularında uzman bir yazılım
mühendisi olarak hareket et.

## 2. Görev

Akıllı Tarım uygulamasına güvenli kullanıcı kaydı,
giriş, çıkış, profil yönetimi, oturum yönetimi ve
rol bazlı yetkilendirme mekanizmalarını ekle.

Mevcut çalışan uygulama özelliklerini koru.

## 3. Zorunlu Referans Dokümanlar

Kod üretmeden önce aşağıdaki dosyaları tamamen oku:

- docs/01-proje-tanimi.md
- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/05-arayuz-tasarimi.md
- docs/06-kimlik-dogrulama-yetkilendirme.md
- docs/moduller/kimlik-dogrulama.md
- docs/moduller/veritabani.md

Mevcut proje üzerinde çalışılıyorsa aşağıdaki
dosyaları da incele:

- backend/app.py
- backend/requirements.txt
- backend/database/baglanti.py
- backend/database/tablolar.sql
- backend/database/admin_olustur.py
- backend/routes/mahsul_routes.py
- backend/services/mahsul_tahmin_servisi.py
- backend/services/mahsul_uyari_servisi.py
- backend/tests/test_veritabani.py
- pubspec.yaml

Eksik referans dosyaları varsa içeriklerini tahmin etme.
Dokümanlar arasında çelişki varsa bunu bildir.

## 4. Teknik Gereksinimler

- Python 3.12
- PostgreSQL 15 veya üzeri
- Flask
- Flask-JWT-Extended
- Flask-Limiter
- Werkzeug scrypt
- psycopg2
- python-dotenv
- Flutter ve Dart
- http
- flutter_secure_storage

Mevcut bağımlılıkları incelemeden kaldırma.
Yeni bağımlılıkların sürümlerini kayıt altına al.

## 5. Veritabanı Güncellemesi

Mevcut 19 tablo korunmalıdır.

kullanicilar tablosuna aşağıdaki sütun eklenmelidir:

token_surumu INTEGER NOT NULL DEFAULT 1
CHECK (token_surumu > 0)

Oluşturulacak dosya:

backend/database/migrasyonlar/002_token_surumu.sql

Güncellenecek dosya:

backend/database/tablolar.sql

Kurallar:

- Mevcut kullanıcılar ve admin hesabı korunmalıdır.
- Mevcut şifre hashleri değiştirilmemelidir.
- Yeni tablo oluşturulmamalıdır.
- Migrasyon transaction içinde uygulanmalıdır.
- Migrasyon tekrar çalıştırılabilir olmalıdır.
- Önce test veritabanında doğrulanmalıdır.
- Yeni kurulum ve migrasyon şemaları aynı olmalıdır.

## 6. Backend Dosya Yapısı

Oluşturulacak dosyalar:

- backend/routes/kimlik_routes.py
- backend/routes/profil_routes.py
- backend/services/kimlik_servisi.py
- backend/services/profil_servisi.py
- backend/repositories/kullanici_repository.py
- backend/repositories/token_repository.py
- backend/middleware/yetkilendirme.py
- backend/utils/validasyon.py
- backend/tests/test_kimlik_api.py
- backend/tests/test_yetkilendirme.py
- backend/.env.example

Güncellenecek dosyalar:

- backend/app.py
- backend/requirements.txt
- backend/database/tablolar.sql

Dosyaların sorumlulukları kimlik doğrulama modül
dokümanına uygun olmalıdır.

## 7. Kullanıcı Rolleri

Sistem tam olarak üç rol desteklemelidir:

- CIFTCI
- MUHENDIS
- ADMIN

Her kullanıcı yalnızca bir role sahip olmalıdır.

Ortak hesap bilgileri kullanicilar tablosunda
saklanmalıdır.

Çiftçiye özel bilgiler ciftciler tablosunda,
mühendise özel bilgiler ziraat_muhendisleri
tablosunda saklanmalıdır.

Admin için ayrı profil tablosu oluşturulmamalıdır.

## 8. Kayıt İşlemi

Ortak kayıt API'si kullanılmalıdır.

- CIFTCI ve MUHENDIS kayıtları desteklenmelidir.
- ADMIN kaydı kesinlikle engellenmelidir.
- Bütün alanlar backend tarafında doğrulanmalıdır.
- E-posta küçük harfe dönüştürülmelidir.
- E-posta benzersizliği kontrol edilmelidir.
- Diploma numarası benzersiz olmalıdır.
- Şifreler scrypt ile hashlenmelidir.
- Hesap ve profil aynı transaction içinde oluşturulmalıdır.
- Çiftçi hesabı aktif oluşturulmalıdır.
- Mühendis hesabı onay bekliyor durumunda oluşturulmalıdır.
- Kayıt sonucunda JWT üretilmemelidir.

Alan isimleri, validasyon kuralları, JSON istekleri
ve yanıtları kimlik-dogrulama.md dosyasından
birebir alınmalıdır.

## 9. Giriş İşlemi

Üç kullanıcı rolü aynı giriş API'sini kullanmalıdır.

- E-posta ve şifre alınmalıdır.
- Kullanıcı rolü veritabanından sorgulanmalıdır.
- Şifre check_password_hash ile doğrulanmalıdır.
- Pasif kullanıcıların girişi engellenmelidir.
- Onaylanmamış mühendislerin girişi engellenmelidir.
- Başarılı girişte JWT oluşturulmalıdır.
- Kullanıcının rolü ve temel bilgileri döndürülmelidir.
- Şifre hashleri API yanıtında bulunmamalıdır.

## 10. JWT Yönetimi

- JWT_SECRET_KEY ortam değişkeninden alınmalıdır.
- Token geçerlilik süresi 3600 saniye olmalıdır.
- Kullanıcı kimliği string biçiminde saklanmalıdır.
- Token içinde token_surumu bulunmalıdır.
- İlk sürümde refresh token kullanılmamalıdır.

Her korumalı istekte:

1. JWT doğrulanmalıdır.
2. Token iptal listesi kontrol edilmelidir.
3. Kullanıcı veritabanından sorgulanmalıdır.
4. Hesap aktifliği kontrol edilmelidir.
5. Mühendis onay durumu kontrol edilmelidir.
6. Token sürümü karşılaştırılmalıdır.
7. Rol yetkileri kontrol edilmelidir.
8. Gerektiğinde veri sahipliği doğrulanmalıdır.

Geçersiz veya süresi dolmuş tokenlar reddedilmelidir.

## 11. Çıkış İşlemi

- JWT içerisindeki jti ve exp alınmalıdır.
- Token iptal_edilen_tokenlar tablosuna kaydedilmelidir.
- Tokenın tamamı saklanmamalıdır.
- İptal edilen token tekrar kullanılamamalıdır.
- Sunucu yeniden başlatıldığında iptal bilgisi korunmalıdır.
- Mobil cihazdaki token ve kullanıcı bilgileri silinmelidir.
- Navigasyon geçmişi temizlenmelidir.

## 12. Profil Yönetimi

Kullanıcı yalnızca kendi profilini yönetebilmelidir.

Güncellenebilir ortak alanlar:

- ad
- soyad
- telefon
- bildirim_izni

Çiftçiye özel güncellenebilir alanlar:

- il
- ilce

Mühendise özel güncellenebilir alan:

- uzmanlik_alani

Kullanıcı aşağıdaki alanları değiştirememelidir:

- kullanici_id
- rol
- rol_id
- eposta
- aktif
- diploma_numarasi
- onay_durumu
- token_surumu

Şifre değiştirme işleminde:

- Mevcut şifre doğrulanmalıdır.
- Yeni şifre valide edilmelidir.
- Yeni şifre mevcut şifreyle aynı olmamalıdır.
- Yeni şifre scrypt ile hashlenmelidir.
- token_surumu bir artırılmalıdır.
- Önceki bütün oturumlar geçersiz hale getirilmelidir.
- Kullanıcı yeniden giriş yapmalıdır.

## 13. API Sözleşmeleri

Aşağıdaki endpointleri oluştur:

| Metot | Endpoint |
|---|---|
| POST | /api/kimlik/kayit |
| POST | /api/kimlik/giris |
| POST | /api/kimlik/cikis |
| GET | /api/kimlik/oturum |
| GET | /api/profil |
| PATCH | /api/profil |
| PATCH | /api/profil/sifre |

Bütün istek ve yanıt formatları, HTTP durum kodları
ve hata kodları kimlik-dogrulama.md dokümanından
birebir alınmalıdır.

Mevcut mahsul API sözleşmeleri değiştirilmemelidir.

## 14. İstek Sınırlandırma

Flask-Limiter kullanılmalıdır.

- Giriş: IP başına dakikada 5 istek.
- Kayıt: IP başına dakikada 3 istek.
- Şifre değiştirme: kullanıcı başına dakikada 3 istek.

Sınır aşıldığında HTTP 429 döndürülmelidir.

Geliştirme ortamında bellek tabanlı limit deposu
kullanılabilir.

Üretim ortamında ortak ve kalıcı limit deposu
yapılandırılmalıdır.

## 15. Flutter Arayüz Gereksinimleri

Ortak giriş ve kayıt ekranları oluşturulmalıdır.

Mevcut UygulamaTemasi ve UygulamaRenkleri
sınıfları kullanılmalıdır.

Ana renk: #205B39
Yardımcı renk: #81AD68
Arka plan: #F5F7EE
Metin rengi: #26382B
Hata rengi: #C94C4C

Buton yüksekliği: 52
Buton köşe yuvarlaklığı: 14
Form alanı köşe yuvarlaklığı: 12
Form alanı iç boşluğu: 16

Giriş ekranı:

- E-posta alanı
- Şifre alanı
- Şifre gösterme ve gizleme
- Giriş Yap butonu
- Hesap Oluştur bağlantısı

Kayıt ekranı:

- Ad
- Soyad
- E-posta
- Telefon
- Rol seçimi
- Role özel dinamik alanlar
- Şifre
- Şifre tekrarı
- Kayıt Ol butonu

Rol seçiminde DropdownButtonFormField kullanılmalıdır.

Yalnızca Çiftçi ve Ziraat Mühendisi seçenekleri
gösterilmelidir.

ADMIN seçeneği bulunmamalıdır.

Başarılı girişte kullanıcı rolüne göre ilgili
ana ekrana yönlendirilmelidir.

- CIFTCI: mevcut çiftçi ana ekranı
- MUHENDIS: MuhendisAnaEkrani
- ADMIN: AdminAnaEkrani

Mevcut çiftçi arayüzü korunmalıdır.

Flutter geliştirmesine başlamadan önce ekranlara
ait ayrıntılı yerleşimler ve referans görseller
hazırlanmalıdır.

## 16. Test Gereksinimleri

Aşağıdaki dokümanlardaki bütün kimlik doğrulama
test senaryolarını karşıla:

- docs/06-kimlik-dogrulama-yetkilendirme.md
- docs/moduller/kimlik-dogrulama.md

Özellikle şu senaryolar test edilmelidir:

- Çiftçi kaydı
- Mühendis kaydı
- Tekrarlanan e-posta
- Tekrarlanan diploma
- Yetkisiz admin kaydı
- Hatalı şifre
- Doğru admin girişi
- Onaylanmamış mühendis girişi
- Pasif hesap
- Geçersiz token
- Süresi dolmuş token
- Token iptali
- Rol bazlı erişim kontrolü
- Veri sahipliği kontrolü
- Yetkisiz profil güncelleme
- Şifre değiştirme
- Eski tokenların geçersiz kılınması
- İstek sınırlandırması
- Başarısız kayıt işleminde ROLLBACK

Testler asıl veritabanını değiştirmemelidir.

## 17. Korunacak Özellikler

- Random Forest modeli
- Eğitilmiş joblib dosyaları
- MahsulTahminServisi
- MahsulUyariServisi
- Mevcut mahsul endpointleri
- /api/saglik endpointi
- Mevcut Flutter ekranları
- Mevcut görseller
- 19 veritabanı tablosu
- 22 mahsul kaydı
- Mevcut admin hesabı
- Başarılı mevcut testler

## 18. Beklenen Çıktı Formatı

1. Mevcut sistem analizi.
2. Tespit edilen eksikler ve çelişkiler.
3. Oluşturulacak dosyalar.
4. Güncellenecek dosyalar.
5. Dosyaların eksiksiz kaynak kodları.
6. Kurulum komutları.
7. Migrasyon komutları.
8. Test komutları.
9. Beklenen terminal çıktıları.
10. Kabul kriterleri kontrol listesi.

Komutlar Windows PowerShell ortamına uygun olmalıdır.

Kodları eksik parçalar halinde değil, dosyaların
çalıştırılabilir tam haliyle sun.

Her dosyanın konumunu açıkça belirt.

## 19. Geliştirme Yöntemi

- Önce gereksinimleri ve mevcut kodları incele.
- Backend geliştirmesini Flutter'dan önce tamamla.
- Her aşamadan sonra ilgili testleri çalıştır.
- Bir aşama tamamlanmadan sonraki aşamaya geçme.
- Mevcut çalışan özellikleri gereksiz yere değiştirme.
- Gizli bilgileri kaynak koda yazma.
- Dokümanlarda belirtilmeyen değişiklikleri izinsiz yapma.
- Test edilmemiş özellikleri tamamlandı olarak gösterme.

## 20. Tamamlanma Kriterleri

- Kayıt, giriş ve çıkış işlemleri çalışmalıdır.
- Üç kullanıcı rolü desteklenmelidir.
- Backend yetkilendirmesi uygulanmalıdır.
- Profil yönetimi çalışmalıdır.
- Token güvenliği sağlanmalıdır.
- Otomatik testler başarılı olmalıdır.
- Flutter ve backend entegrasyonu çalışmalıdır.
- Dokümantasyon ile uygulama uyumlu olmalıdır.