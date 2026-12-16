# Akıllı Tarım - Kimlik Doğrulama ve Yetkilendirme

## 1. Amaç

Kullanıcıların güvenli şekilde kayıt olmasını,
giriş yapmasını ve yalnızca kendi rollerine ait
işlemleri gerçekleştirmesini sağlamak.

İlgili gereksinimler: FG-001, FG-002, FG-003,
FG-004, FG-005, FG-006, FG-028, FG-029.

## 2. Kullanılacak Teknolojiler

- Flask-JWT-Extended: JWT yönetimi
- Werkzeug: Şifre hashleme ve doğrulama
- PostgreSQL: Kullanıcı bilgilerinin saklanması
- flutter_secure_storage: Güvenli token saklama
- http: API iletişimi

## 3. Kullanıcı Rolleri

| Rol kodu | Rol adı | Kayıt yöntemi |
|---|---|---|
| CIFTCI | Çiftçi | Mobil uygulama |
| MUHENDIS | Ziraat mühendisi | Mobil uygulama |
| ADMIN | Sistem yöneticisi | Backend yönetim betiği |

Her kullanıcı yalnızca bir role sahip olabilir.

Kullanıcı rolü backend tarafından belirlenmelidir.
Mobil uygulamadan gelen rol bilgisine doğrudan
güvenilmemelidir.

## 4. Kullanıcı Kayıt İşlemi

Ortak kayıt ekranı kullanılacaktır.

### Ortak Form Alanları

| Alan | Zorunlu | Validasyon |
|---|---|---|
| Ad | Evet | 2-50 karakter |
| Soyad | Evet | 2-50 karakter |
| E-posta | Evet | Geçerli e-posta, en fazla 150 karakter |
| Telefon | Evet | 10-15 rakam |
| Rol | Evet | CIFTCI veya MUHENDIS |
| Şifre | Evet | 8-128 karakter |
| Şifre tekrarı | Evet | Şifre ile aynı |

### Çiftçiye Özel Alanlar

| Alan | Zorunlu | Validasyon |
|---|---|---|
| İl | Evet | En fazla 50 karakter |
| İlçe | Evet | En fazla 50 karakter |

### Mühendise Özel Alanlar

| Alan | Zorunlu | Validasyon |
|---|---|---|
| Uzmanlık alanı | Evet | En fazla 150 karakter |
| Diploma numarası | Evet | Benzersiz, en fazla 50 karakter |

### Kayıt Akışı

1. Kullanıcı kayıt ekranını açar.
2. Ortak bilgilerini girer.
3. Açılır listeden rolünü seçer.
4. Seçilen role ait ek alanlar gösterilir.
5. Form validasyonu gerçekleştirilir.
6. Backend'e kayıt isteği gönderilir.
7. Backend bütün alanları yeniden doğrular.
8. E-posta benzersizliği kontrol edilir.
9. Şifre güvenli şekilde hashlenir.
10. Kullanıcı hesabı oluşturulur.
11. Role özel profil kaydı oluşturulur.
12. Transaction tamamlanır.
13. Kullanıcı giriş ekranına yönlendirilir.

Çiftçi hesabı doğrudan aktif oluşturulur.

Mühendis hesabı onay bekliyor durumunda oluşturulur.

Hesap ve profil oluşturma işlemlerinden biri
başarısız olursa bütün kayıt işlemi geri alınmalıdır.

## 5. Kullanıcı Giriş İşlemi

Bütün roller ortak giriş ekranını kullanacaktır.

### Form Alanları

- E-posta
- Şifre

### Giriş Akışı

1. Kullanıcı e-posta ve şifresini girer.
2. Backend'e giriş isteği gönderilir.
3. E-posta üzerinden kullanıcı bulunur.
4. Şifre hash doğrulaması gerçekleştirilir.
5. Hesabın aktiflik durumu kontrol edilir.
6. Mühendis ise onay durumu kontrol edilir.
7. Kullanıcının rolü veritabanından alınır.
8. JWT erişim tokenı oluşturulur.
9. Token ve kullanıcı bilgileri mobil uygulamaya döndürülür.
10. Token güvenli depolama alanına kaydedilir.
11. Kullanıcı rolüne uygun ana ekrana yönlendirilir.

### Rol Bazlı Yönlendirme

| Rol | Hedef ekran |
|---|---|
| CIFTCI | CiftciAnaEkrani |
| MUHENDIS | MuhendisAnaEkrani |
| ADMIN | AdminAnaEkrani |

## 6. Admin Hesabının Oluşturulması

Dosya: backend/database/admin_olustur.py

Admin hesabı mobil uygulamadan oluşturulamaz.

Python betiği terminal üzerinden çalıştırılacaktır.

Betiğin görevleri:

- Admin bilgilerini güvenli şekilde almak.
- Şifreyi terminalde açık olarak göstermemek.
- E-posta benzersizliğini kontrol etmek.
- Şifreyi hashlemek.
- ADMIN rolünü veritabanından bulmak.
- Admin hesabını oluşturmak.
- İşlem sonucunu bildirmek.

Varsayılan admin şifresi kullanılmamalıdır.
Admin bilgileri kaynak kodda saklanmamalıdır.

## 7. Şifre Güvenliği

- Şifreler açık metin olarak saklanmamalıdır.
- Werkzeug generate_password_hash kullanılmalıdır.
- Hash algoritması scrypt olmalıdır.
- Şifre kontrolünde check_password_hash kullanılmalıdır.
- Şifreler API yanıtlarında döndürülmemelidir.
- Şifreler log dosyalarına yazılmamalıdır.
- Şifre değiştirme işleminde mevcut şifre doğrulanmalıdır.

## 8. JWT ve Oturum Yönetimi

- JWT_SECRET_KEY ortam değişkeninden alınmalıdır.
- Erişim tokenının geçerlilik süresi 60 dakikadır.
- Token kimliği kullanici_id değerini temsil etmelidir.
- Token içinde şifre veya kişisel bilgiler bulunmamalıdır.
- Token flutter_secure_storage ile saklanmalıdır.

Korumalı API isteklerinde:

Authorization: Bearer <token>

başlığı kullanılmalıdır.

Her korumalı istekte:

1. Token doğrulanmalıdır.
2. Kullanıcı veritabanından bulunmalıdır.
3. Hesabın aktifliği kontrol edilmelidir.
4. Kullanıcının güncel rolü kontrol edilmelidir.
5. Gerekli işlem yetkisi doğrulanmalıdır.
6. Gerektiğinde veri sahipliği kontrol edilmelidir.

Oturum süresi dolduğunda yeniden giriş istenmelidir.

İlk sürümde refresh token kullanılmayacaktır.

## 9. Rol Bazlı Yetki Matrisi

| İşlem | Çiftçi | Mühendis | Admin |
|---|---|---|---|
| Kendi profilini yönetme | Evet | Evet | Evet |
| Toprak analizi | Evet | Hayır | Hayır |
| Mahsul kontrolü | Evet | Hayır | Hayır |
| Tarla yönetimi | Evet | Hayır | Hayır |
| Analiz geçmişi | Kendi | Paylaşılan | Hayır |
| Hava durumu | Evet | Hayır | Hayır |
| Tarımsal uyarılar | Evet | Hayır | Hayır |
| Tarım takvimi | Evet | Hayır | Hayır |
| Gelir-gider yönetimi | Evet | Hayır | Hayır |
| Akıllı sulama | Evet | Hayır | Hayır |
| Besin değerlendirmesi | Evet | Hayır | Hayır |
| Danışmanlık talebi oluşturma | Evet | Hayır | Hayır |
| Danışmanlık değerlendirme | Hayır | Kendi talepleri | Hayır |
| Uzman tavsiyesi oluşturma | Hayır | Evet | Hayır |
| Mahsul rehberi görüntüleme | Evet | Evet | Evet |
| Mahsul rehberi hazırlama | Hayır | Evet | Hayır |
| Mahsul rehberi onaylama | Hayır | Hayır | Evet |
| Mahsul yönetimi | Hayır | Hayır | Evet |
| Kullanıcı yönetimi | Hayır | Hayır | Evet |
| Mühendis onaylama | Hayır | Hayır | Evet |
| Sistem istatistikleri | Hayır | Hayır | Evet |
| Kendi bildirimlerini görme | Evet | Evet | Evet |

## 10. Veri Sahipliği

Rol kontrolü tek başına yeterli değildir.

Çiftçiler yalnızca kendilerine ait:

- Tarlaları
- Toprak analizlerini
- Mahsul değerlendirmelerini
- Gelir-gider kayıtlarını
- Tarım takvimini
- Sulama planlarını
- Besin değerlendirmelerini
- Danışmanlık taleplerini
- Bildirimleri

görüntüleyebilmeli ve izin verilen işlemleri
gerçekleştirebilmelidir.

Mühendis yalnızca kendisine gönderilmiş ve erişim
izni bulunan danışmanlık verilerini görebilmelidir.

Admin rolü bütün kişisel tarım verilerine otomatik
olarak erişim hakkı vermemelidir.

## 11. API Endpointleri

| Metot | Endpoint | Erişim |
|---|---|---|
| POST | /api/kimlik/kayit | Herkes |
| POST | /api/kimlik/giris | Herkes |
| POST | /api/kimlik/cikis | Oturum sahibi |
| GET | /api/kimlik/oturum | Oturum sahibi |
| GET | /api/profil | Oturum sahibi |
| PATCH | /api/profil | Oturum sahibi |
| PATCH | /api/profil/sifre | Oturum sahibi |

İstek ve yanıt JSON modelleri kimlik doğrulama
modül dokümanında ayrıntılı tanımlanacaktır.

## 12. Oturum Kapatma

- Backend çıkış endpointi çağrılmalıdır.
- Kullanılan token sunucu tarafında iptal edilmelidir.
- İptal bilgisi kalıcı bir token engelleme listesinde tutulmalıdır.
- Tokenın geçerlilik süresi dolunca iptal kaydı temizlenebilir.
- Mobil cihazdaki token silinmelidir.
- Kullanıcı bilgileri bellekten temizlenmelidir.
- Navigasyon geçmişi temizlenmelidir.
- Giriş ekranı açılmalıdır.
- Geri tuşuyla korumalı ekranlara erişilememelidir.

## 13. Hata Yönetimi

| Durum | HTTP kodu |
|---|---|
| Geçersiz form bilgileri | 400 |
| Hatalı e-posta veya şifre | 401 |
| Geçersiz veya süresi dolmuş token | 401 |
| Pasif hesap | 403 |
| Onaylanmamış mühendis | 403 |
| Yetkisiz rol | 403 |
| Yetkisiz veri erişimi | 403 |
| Kullanıcı bulunamadı (yetkili sorgularda) | 404 |
| Tekrarlanan e-posta | 409 |
| Tekrarlanan diploma numarası | 409 |
| Çok fazla giriş denemesi | 429 |
| Sunucu hatası | 500 |

Giriş ekranında e-posta veya şifreden hangisinin
hatalı olduğu ayrı ayrı belirtilmemelidir.

Başarısız giriş denemeleri sınırlandırılmalıdır.
Üretim ortamında HTTPS kullanılmalıdır.

## 14. Test ve Kabul Kriterleri

KD-TEST-001: Geçerli çiftçi kaydı başarılı olmalıdır.

KD-TEST-002: Geçerli mühendis kaydı onay bekliyor
durumunda oluşturulmalıdır.

KD-TEST-003: Aynı e-posta ile kayıt engellenmelidir.

KD-TEST-004: Aynı diploma numarasıyla kayıt
engellenmelidir.

KD-TEST-005: Geçersiz e-posta reddedilmelidir.

KD-TEST-006: Sekiz karakterden kısa şifre
reddedilmelidir.

KD-TEST-007: Eşleşmeyen şifreler reddedilmelidir.

KD-TEST-008: Kayıt isteğinde ADMIN rolü
gönderildiğinde işlem reddedilmelidir.

KD-TEST-009: Doğru bilgilerle giriş yapılabilmelidir.

KD-TEST-010: Yanlış şifreyle giriş engellenmelidir.

KD-TEST-011: Onaylanmamış mühendis giriş yapamamalıdır.

KD-TEST-012: Onaylanan mühendis giriş yapabilmelidir.

KD-TEST-013: Pasif kullanıcı giriş yapamamalıdır.

KD-TEST-014: Her kullanıcı doğru ana ekrana
yönlendirilmelidir.

KD-TEST-015: Tokensız korumalı API isteği
reddedilmelidir.

KD-TEST-016: Geçersiz token reddedilmelidir.

KD-TEST-017: Süresi dolmuş token reddedilmelidir.

KD-TEST-018: Çiftçi admin endpointlerine erişememelidir.

KD-TEST-019: Mühendis başka mühendisin taleplerine
erişememelidir.

KD-TEST-020: Çiftçi başka çiftçinin tarlalarına
erişememelidir.

KD-TEST-021: Çıkış sonrasında token kullanılamamalıdır.

KD-TEST-022: Çıkış sonrasında geri tuşuyla korumalı
ekran açılamamalıdır.

KD-TEST-023: Kullanıcı kendi rolünü değiştirememelidir.

KD-TEST-024: API yanıtlarında şifre hashleri
bulunmamalıdır.

KD-TEST-025: Başarısız profil kaydında kullanıcı
hesabı da geri alınmalıdır.

## 15. Ek Güvenlik Mekanizmaları

- Kullanıcının token_surumu değeri JWT içerisinde bulunmalıdır.
- Şifre değişikliğinde önceki bütün oturumlar geçersiz kılınmalıdır.
- Hesap pasifleştirildiğinde eski tokenlar geçersiz kılınmalıdır.
- Normal çıkışta yalnızca kullanılan token iptal edilmelidir.
- Flask-Limiter ile istek sınırlandırması yapılmalıdır.
- İstek sınırı aşıldığında HTTP 429 döndürülmelidir.