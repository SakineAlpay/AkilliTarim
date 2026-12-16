# PROMPT-001 - Veritabanı Geliştirme

## 1. Yapay Zekânın Rolü

Python, Flask, PostgreSQL, ilişkisel veritabanı
tasarımı ve güvenli backend geliştirme konularında
uzman bir yazılım mühendisi olarak hareket et.

## 2. Görev

Akıllı Tarım mobil uygulamasının mevcut 6 tabloluk
PostgreSQL veritabanını, veri kaybına neden olmadan
19 tabloluk ilişkisel veritabanına dönüştür.

Yeni kurulumları ve mevcut veritabanının
güncellenmesini ayrı ayrı destekle.

## 3. Zorunlu Referanslar

Kod üretmeden önce aşağıdaki dokümanları tamamen oku:

- docs/01-proje-tanimi.md
- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/06-kimlik-dogrulama-yetkilendirme.md
- docs/moduller/veritabani.md

Mevcut proje üzerinde çalışılıyorsa aşağıdaki
dosyaları da incele:

- backend/database/baglanti.py
- backend/database/tablolar.sql
- backend/database/baslangic_verileri.sql
- backend/requirements.txt
- backend/.env.example (varsa)

Gerçek .env dosyasındaki gizli bilgileri çıktıya
veya kaynak kodlara dahil etme.

Referans dosyalar eksikse içeriklerini tahmin etme.
Eksik dosyaları belirt ve gerekli bilgileri iste.

## 4. Teknik Gereksinimler

- PostgreSQL 15 veya üzeri kullanılmalıdır.
- Python 3.12 kullanılmalıdır.
- Veritabanı adı akilli_tarim olmalıdır.
- UTF-8 karakter kodlaması kullanılmalıdır.
- PostgreSQL bağlantısı psycopg2 ile sağlanmalıdır.
- Ortam değişkenleri python-dotenv ile okunmalıdır.
- Şifre hashleme için Werkzeug kullanılmalıdır.
- SQL sorgularında parametreli sorgular kullanılmalıdır.
- İsimlendirmeler Türkçe ve snake_case olmalıdır.
- SQL işlemlerinde transaction kullanılmalıdır.

## 5. Oluşturulacak Veritabanı Tabloları

Tam olarak aşağıdaki 19 tablo bulunmalıdır:

1. kullanicilar
2. mahsuller
3. tarlalar
4. toprak_analizleri
5. mahsul_onerileri
6. mahsul_degerlendirmeleri
7. roller
8. ciftciler
9. ziraat_muhendisleri
10. danismanlik_talepleri
11. uzman_tavsiyeleri
12. tarim_takvimi
13. gelir_gider
14. sulama_planlari
15. besin_degerlendirmeleri
16. bildirimler
17. tarimsal_uyarilar
18. mahsul_rehberleri
19. iptal_edilen_tokenlar

Bütün sütunlar, veri tipleri, varsayılan değerler,
Primary Key, Foreign Key, UNIQUE, CHECK, NOT NULL
kısıtlamaları ve indeksler veritabanı tasarım
dokümanından birebir alınmalıdır.

Tablo veya sütun isimlerini kendiliğinden değiştirme.
Dokümanda olmayan tablolar ekleme.

## 6. Kullanıcı ve Rol Kuralları

Sistem aşağıdaki rolleri desteklemelidir:

- CIFTCI
- MUHENDIS
- ADMIN

Ortak kullanıcı bilgileri kullanicilar tablosunda
saklanmalıdır.

Role özel bilgiler ciftciler ve
ziraat_muhendisleri tablolarında saklanmalıdır.

Admin için ayrı profil tablosu oluşturulmamalıdır.

E-posta adresleri küçük harfe dönüştürülmeli ve
büyük/küçük harf fark etmeksizin benzersiz olmalıdır.

Mühendis hesapları admin onayı gerektirmelidir.

Herkese açık kayıt işlemi üzerinden admin hesabı
oluşturulmasına izin verilmemelidir.

## 7. Oluşturulacak ve Güncellenecek Dosyalar

### backend/database/tablolar.sql

- Sıfırdan kurulum için hazırlanmalıdır.
- 19 tablonun tamamını oluşturmalıdır.
- Tablolar bağımlılık sırasına göre oluşturulmalıdır.
- Bütün kısıtlamalar ve indeksler bulunmalıdır.
- BEGIN ve COMMIT kullanılmalıdır.

### backend/database/baslangic_verileri.sql

- CIFTCI, MUHENDIS ve ADMIN rollerini eklemelidir.
- Mevcut 22 mahsul kaydını korumalıdır.
- Mevcut mahsul kodları ve görsel yolları
  değiştirilmemelidir.
- Tekrar çalıştırıldığında mükerrer kayıt
  oluşturmamalıdır.
- Varsayılan admin hesabı oluşturmamalıdır.

### backend/database/migrasyonlar/
### 001_coklu_rol_ve_moduller.sql

- Mevcut 6 tabloluk şemayı 19 tabloya yükseltmelidir.
- Mevcut tabloları ve kayıtları korumalıdır.
- Gerekli alanları ALTER TABLE ile eklemelidir.
- Mevcut kullanıcıların rol ve profil durumlarını
  migrasyon öncesinde kontrol etmelidir.
- Eksik kullanıcı bilgileri için sahte veri üretmemelidir.
- Zorunlu alanlar tamamlanmadan NOT NULL
  kısıtlamaları uygulanmamalıdır.
- Uygunsuz mevcut veri tespit edilirse işlem
  açıklayıcı hata ile durdurulmalıdır.
- Başarısız işlemlerde ROLLBACK uygulanmalıdır.
- Tekrar çalıştırılması veri kaybına veya
  mükerrer kayda neden olmamalıdır.

### backend/database/baglanti.py

- Mevcut çalışan bağlantı fonksiyonları korunmalıdır.
- Bağlantı bilgileri .env dosyasından okunmalıdır.
- Bağlantı hataları yönetilmelidir.
- Veritabanı bağlantısı güvenli biçimde kapatılmalıdır.
- Bağlantı testinde tablo, rol ve mahsul sayısı
  kontrol edilmelidir.
- Şifre gibi gizli bilgiler terminale yazdırılmamalıdır.

Kullanılacak ortam değişkenleri:

- DB_HOST
- DB_PORT
- DB_NAME
- DB_USER
- DB_PASSWORD

### backend/database/admin_olustur.py

- Terminal üzerinden admin hesabı oluşturmalıdır.
- Ad, soyad, e-posta, telefon ve şifre almalıdır.
- Şifre getpass ile gizli biçimde alınmalıdır.
- Şifre tekrar doğrulaması yapılmalıdır.
- E-posta benzersizliği kontrol edilmelidir.
- Şifre Werkzeug scrypt ile hashlenmelidir.
- ADMIN rolü veritabanından sorgulanmalıdır.
- Kullanıcı oluşturma işlemi transaction içinde
  gerçekleştirilmelidir.
- Sabit admin şifresi kullanılmamalıdır.

### backend/tests/test_veritabani.py

Python unittest kullanılarak veritabanı testleri
hazırlanmalıdır.

Testler gerçek uygulama verilerini değiştirmemelidir.
Ayrı bir test veritabanı kullanılmalıdır.

## 8. Test Gereksinimleri

docs/moduller/veritabani.md dosyasında tanımlanan
VT-T01 ile VT-T20 arasındaki bütün testleri karşıla.

Özellikle aşağıdaki durumları doğrula:

- Veritabanı bağlantısı başarılıdır.
- Toplam 19 tablo bulunur.
- Üç kullanıcı rolü bulunur.
- Mevcut 22 mahsul korunmuştur.
- Geçersiz Foreign Key değerleri reddedilir.
- Tekrarlanan e-posta ve diploma numarası reddedilir.
- Geçersiz sayısal değerler reddedilir.
- Başarısız transaction geri alınır.
- Admin şifresi hashlenmiş olarak saklanır.
- Migrasyon tekrar çalıştırılabilir.
- Yeni kurulum şeması ile migrasyon sonucunda
  oluşan şema aynı yapıya sahiptir.

## 9. Güvenlik Kuralları

- Şifreler açık metin olarak saklanmamalıdır.
- Gizli bağlantı bilgileri kaynak koda yazılmamalıdır.
- SQL injection açıkları oluşturulmamalıdır.
- Kullanıcı rolü doğrulanmalıdır.
- JWT tokenının tamamı veritabanında saklanmamalıdır.
- Token iptal tablosunda yalnızca gerekli bilgiler
  saklanmalıdır.

## 10. Yasaklanan Değişiklikler

- DROP TABLE kullanma.
- TRUNCATE kullanma.
- Mevcut veritabanını silme.
- Mevcut kullanıcı ve mahsul kimliklerini değiştirme.
- Mevcut makine öğrenmesi modelini değiştirme.
- Flutter ekranlarını değiştirme.
- Mevcut çalışan API sözleşmelerini bozma.
- Dokümanda bulunmayan özellikler ekleme.
- Eksik veriler için sahte kayıt oluşturma.
- Test edilmemiş işlemleri başarılı olarak gösterme.

## 11. Beklenen Çıktı Formatı

Yanıtı aşağıdaki sırayla hazırla:

1. Mevcut yapının analizi.
2. Tespit edilen eksikler ve çelişkiler.
3. Oluşturulacak dosyaların listesi.
4. Değiştirilecek dosyaların listesi.
5. Dosyaların eksiksiz kaynak kodları.
6. Veritabanı yedekleme komutları.
7. Test veritabanı oluşturma komutları.
8. Migrasyon çalıştırma komutları.
9. Test çalıştırma komutları.
10. Beklenen terminal çıktıları.
11. Kabul kriterleri kontrol listesi.

Komutlar Windows PowerShell ortamına uygun olmalıdır.

Kodları parçalar halinde değil, her dosyanın
çalıştırılabilir tam haliyle sun.

Dosya yollarını açıkça belirt.

## 12. Çalışma Yöntemi

Önce mevcut yapıyı analiz et.

Veritabanı yedeği alınmadan mevcut veritabanı
üzerinde migrasyon çalıştırma.

Migrasyonu önce ayrı test veritabanında doğrula.

Her geliştirme aşamasının ardından ilgili
testleri gerçekleştir.

Hata tespit edilirse sonraki aşamaya geçme.

Dokümanlar arasında çelişki tespit edilirse
kendiliğinden karar verme; çelişkiyi bildir.

Mevcut proje olmadan sıfırdan geliştirme yapılıyorsa
referans dokümanlardaki hedef şemayı esas al.

## 13. Tamamlanma Kriteri

Veritabanı modülü ancak aşağıdaki koşullar
karşılandığında tamamlanmış kabul edilir:

- 19 tablo oluşturulmuştur.
- Mevcut veriler korunmuştur.
- SQL dosyaları eksiksizdir.
- Veritabanı testleri başarılıdır.
- Güvenlik kuralları uygulanmıştır.
- Yeni kurulum ve migrasyon desteklenmektedir.
- Dokümantasyon ile üretilen kod uyumludur.