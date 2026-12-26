# Kimlik Doğrulama Modülü

## 1. Amaç

Çiftçi, ziraat mühendisi ve admin kullanıcılarının
güvenli kayıt, giriş, çıkış ve oturum işlemlerini
gerçekleştirmesini sağlamak.

## 2. Referans Dokümanlar

- docs/01-proje-tanimi.md
- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/05-arayuz-tasarimi.md
- docs/06-kimlik-dogrulama-yetkilendirme.md

İlgili gereksinimler: FG-001 - FG-006, FG-028, FG-029.

## 3. Mevcut sistem durumu

Kayıt, giriş, oturum ve çıkış Flask üzerinde bulunur. PostgreSQL şeması 21 tablo içerir. Başlangıçtaki 22 mahsul sınıfı ile yönetilebilir katalog ayrı tutulur. Test başarısı ilgili sürüm ve ortamda çalıştırılan komutlarla belgelenir. ADMIN hesabı ortak kayıt ekranından oluşturulmaz.

## 4. Kullanılacak Teknolojiler

- Python 3.12
- Flask
- Flask-JWT-Extended: 4.7.4
- Flask-Limiter: 4.1.1
- Werkzeug scrypt: 3.1.9
- psycopg2
- python-dotenv
- Flutter
- Dart
- http
- flutter_secure_storage

## 5. Backend Dosya Yapısı

backend/
├── database/
│   ├── baglanti.py
│   └── admin_olustur.py
├── routes/
│   ├── mahsul_routes.py
│   ├── kimlik_routes.py
│   └── profil_routes.py
├── services/
│   ├── mahsul_tahmin_servisi.py
│   ├── mahsul_uyari_servisi.py
│   ├── kimlik_servisi.py
│   └── profil_servisi.py
├── repositories/
│   ├── kullanici_repository.py
│   └── token_repository.py
├── middleware/
│   └── yetkilendirme.py
├── utils/
│   └── validasyon.py
├── tests/
│   ├── test_veritabani.py
│   ├── test_kimlik_api.py
│   └── test_yetkilendirme.py
├── app.py
├── .env
├── .env.example
└── requirements.txt

## 6. Dosyaların Sorumlulukları

### kimlik_routes.py

- Kayıt endpointi
- Giriş endpointi
- Çıkış endpointi
- Oturum kontrolü endpointi
- HTTP isteklerinin karşılanması
- HTTP durum kodlarının döndürülmesi

### kimlik_servisi.py

- Kullanıcı bilgilerinin doğrulanması
- Şifre hashleme
- Şifre doğrulama
- Hesap durumunun kontrol edilmesi
- JWT token oluşturma
- Kayıt ve giriş iş kurallarının uygulanması

### kullanici_repository.py

- Kullanıcının e-posta ile bulunması
- Kullanıcının ID ile bulunması
- Kullanıcı hesabının oluşturulması
- Çiftçi profilinin oluşturulması
- Mühendis profilinin oluşturulması
- Rol bilgilerinin sorgulanması
- Hesap durumunun sorgulanması
- Profil bilgilerinin güncellenmesi

### token_repository.py

- İptal edilen tokenın kaydedilmesi
- Token iptal durumunun sorgulanması
- Süresi dolmuş iptal kayıtlarının temizlenmesi

### yetkilendirme.py

- JWT doğrulama
- Aktif hesap kontrolü
- Mühendis onay kontrolü
- Rol kontrolü
- Veri sahipliği kontrolü

### validasyon.py

- Ad ve soyad doğrulama
- E-posta doğrulama
- Telefon doğrulama
- Şifre doğrulama
- Rol doğrulama
- Role özel alanların doğrulanması

### profil_routes.py

- Profil görüntüleme
- Profil güncelleme
- Şifre değiştirme

### profil_servisi.py

- Profil güncelleme iş kuralları
- Mevcut şifre doğrulama
- Yeni şifre hashleme
- Oturumların geçersiz kılınması

## 7. Kullanılacak Veritabanı Tabloları

- roller
- kullanicilar
- ciftciler
- ziraat_muhendisleri
- iptal_edilen_tokenlar
- bildirimler

Mevcut tablo isimleri ve ilişkiler korunmalıdır.

## 8. API Endpointleri

| Metot | Endpoint | Erişim |
|---|---|---|
| POST | /api/kimlik/kayit | Herkes |
| POST | /api/kimlik/giris | Herkes |
| POST | /api/kimlik/cikis | Oturum sahibi |
| GET | /api/kimlik/oturum | Oturum sahibi |
| GET | /api/profil | Oturum sahibi |
| PATCH | /api/profil | Oturum sahibi |
| PATCH | /api/profil/sifre | Oturum sahibi |

## 9. Genel API Yanıt Standardı

Başarılı işlem:

{
    "basarili": true,
    "mesaj": "Islem basarili.",
    "veri": {}
}

Başarısız işlem:

{
    "basarili": false,
    "mesaj": "Islem basarisiz.",
    "hata_kodu": "HATA_KODU"
}

Bu standart yeni kimlik doğrulama ve profil
endpointlerinde kullanılmalıdır.

Mevcut mahsul API yanıtları değiştirilmemelidir.

## 10. Güvenlik Kuralları

- Şifreler scrypt ile hashlenmelidir.
- JWT geçerlilik süresi 60 dakika olmalıdır.
- JWT gizli anahtarı .env dosyasından okunmalıdır.
- JWT kimliği kullanici_id değerinin metin karşılığı olmalıdır.
- Kullanıcı rolü veritabanından doğrulanmalıdır.
- Onaylanmamış mühendislerin girişi engellenmelidir.
- Pasif hesapların erişimi engellenmelidir.
- Herkese açık ADMIN kaydı engellenmelidir.
- SQL sorguları parametreli olmalıdır.
- Çıkış yapılan token tekrar kullanılamamalıdır.
- Şifre değiştirildiğinde eski oturumlar geçersiz olmalıdır.
- API yanıtlarında şifre hashleri bulunmamalıdır.
- Başarısız giriş denemeleri sınırlandırılmalıdır.

## 11. Geliştirme Sırası

1. Kütüphanelerin hazırlanması.
2. Ortam değişkenlerinin yapılandırılması.
3. Validasyon fonksiyonlarının geliştirilmesi.
4. Repository katmanının geliştirilmesi.
5. Kimlik doğrulama servisinin geliştirilmesi.
6. Kayıt ve giriş endpointlerinin oluşturulması.
7. JWT yapılandırmasının tamamlanması.
8. Rol bazlı yetkilendirmenin geliştirilmesi.
9. Çıkış ve oturum kontrolünün geliştirilmesi.
10. Profil işlemlerinin geliştirilmesi.
11. Backend otomatik testlerinin hazırlanması.
12. Flutter giriş ve kayıt ekranlarının geliştirilmesi.
13. Rol bazlı ekran yönlendirmesinin tamamlanması.
14. Mobil ve backend entegrasyon testleri.

## 12. Korunacak Mevcut Özellikler

- uygulama_olustur() fonksiyonu
- MahsulTahminServisi
- MahsulUyariServisi
- mahsul_routes_olustur()
- Random Forest modeli
- Eğitilmiş joblib dosyaları
- Mevcut mahsul API sözleşmeleri
- /api/saglik endpointi
- Mevcut başarılı testler

Geliştirme sırasında mevcut çalışan özellikler
bozulmamalıdır.

## 13. Kabul Kriterleri

- Çiftçi kaydı yapılabilmelidir.
- Mühendis kaydı yapılabilmelidir.
- Admin kaydı mobil uygulamadan yapılamamalıdır.
- Üç rol ortak giriş ekranını kullanabilmelidir.
- Kullanıcılar doğru ana ekrana yönlendirilmelidir.
- Yetkisiz işlemler backend tarafından engellenmelidir.
- Token doğrulama ve iptal işlemleri çalışmalıdır.
- Kullanıcılar başka kullanıcıların verilerine erişememelidir.
- Mevcut mahsul tahmin sistemi çalışmaya devam etmelidir.
- Kimlik doğrulama testlerinin tamamı başarılı olmalıdır.

## 14. Ayrıntılı API Sözleşmeleri

### 14.1. Çiftçi Kayıt İşlemi

Endpoint: POST /api/kimlik/kayit

Kimlik doğrulama: Gerekmez.

İstek JSON:

```json
{
    "ad": "Ahmet",
    "soyad": "Yilmaz",
    "eposta": "ciftci@example.com",
    "telefon": "5551234567",
    "rol": "CIFTCI",
    "il": "Malatya",
    "ilce": "Darende",
    "sifre": "OrnekTest123!",
    "sifre_tekrar": "OrnekTest123!"
}
```

Başarılı yanıt (201):

```json
{
    "basarili": true,
    "mesaj": "Kayit basarili.",
    "veri": {
        "kullanici_id": 1,
        "rol": "CIFTCI",
        "aktif": true
    }
}
```

### 14.2. Ziraat Mühendisi Kayıt İşlemi

Endpoint: POST /api/kimlik/kayit

Kimlik doğrulama: Gerekmez.

İstek JSON:

```json
{
    "ad": "Ayse",
    "soyad": "Yilmaz",
    "eposta": "muhendis@example.com",
    "telefon": "5551234568",
    "rol": "MUHENDIS",
    "uzmanlik_alani": "Toprak Bilimi",
    "diploma_numarasi": "ZM20260001",
    "sifre": "OrnekTest123!",
    "sifre_tekrar": "OrnekTest123!"
}
```

Başarılı yanıt (201):

```json
{
    "basarili": true,
    "mesaj": "Kaydiniz alindi. Admin onayi bekleniyor.",
    "veri": {
        "kullanici_id": 2,
        "rol": "MUHENDIS",
        "aktif": true,
        "onay_durumu": "bekliyor"
    }
}
```

Kurallar:

- aktif alanı hesabın genel aktiflik durumudur.
- Mühendis onay durumu ayrı kontrol edilmelidir.
- Aktif olsa bile onaylanmamış mühendis giriş yapamaz.
- Kayıt sonucunda JWT token oluşturulmamalıdır.
- Kullanıcı giriş ekranına yönlendirilmelidir.
- İstekteki rol dışındaki yetki ve hesap durumu
  bilgileri kullanıcı tarafından belirlenemez.

### 14.3. Ortak Giriş İşlemi

Endpoint: POST /api/kimlik/giris

Kimlik doğrulama: Gerekmez.

İstek JSON:

```json
{
    "eposta": "ciftci@example.com",
    "sifre": "OrnekTest123!"
}
```

Başarılı yanıt (200):

```json
{
    "basarili": true,
    "mesaj": "Giris basarili.",
    "veri": {
        "access_token": "<JWT_TOKEN>",
        "token_turu": "Bearer",
        "gecerlilik_suresi": 3600,
        "kullanici": {
            "kullanici_id": 1,
            "ad": "Ahmet",
            "soyad": "Yilmaz",
            "eposta": "ciftci@example.com",
            "rol": "CIFTCI",
            "aktif": true
        }
    }
}
```

Kurallar:

- Giriş isteğinde rol bilgisi alınmamalıdır.
- Kullanıcının rolü veritabanından belirlenmelidir.
- Token geçerlilik süresi 3600 saniyedir.
- JWT kimliği kullanici_id değerinin string
  karşılığı olarak oluşturulmalıdır.
- Şifre hashleri yanıt içerisinde bulunmamalıdır.

### 14.4. Oturum Kontrolü

Endpoint: GET /api/kimlik/oturum

Kimlik doğrulama: Zorunlu.

HTTP başlığı:

Authorization: Bearer <JWT_TOKEN>

Başarılı yanıt (200):

```json
{
    "basarili": true,
    "mesaj": "Oturum gecerli.",
    "veri": {
        "kullanici_id": 1,
        "ad": "Ahmet",
        "soyad": "Yilmaz",
        "eposta": "ciftci@example.com",
        "rol": "CIFTCI",
        "aktif": true
    }
}
```

Kurallar:

- Token geçerliliği kontrol edilmelidir.
- Token iptal listesi kontrol edilmelidir.
- Kullanıcının güncel rolü sorgulanmalıdır.
- Hesap aktifliği kontrol edilmelidir.
- Mühendis onay durumu kontrol edilmelidir.

### 14.5. Oturum Kapatma

Endpoint: POST /api/kimlik/cikis

Kimlik doğrulama: Zorunlu.

İstek gövdesi: Gerekmez.

Başarılı yanıt (200):

```json
{
    "basarili": true,
    "mesaj": "Oturum kapatildi.",
    "veri": {}
}
```

Kurallar:

- JWT içerisindeki jti ve exp değerleri alınmalıdır.
- Token iptal bilgisi iptal_edilen_tokenlar
  tablosuna kaydedilmelidir.
- İptal nedeni cikis olmalıdır.
- İptal edilen token tekrar kullanılamamalıdır.

### 14.6. Hata Kodları

| HTTP | Hata kodu | Açıklama |
|---|---|---|
| 400 | GECERSIZ_VERI | Form bilgileri geçersiz |
| 400 | GECERSIZ_ROL | Kayıt rolü geçersiz |
| 400 | SIFRE_ESLESMIYOR | Şifreler eşleşmiyor |
| 401 | HATALI_GIRIS | E-posta veya şifre hatalı |
| 401 | TOKEN_EKSIK | Token gönderilmedi |
| 401 | TOKEN_GECERSIZ | Token geçersiz |
| 401 | TOKEN_SURESI_DOLDU | Oturum süresi doldu |
| 401 | TOKEN_IPTAL_EDILDI | Token iptal edilmiş |
| 403 | HESAP_PASIF | Kullanıcı hesabı pasif |
| 403 | ONAY_BEKLENIYOR | Mühendis hesabı onaylanmamış |
| 403 | BASVURU_REDDEDILDI | Mühendis başvurusu reddedilmiş |
| 403 | YETKISIZ_ISLEM | Kullanıcının işlem yetkisi yok |
| 403 | ERISIM_ENGELLENDI | Veri sahipliği kontrolü başarısız |
| 409 | EPOSTA_MEVCUT | E-posta zaten kayıtlı |
| 409 | DIPLOMA_MEVCUT | Diploma numarası zaten kayıtlı |
| 429 | COK_FAZLA_ISTEK | İstek sınırı aşıldı |
| 500 | SUNUCU_HATASI | Beklenmeyen sunucu hatası |

Örnek hata yanıtı:

```json
{
    "basarili": false,
    "mesaj": "E-posta veya sifre hatali.",
    "hata_kodu": "HATALI_GIRIS"
}
```

## 15. İstek ve Yanıt Kuralları

- Content-Type application/json olmalıdır.
- JSON alan isimleri Türkçe ve snake_case olmalıdır.
- E-posta başındaki ve sonundaki boşluklar temizlenmelidir.
- E-posta küçük harfe dönüştürülmelidir.
- Şifre alanlarında otomatik boşluk temizleme yapılmamalıdır.
- Kullanıcı ID değerleri pozitif integer olmalıdır.
- Geçersiz JSON istekleri HTTP 400 ile reddedilmelidir.
- SQL hatalarının teknik ayrıntıları kullanıcıya gösterilmemelidir.
- API sözleşmeleri Flutter ve backend tarafında aynı olmalıdır.
- Örnek hesap bilgileri yalnızca dokümantasyon ve test amaçlıdır.

## 16. Profil API Sözleşmeleri

### 16.1. Profil Görüntüleme

Endpoint: GET /api/profil

Kimlik doğrulama: Zorunlu.

Başarılı yanıt (200):

```json
{
    "basarili": true,
    "mesaj": "Profil bilgileri getirildi.",
    "veri": {
        "kullanici_id": 1,
        "ad": "Ahmet",
        "soyad": "Yilmaz",
        "eposta": "ciftci@example.com",
        "telefon": "5551234567",
        "rol": "CIFTCI",
        "aktif": true,
        "bildirim_izni": true,
        "rol_bilgileri": {
            "il": "Malatya",
            "ilce": "Darende"
        }
    }
}
```

Role özel bilgiler:

- CIFTCI: il, ilce
- MUHENDIS: uzmanlik_alani, diploma_numarasi,
  onay_durumu
- ADMIN: boş nesne {}

Kullanıcı kimliği JWT üzerinden alınmalıdır.
Şifre hashleri yanıt içerisinde bulunmamalıdır.

### 16.2. Profil Güncelleme

Endpoint: PATCH /api/profil

Kimlik doğrulama: Zorunlu.

Örnek istek JSON:

```json
{
    "ad": "Ahmet",
    "soyad": "Yilmaz",
    "telefon": "5559876543",
    "il": "Malatya",
    "ilce": "Darende",
    "bildirim_izni": true
}
```

Başarılı yanıt (200):

```json
{
    "basarili": true,
    "mesaj": "Profil guncellendi.",
    "veri": {}
}
```

Kurallar:

- Kullanıcı yalnızca kendi profilini güncelleyebilir.
- PATCH işleminde yalnızca gönderilen alanlar güncellenir.
- Ad, soyad, telefon ve bildirim izni güncellenebilir.
- Çiftçi il ve ilçe bilgilerini güncelleyebilir.
- Mühendis uzmanlık alanını güncelleyebilir.
- Diploma numarası doğrudan değiştirilemez.
- E-posta ilk sürümde değiştirilemez.
- Rol, aktiflik ve onay durumu değiştirilemez.
- İzin verilmeyen alanlar HTTP 400 ile reddedilmelidir.
- Alanlar backend tarafında doğrulanmalıdır.
- Kullanıcı ve profil güncellemeleri aynı transaction
  içinde gerçekleştirilmelidir.
- guncelleme_tarihi yenilenmelidir.

### 16.3. Şifre Değiştirme

Endpoint: PATCH /api/profil/sifre

Kimlik doğrulama: Zorunlu.

İstek JSON:

```json
{
    "mevcut_sifre": "EskiOrnek123!",
    "yeni_sifre": "YeniOrnek456!",
    "yeni_sifre_tekrar": "YeniOrnek456!"
}
```

Başarılı yanıt (200):

```json
{
    "basarili": true,
    "mesaj": "Sifre degistirildi. Yeniden giris yapiniz.",
    "veri": {
        "yeniden_giris_gerekli": true
    }
}
```

Kurallar:

- Mevcut şifre doğrulanmalıdır.
- Yeni şifre 8-128 karakter arasında olmalıdır.
- Yeni şifre ve tekrarı eşleşmelidir.
- Yeni şifre mevcut şifreyle aynı olmamalıdır.
- Yeni şifre scrypt ile hashlenmelidir.
- Kullanıcının önceki bütün tokenları geçersiz
  hale getirilmelidir.
- Mobil uygulamadaki oturum bilgileri temizlenmelidir.
- Kullanıcı giriş ekranına yönlendirilmelidir.

## 17. Bütün Oturumların Geçersiz Kılınması

kullanicilar tablosuna aşağıdaki alan eklenmelidir:

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| token_surumu | INTEGER | NOT NULL, DEFAULT 1, CHECK > 0 |

Kurallar:

- JWT oluşturulurken token_surumu bilgisi eklenmelidir.
- Her korumalı istekte JWT içerisindeki token_surumu
  ile veritabanındaki güncel değer karşılaştırılmalıdır.
- Değerler eşleşmiyorsa erişim reddedilmelidir.
- Şifre değiştirildiğinde token_surumu bir artırılmalıdır.
- Hesap pasifleştirildiğinde token_surumu artırılmalıdır.
- Böylece eski tokenların tamamı geçersiz hale gelmelidir.
- Normal çıkış işleminde yalnızca kullanılan token
  iptal listesine eklenmelidir.
- Bu yöntem için yeni tablo oluşturulmamalıdır.

## 18. İstek Sınırlandırma

Flask-Limiter kullanılmalıdır.

| Endpoint | Sınır |
|---|---|
| /api/kimlik/giris | Dakikada 5 istek |
| /api/kimlik/kayit | Dakikada 3 istek |
| /api/profil/sifre | Dakikada 3 istek |

Kurallar:

- Giriş ve kayıt sınırları istemci IP adresine göre
  uygulanmalıdır.
- Şifre değiştirme sınırı kullanıcı kimliğine göre
  uygulanmalıdır.
- Sınır aşıldığında HTTP 429 döndürülmelidir.
- Geliştirme ortamında bellek tabanlı depolama kullanılabilir.
- Üretim ortamında ortak ve kalıcı limit deposu kullanılmalıdır.
- Üretim ortamındaki proxy yapılandırmasına dikkat edilmelidir.

Hata yanıtı:

```json
{
    "basarili": false,
    "mesaj": "Cok fazla istek gonderdiniz. Daha sonra tekrar deneyiniz.",
    "hata_kodu": "COK_FAZLA_ISTEK"
}
```

## 19. Ek Test Senaryoları

| Test kodu | Senaryo | Beklenen sonuç |
|---|---|---|
| KD-T26 | Profil görüntüleme | 200 |
| KD-T27 | Geçerli profil güncelleme | 200 |
| KD-T28 | Profil üzerinden rol değiştirme | 400 |
| KD-T29 | Yanlış mevcut şifre | 400 |
| KD-T30 | Geçerli şifre değiştirme | 200 |
| KD-T31 | Şifre değişiminden sonra eski token | 401 |
| KD-T32 | Pasifleştirilen hesabın erişimi | 403 |
| KD-T33 | Giriş isteği sınırının aşılması | 429 |
| KD-T34 | Yeni şifreyle giriş | 200 |
| KD-T35 | Eski şifreyle giriş | 401 |
| KD-T36 | Token sürümü uyuşmazlığı | 401 |
| KD-T37 | Yeniden aktifleştirilen hesapta eski token | 401 |

## Üretim bağlantısı

FG-001, FG-002, FG-003, FG-004, FG-005, FG-006 · [P-02](../prompts/02-kimlik-dogrulama.md) · [test_kimlik_api.py](../../backend/tests/test_kimlik_api.py)

### AC-02.Ü • Yeniden üretim deneyi

İkinci e-posta kaydı engellenir. Onaysız mühendis ve pasif hesap giriş yapamaz. Çıkıştan önceki token ile oturum tekrar açılamaz.

**Girdi veya işlem.** {"ad":"Deniz","soyad":"Kaya","eposta":"deniz@example.test","telefon":"5551234567","rol":"CIFTCI","il":"Malatya","ilce":"Darende","sifre":"OrnekTest47!","sifre_tekrar":"OrnekTest47!"}
