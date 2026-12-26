# Akıllı Tarım - Veritabanı Tasarımı

## 1. Veritabanı Teknolojisi

- Veritabanı: PostgreSQL
- Veritabanı adı: akilli_tarim
- Veritabanı türü: İlişkisel
- Karakter kodlaması: UTF-8
- Toplam hedef tablo sayısı: 21

## 2. Veritabanı Tasarım Kuralları

- Önceki sürümden taşınan kayıtlar korunacaktır.
- 19 temel tabloya 003 güncellemesiyle iki bölge tablosu eklenir.
- Tablo ve sütun isimlerinde snake_case kullanılacaktır.
- İsimlendirmeler Türkçe olacaktır.
- Türkçe özel karakter kullanılmayacaktır.
- Primary Key ve Foreign Key ilişkileri tanımlanacaktır.
- Veri bütünlüğü korunacaktır.
- Şifreler hashlenerek saklanacaktır.
- Kullanıcıların veri sahipliği kontrol edilecektir.
- Gerekli sütunlara performans indeksleri eklenecektir.
- Mevcut veriler silinmeden şema güncellenecektir.

## 3. Tablo Listesi

| No | Tablo | Durum |
|---|---|---|
| 1 | kullanicilar | Güncellenecek |
| 2 | mahsuller | Güncellenecek |
| 3 | tarlalar | Mevcut |
| 4 | toprak_analizleri | Mevcut |
| 5 | mahsul_onerileri | Mevcut |
| 6 | mahsul_degerlendirmeleri | Mevcut |
| 7 | roller | Yeni |
| 8 | ciftciler | Yeni |
| 9 | ziraat_muhendisleri | Yeni |
| 10 | danismanlik_talepleri | Yeni |
| 11 | uzman_tavsiyeleri | Yeni |
| 12 | tarim_takvimi | Yeni |
| 13 | gelir_gider | Yeni |
| 14 | sulama_planlari | Yeni |
| 15 | besin_degerlendirmeleri | Yeni |
| 16 | bildirimler | Yeni |
| 17 | tarimsal_uyarilar | Yeni |
| 18 | mahsul_rehberleri | Yeni |
| 19 | iptal_edilen_tokenlar | Yeni |
| 20 | bolge_uyarilari | 003 |
| 21 | bolge_okumalari | 003 |

## 4. Kullanıcı Rolleri

| Rol kodu | Açıklama |
|---|---|
| CIFTCI | Çiftçi |
| MUHENDIS | Ziraat mühendisi |
| ADMIN | Sistem yöneticisi |

Her kullanıcı yalnızca bir role sahip olacaktır.

Ortak hesap bilgileri kullanicilar tablosunda,
role özel bilgiler ilgili profil tablolarında tutulacaktır.

Admin için ayrı profil tablosu oluşturulmayacaktır.
Admin, kullanicilar tablosunda ADMIN rolüyle saklanacaktır.

## 5. Tablo Alanları ve Kısıtlamalar

[Kurulum eki](ekler/01-sema-ve-baslangic.md) uygulamadaki SQL tiplerini, indeksleri ve kontrolleri içerir. Örnek sayısal kimlikler sabit değildir. Rol ve mahsul seçiminde kodları kullanın.ı

### 5.1. roller

Kullanıcı rollerinin merkezi olarak yönetilmesini sağlar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| rol_id | INTEGER | IDENTITY, PRIMARY KEY |
| rol_kodu | VARCHAR(20) | NOT NULL, UNIQUE |
| rol_adi | VARCHAR(50) | NOT NULL |
| aciklama | TEXT | NULL |

Başlangıç kayıtları:

| rol_id | rol_kodu | rol_adi |
|---|---|---|
| 1 | CIFTCI | Çiftçi |
| 2 | MUHENDIS | Ziraat Mühendisi |
| 3 | ADMIN | Sistem Yöneticisi |

Kurallar:
- Rol kodu yalnızca CIFTCI, MUHENDIS veya ADMIN olabilir.
- Roller başlangıç verisi olarak oluşturulmalıdır.
- Kullanıcılar kendi rollerini değiştiremez.

### 5.2. kullanicilar

Tüm kullanıcıların ortak hesap bilgilerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| kullanici_id | INTEGER | IDENTITY, PRIMARY KEY |
| rol_id | INTEGER | NOT NULL, FOREIGN KEY |
| ad | VARCHAR(50) | NOT NULL |
| soyad | VARCHAR(50) | NOT NULL |
| eposta | VARCHAR(150) | NOT NULL, UNIQUE |
| sifre_hash | TEXT | NOT NULL |
| telefon | VARCHAR(20) | NOT NULL |
| aktif | BOOLEAN | NOT NULL, DEFAULT TRUE |
| bildirim_izni | BOOLEAN | NOT NULL, DEFAULT TRUE |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| guncelleme_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| token_surumu | INTEGER | NOT NULL, DEFAULT 1, CHECK > 0 |

İlişkiler:
- rol_id -> roller(rol_id), ON DELETE RESTRICT

Kurallar:
- E-posta küçük harfe dönüştürülerek saklanmalıdır.
- E-posta büyük/küçük harf fark etmeksizin benzersiz olmalıdır.
- Şifre açık metin olarak saklanmamalıdır.
- Pasif hesaplar giriş yapamamalıdır.
- Kullanıcılar fiziksel olarak silinmek yerine pasifleştirilmelidir.
- Güncelleme işlemlerinde guncelleme_tarihi yenilenmelidir.
- Yeni kullanıcıların token_surumu değeri 1 olmalıdır.
- Şifre değiştirildiğinde token_surumu bir artırılmalıdır.
- Hesap pasifleştirildiğinde token_surumu bir artırılmalıdır.
- JWT içerisindeki token sürümü güncel değerle eşleşmelidir.
- Eşleşmeyen tokenların erişimi engellenmelidir.

### 5.3. ciftciler

Çiftçi rolüne özel profil bilgilerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| kullanici_id | INTEGER | PRIMARY KEY, FOREIGN KEY |
| il | VARCHAR(50) | NOT NULL |
| ilce | VARCHAR(50) | NOT NULL |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE CASCADE

Kurallar:
- Yalnızca CIFTCI rolündeki kullanıcılar için kayıt oluşturulur.
- Her çiftçinin yalnızca bir profil kaydı olabilir.
- Kullanıcı hesabı ve çiftçi profili aynı transaction içinde oluşturulur.

### 5.4. ziraat_muhendisleri

Ziraat mühendislerine özel profil ve onay bilgilerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| kullanici_id | INTEGER | PRIMARY KEY, FOREIGN KEY |
| uzmanlik_alani | VARCHAR(150) | NOT NULL |
| diploma_numarasi | VARCHAR(50) | NOT NULL, UNIQUE |
| onay_durumu | VARCHAR(20) | NOT NULL, DEFAULT 'bekliyor' |
| onaylayan_id | INTEGER | FOREIGN KEY, NULL |
| onay_tarihi | TIMESTAMPTZ | NULL |
| red_nedeni | TEXT | NULL |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE CASCADE
- onaylayan_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT

Kurallar:
- Yalnızca MUHENDIS rolündeki kullanıcılar için kayıt oluşturulur.
- Onay durumu bekliyor, onaylandi veya reddedildi olabilir.
- Yeni mühendis kayıtları bekliyor durumunda oluşturulur.
- Onaylanmamış mühendisler sisteme giriş yapamaz.
- Onay ve ret işlemlerini yalnızca ADMIN gerçekleştirebilir.
- Onay veya ret işleminde onaylayan_id ve onay_tarihi kaydedilir.
- Reddedilen başvurularda red_nedeni zorunludur.
- Kullanıcı hesabı ve mühendis profili aynı transaction içinde oluşturulur.

### 5.5. mahsuller

Sistemde bulunan mahsullerin temel bilgilerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| mahsul_id | INTEGER | IDENTITY, PRIMARY KEY |
| mahsul_kodu | VARCHAR(50) | NOT NULL, UNIQUE |
| mahsul_adi | VARCHAR(100) | NOT NULL |
| aciklama | TEXT | NULL |
| gorsel_yolu | VARCHAR(255) | NOT NULL |
| aktif | BOOLEAN | NOT NULL, DEFAULT TRUE |

Kurallar:
- Mevcut 22 mahsul kaydı korunmalıdır.
- Mahsul kodları makine öğrenmesi modelinin sınıflarıyla uyumlu olmalıdır.
- Mahsul bilgilerini yalnızca ADMIN yönetebilir.
- Analizlerle ilişkili mahsuller fiziksel olarak silinmemelidir.
- Kullanılmayan mahsuller pasifleştirilmelidir.
- Geçmiş analizlerde pasifleştirilmiş mahsuller görüntülenebilmelidir.

### 5.6. tarlalar

Çiftçilerin tarla bilgilerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| tarla_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| mahsul_id | INTEGER | FOREIGN KEY, NULL |
| tarla_adi | VARCHAR(100) | NOT NULL |
| il | VARCHAR(50) | NOT NULL |
| ilce | VARCHAR(50) | NULL |
| alan_dekar | NUMERIC(12,2) | NOT NULL, CHECK > 0 |
| aciklama | TEXT | NULL |
| aktif | BOOLEAN | NOT NULL, DEFAULT TRUE |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| guncelleme_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT
- mahsul_id -> mahsuller(mahsul_id), ON DELETE SET NULL

İndeksler:
- idx_tarlalar_kullanici(kullanici_id)

Kurallar:
- Tarla sahibi CIFTCI rolüne sahip olmalıdır.
- Tarla büyüklüğü sıfırdan büyük olmalıdır.
- Kullanıcı yalnızca kendi tarlalarını yönetebilir.
- Silme işlemi aktif alanının FALSE yapılmasıyla gerçekleştirilir.
- Pasif tarlalar normal tarla listesinde gösterilmez.
- Geçmiş analizlerle olan ilişkiler korunur.
- Güncelleme işlemlerinde guncelleme_tarihi yenilenir.

### 5.7. toprak_analizleri

Kullanıcıların gerçekleştirdiği toprak analizlerini
ve mahsul uygunluk analizlerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| analiz_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| tarla_id | INTEGER | FOREIGN KEY, NULL |
| azot | DOUBLE PRECISION | NOT NULL, CHECK >= 0 |
| fosfor | DOUBLE PRECISION | NOT NULL, CHECK >= 0 |
| potasyum | DOUBLE PRECISION | NOT NULL, CHECK >= 0 |
| sicaklik | DOUBLE PRECISION | NOT NULL |
| nem | DOUBLE PRECISION | NOT NULL, CHECK 0-100 |
| ph | DOUBLE PRECISION | NOT NULL, CHECK 0-14 |
| yagis | DOUBLE PRECISION | NOT NULL, CHECK >= 0 |
| algoritma | VARCHAR(100) | NOT NULL |
| analiz_turu | VARCHAR(30) | NOT NULL |
| analiz_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT
- tarla_id -> tarlalar(tarla_id), ON DELETE SET NULL

İndeksler:
- idx_analizler_kullanici_tarih(kullanici_id, analiz_tarihi DESC)
- idx_analizler_tarla(tarla_id)

Kurallar:
- Analiz türü toprak_analizi veya mahsul_kontrolu olabilir.
- Kullanılan algoritma Random Forest olacaktır.
- Sayısal alanlarda NaN ve sonsuz değerler kabul edilmez.
- Tarla seçimi zorunlu değildir.
- Tarla seçilmişse ilgili tarla kullanıcıya ait olmalıdır.
- Çiftçi yalnızca kendi analizlerini görüntüleyebilir.
- Mühendis yalnızca kendisine danışmanlık kapsamında
  paylaşılan analizleri görüntüleyebilir.
- Analiz sonuçları sonradan değiştirilmemelidir.
- Analiz ve sonuç kayıtları aynı transaction içinde oluşturulmalıdır.


### 5.8. mahsul_onerileri

Makine öğrenmesi modelinin ürettiği mahsul önerilerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| oneri_id | INTEGER | IDENTITY, PRIMARY KEY |
| analiz_id | INTEGER | NOT NULL, FOREIGN KEY |
| mahsul_id | INTEGER | NOT NULL, FOREIGN KEY |
| skor | NUMERIC(5,2) | NOT NULL, CHECK 0-100 |
| sira | INTEGER | NOT NULL, CHECK > 0 |

İlişkiler:
- analiz_id -> toprak_analizleri(analiz_id), ON DELETE CASCADE
- mahsul_id -> mahsuller(mahsul_id), ON DELETE RESTRICT

Benzersizlik kısıtlamaları:
- UNIQUE(analiz_id, mahsul_id)
- UNIQUE(analiz_id, sira)

Kurallar:
- Aynı analizde aynı mahsul birden fazla önerilemez.
- Öneriler model skoruna göre azalan sırada oluşturulur.
- En yüksek skora sahip mahsulün sıra değeri 1 olmalıdır.
- Skor yüzde biçiminde saklanmalıdır.
- Model skoru kesin yetiştirme başarısı garantisi değildir.
- Kullanıcı öneri skorlarını manuel olarak değiştiremez.


### 5.9. mahsul_degerlendirmeleri

Kullanıcının seçtiği mahsulün model tarafından
değerlendirilmesi sonucunda oluşan kayıtları saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| degerlendirme_id | INTEGER | IDENTITY, PRIMARY KEY |
| analiz_id | INTEGER | NOT NULL, UNIQUE, FOREIGN KEY |
| secilen_mahsul_id | INTEGER | NOT NULL, FOREIGN KEY |
| model_skoru | NUMERIC(5,2) | NOT NULL, CHECK 0-100 |
| durum | VARCHAR(20) | NOT NULL |
| uyari | BOOLEAN | NOT NULL, DEFAULT FALSE |
| mesaj | TEXT | NOT NULL |

İlişkiler:
- analiz_id -> toprak_analizleri(analiz_id), ON DELETE CASCADE
- secilen_mahsul_id -> mahsuller(mahsul_id), ON DELETE RESTRICT

Kurallar:
- Durum yuksek, orta veya dusuk olabilir.
- Her mahsul kontrolü analizi için bir değerlendirme kaydı oluşturulur.
- Normal toprak analizleri için değerlendirme kaydı oluşturulmaz.
- Model skoru backend tarafından hesaplanmalıdır.
- Değerlendirme eşikleri mevcut backend iş kurallarına uygun olmalıdır.
- Düşük uygunluk durumunda kullanıcıya uyarı gösterilmelidir.
- Değerlendirme sonuçları kullanıcı tarafından değiştirilemez.


### 5.10. danismanlik_talepleri

Çiftçilerin ziraat mühendislerine gönderdiği
danışmanlık taleplerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| talep_id | INTEGER | IDENTITY, PRIMARY KEY |
| ciftci_id | INTEGER | NOT NULL, FOREIGN KEY |
| muhendis_id | INTEGER | NOT NULL, FOREIGN KEY |
| analiz_id | INTEGER | FOREIGN KEY, NULL |
| baslik | VARCHAR(150) | NOT NULL |
| aciklama | TEXT | NOT NULL |
| durum | VARCHAR(20) | NOT NULL, DEFAULT 'bekliyor' |
| red_nedeni | TEXT | NULL |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| guncelleme_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- ciftci_id -> ciftciler(kullanici_id), ON DELETE RESTRICT
- muhendis_id -> ziraat_muhendisleri(kullanici_id), ON DELETE RESTRICT
- analiz_id -> toprak_analizleri(analiz_id), ON DELETE RESTRICT

İndeksler:
- idx_talepler_ciftci(ciftci_id, durum)
- idx_talepler_muhendis(muhendis_id, durum)

Durum değerleri:
- bekliyor
- kabul_edildi
- reddedildi
- tamamlandi
- iptal_edildi

Kurallar:
- Yalnızca aktif çiftçiler talep oluşturabilir.
- Yalnızca aktif ve onaylanmış mühendislere talep gönderilebilir.
- Paylaşılan analiz ilgili çiftçiye ait olmalıdır.
- Analiz paylaşımı zorunlu değildir.
- Yeni talepler bekliyor durumunda oluşturulur.
- Mühendis bekleyen talebi kabul edebilir veya reddedebilir.
- Çiftçi bekleyen talebi iptal edebilir.
- Kabul edilen talep mühendis tarafından tamamlanabilir.
- Talep tamamlanmadan önce en az bir uzman tavsiyesi bulunmalıdır.
- Reddedilen taleplerde red_nedeni zorunludur.
- Tamamlanan, reddedilen ve iptal edilen talepler tekrar açılamaz.
- Talep durum değişikliklerinde ilgili kullanıcıya bildirim oluşturulur.
- Kullanıcılar yalnızca tarafı oldukları talepleri görüntüleyebilir.


### 5.11. uzman_tavsiyeleri

Ziraat mühendislerinin danışmanlık taleplerine
verdiği uzman görüşlerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| tavsiye_id | INTEGER | IDENTITY, PRIMARY KEY |
| talep_id | INTEGER | NOT NULL, FOREIGN KEY |
| muhendis_id | INTEGER | NOT NULL, FOREIGN KEY |
| baslik | VARCHAR(150) | NOT NULL |
| tavsiye_metni | TEXT | NOT NULL |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| guncelleme_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- talep_id -> danismanlik_talepleri(talep_id), ON DELETE RESTRICT
- muhendis_id -> ziraat_muhendisleri(kullanici_id), ON DELETE RESTRICT

İndeksler:
- idx_tavsiyeler_talep(talep_id)

Kurallar:
- Tavsiyeyi yalnızca ilgili talebin mühendisi oluşturabilir.
- Mühendis aktif ve onaylanmış olmalıdır.
- Tavsiye yalnızca kabul edilmiş taleplere eklenebilir.
- Bir danışmanlık talebine birden fazla tavsiye eklenebilir.
- Başlık ve tavsiye metni boş bırakılamaz.
- Talep tamamlanmadan önce mühendis kendi tavsiyelerini düzenleyebilir.
- Talep tamamlandıktan sonra tavsiyeler değiştirilemez.
- Çiftçi yalnızca kendi taleplerine ait tavsiyeleri görebilir.
- Yeni tavsiye oluşturulduğunda çiftçiye bildirim gönderilir.


### 5.12. tarim_takvimi

Çiftçilerin tarımsal faaliyetlerini planlamasını sağlar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| etkinlik_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| tarla_id | INTEGER | FOREIGN KEY, NULL |
| baslik | VARCHAR(150) | NOT NULL |
| etkinlik_turu | VARCHAR(30) | NOT NULL |
| aciklama | TEXT | NULL |
| baslangic_tarihi | DATE | NOT NULL |
| bitis_tarihi | DATE | NULL |
| tamamlandi | BOOLEAN | NOT NULL, DEFAULT FALSE |
| hatirlatma_aktif | BOOLEAN | NOT NULL, DEFAULT FALSE |
| hatirlatma_zamani | TIMESTAMPTZ | NULL |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| guncelleme_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT
- tarla_id -> tarlalar(tarla_id), ON DELETE SET NULL

İndeksler:
- idx_takvim_kullanici_tarih(kullanici_id, baslangic_tarihi)

Etkinlik türleri:
- ekim
- hasat
- sulama
- gubreleme
- ilaclama
- bakim
- diger

Kurallar:
- Yalnızca çiftçiler etkinlik oluşturabilir.
- Kullanıcı yalnızca kendi etkinliklerini yönetebilir.
- Tarla seçimi zorunlu değildir.
- Seçilen tarla kullanıcıya ait olmalıdır.
- Bitiş tarihi başlangıç tarihinden önce olamaz.
- Etkinlikler oluşturulabilir, listelenebilir,
  güncellenebilir ve silinebilir.
- Etkinlikler tamamlandı olarak işaretlenebilir.
- Hatırlatma aktifse hatırlatma zamanı zorunludur.
- Hatırlatma kapatıldığında hatırlatma zamanı NULL yapılmalıdır.
- Silinen etkinliklerin bekleyen hatırlatmaları iptal edilmelidir.
- Tarih bazlı filtreleme desteklenmelidir.

### 5.13. gelir_gider

Çiftçilerin tarımsal gelir ve gider kayıtlarını saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| kayit_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| tarla_id | INTEGER | FOREIGN KEY, NULL |
| islem_turu | VARCHAR(10) | NOT NULL |
| kategori | VARCHAR(30) | NOT NULL |
| tutar | NUMERIC(14,2) | NOT NULL, CHECK > 0 |
| aciklama | TEXT | NULL |
| islem_tarihi | DATE | NOT NULL |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| guncelleme_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT
- tarla_id -> tarlalar(tarla_id), ON DELETE SET NULL

İndeksler:
- idx_gelir_gider_kullanici_tarih(kullanici_id, islem_tarihi)

İşlem türleri:
- gelir
- gider

Gelir kategorileri:
- mahsul_satisi
- devlet_destegi
- diger_gelir

Gider kategorileri:
- tohum
- gubre
- ilac
- sulama
- yakit
- iscilik
- ekipman
- diger_gider

Kurallar:
- Yalnızca çiftçiler kayıt oluşturabilir.
- Kullanıcı yalnızca kendi kayıtlarına erişebilir.
- Para birimi Türk lirasıdır (TRY).
- Tutar sıfırdan büyük olmalıdır.
- İşlem türü ve kategori birbiriyle uyumlu olmalıdır.
- Seçilen tarla kullanıcıya ait olmalıdır.
- Ekleme, listeleme, güncelleme ve silme desteklenmelidir.
- Tarih, kategori ve işlem türü filtreleri bulunmalıdır.
- Net kazanç = toplam gelir - toplam gider.
- Toplamlar seçilen filtrelere göre hesaplanmalıdır.


### 5.14. sulama_planlari

Çiftçilerin sulama önerilerini ve sulama planlarını saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| plan_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| tarla_id | INTEGER | NOT NULL, FOREIGN KEY |
| mahsul_id | INTEGER | NOT NULL, FOREIGN KEY |
| toprak_nemi | DOUBLE PRECISION | NOT NULL, CHECK 0-100 |
| sicaklik | DOUBLE PRECISION | NOT NULL |
| beklenen_yagis | DOUBLE PRECISION | NOT NULL, CHECK >= 0 |
| sulama_gerekli | BOOLEAN | NOT NULL |
| onerilen_su_litre | NUMERIC(14,2) | NOT NULL, CHECK >= 0 |
| planlanan_tarih | DATE | NOT NULL |
| oneri_metni | TEXT | NOT NULL |
| durum | VARCHAR(20) | NOT NULL, DEFAULT 'planlandi' |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| guncelleme_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT
- tarla_id -> tarlalar(tarla_id), ON DELETE RESTRICT
- mahsul_id -> mahsuller(mahsul_id), ON DELETE RESTRICT

İndeksler:
- idx_sulama_kullanici_tarih(kullanici_id, planlanan_tarih)

Durum değerleri:
- planlandi
- tamamlandi
- iptal_edildi

Kurallar:
- Yalnızca çiftçiler sulama planı oluşturabilir.
- Tarla kullanıcıya ait ve aktif olmalıdır.
- Sayısal girdiler sonlu değerlerden oluşmalıdır.
- Sulama önerisi kurallara dayalı hesaplanmalıdır.
- Toprak nemi yüzde olarak alınmalıdır.
- Sıcaklık Celsius, yağış milimetre olarak alınmalıdır.
- Önerilen toplam su miktarı litre olarak hesaplanmalıdır.
- Sulama gerekli değilse önerilen su miktarı sıfır olmalıdır.
- Kullanıcı planlarını görüntüleyebilir ve iptal edebilir.
- Sulama tamamlandı olarak işaretlenebilir.
- Hesaplama formülleri ilgili modül dokümanında tanımlanmalıdır.
- Öneriler kesin sulama talimatı olarak sunulmamalıdır.


### 5.15. besin_degerlendirmeleri

Topraktaki azot, fosfor ve potasyum değerlerinin
değerlendirme sonuçlarını saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| degerlendirme_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| tarla_id | INTEGER | FOREIGN KEY, NULL |
| mahsul_id | INTEGER | NOT NULL, FOREIGN KEY |
| azot | DOUBLE PRECISION | NOT NULL, CHECK >= 0 |
| fosfor | DOUBLE PRECISION | NOT NULL, CHECK >= 0 |
| potasyum | DOUBLE PRECISION | NOT NULL, CHECK >= 0 |
| azot_durumu | VARCHAR(10) | NOT NULL |
| fosfor_durumu | VARCHAR(10) | NOT NULL |
| potasyum_durumu | VARCHAR(10) | NOT NULL |
| oneri_metni | TEXT | NOT NULL |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT
- tarla_id -> tarlalar(tarla_id), ON DELETE SET NULL
- mahsul_id -> mahsuller(mahsul_id), ON DELETE RESTRICT

İndeksler:
- idx_besin_kullanici_tarih(kullanici_id, olusturma_tarihi DESC)

Besin durumları:
- dusuk
- yeterli
- yuksek

Kurallar:
- Yalnızca çiftçiler değerlendirme oluşturabilir.
- Sayısal girdiler negatif veya sonsuz olamaz.
- NaN değerleri kabul edilmez.
- Ölçüm birimleri ve mahsule özgü referans aralıkları
  ilgili modül dokümanında açıkça belirtilmelidir.
- Sonuçlar backend tarafından hesaplanmalıdır.
- Seçilen tarla kullanıcıya ait olmalıdır.
- Kullanıcı yalnızca kendi sonuçlarını görüntüleyebilir.
- Geçmiş değerlendirme sonuçları değiştirilemez.
- Öneriler bilgilendirme amaçlı olmalıdır.


### 5.16. bildirimler

Kullanıcılara gönderilen uygulama içi bildirimleri saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| bildirim_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| baslik | VARCHAR(150) | NOT NULL |
| mesaj | TEXT | NOT NULL |
| bildirim_turu | VARCHAR(30) | NOT NULL |
| okundu | BOOLEAN | NOT NULL, DEFAULT FALSE |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| okunma_tarihi | TIMESTAMPTZ | NULL |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT

İndeksler:
- idx_bildirim_kullanici_tarih(kullanici_id, olusturma_tarihi DESC)
- idx_bildirim_kullanici_okundu(kullanici_id, okundu)

Bildirim türleri:
- sistem
- danismanlik
- uzman_tavsiyesi
- muhendis_onayi
- mahsul_rehberi
- tarim_takvimi
- tarimsal_uyari
- sulama

Kurallar:
- Bildirimler backend tarafından oluşturulmalıdır.
- Yeni bildirimler okunmamış olarak kaydedilmelidir.
- Kullanıcı yalnızca kendi bildirimlerini görebilir.
- Bildirimler yeniden eskiye doğru sıralanmalıdır.
- Okunmamış bildirim sayısı hesaplanabilmelidir.
- Bildirim okunduğunda okunma_tarihi kaydedilmelidir.
- Tüm bildirimleri okundu işaretleme desteklenmelidir.
- Kullanıcının bildirim tercihleri dikkate alınmalıdır.
- Zorunlu hesap ve güvenlik bildirimleri engellenmemelidir.
- Mühendis onay sonucu giriş denemesinde de gösterilmelidir.


### 5.17. tarimsal_uyarilar

Hava durumu verilerinden oluşturulan tarımsal
risk uyarılarını saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| uyari_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| tarla_id | INTEGER | FOREIGN KEY, NULL |
| uyari_turu | VARCHAR(30) | NOT NULL |
| risk_seviyesi | VARCHAR(10) | NOT NULL |
| il | VARCHAR(50) | NOT NULL |
| ilce | VARCHAR(50) | NULL |
| olculen_deger | DOUBLE PRECISION | NOT NULL |
| esik_deger | DOUBLE PRECISION | NOT NULL |
| birim | VARCHAR(20) | NOT NULL |
| veri_kaynagi | VARCHAR(100) | NOT NULL |
| baslik | VARCHAR(150) | NOT NULL |
| mesaj | TEXT | NOT NULL |
| baslangic_zamani | TIMESTAMPTZ | NOT NULL |
| bitis_zamani | TIMESTAMPTZ | NOT NULL |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT
- tarla_id -> tarlalar(tarla_id), ON DELETE SET NULL

İndeksler:
- idx_uyarilar_kullanici_zaman(kullanici_id, bitis_zamani)

Benzersizlik kısıtlaması:
- UNIQUE NULLS NOT DISTINCT
  (kullanici_id, tarla_id, uyari_turu, baslangic_zamani)

Uyarı türleri:
- don
- yuksek_sicaklik
- yogun_yagis

Risk seviyeleri:
- dusuk
- orta
- yuksek

Kurallar:
- Gerçek hava durumu servisinden alınan veriler kullanılmalıdır.
- Uyarılar backend tarafından oluşturulmalıdır.
- Uyarı eşikleri modül dokümanında tanımlanmalıdır.
- Sayısal değerler sonlu olmalıdır.
- Bitiş zamanı başlangıç zamanından sonra olmalıdır.
- Tarla seçilmişse kullanıcıya ait olmalıdır.
- Süresi dolan uyarılar aktif uyarı listesinde gösterilmemelidir.
- Aynı konum ve zaman diliminde tekrar eden uyarılar önlenmelidir.
- Yeni uyarı oluştuğunda bildirim oluşturulmalıdır.
- Hava durumu servisi çalışmadığında sahte veri üretilmemelidir.


### 5.18. mahsul_rehberleri

Ziraat mühendislerinin hazırladığı ve admin tarafından
onaylanan mahsul yetiştirme rehberlerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| rehber_id | INTEGER | IDENTITY, PRIMARY KEY |
| mahsul_id | INTEGER | NOT NULL, FOREIGN KEY |
| muhendis_id | INTEGER | NOT NULL, FOREIGN KEY |
| baslik | VARCHAR(150) | NOT NULL |
| ekim_bilgisi | TEXT | NOT NULL |
| hasat_bilgisi | TEXT | NOT NULL |
| sulama_bilgisi | TEXT | NOT NULL |
| toprak_gereksinimi | TEXT | NOT NULL |
| gubreleme_bilgisi | TEXT | NULL |
| hastalik_ve_zararlilar | TEXT | NULL |
| genel_aciklama | TEXT | NULL |
| kaynaklar | TEXT | NOT NULL |
| onay_durumu | VARCHAR(20) | NOT NULL, DEFAULT 'taslak' |
| onaylayan_id | INTEGER | FOREIGN KEY, NULL |
| onay_tarihi | TIMESTAMPTZ | NULL |
| red_nedeni | TEXT | NULL |
| olusturma_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| guncelleme_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |

İlişkiler:
- mahsul_id -> mahsuller(mahsul_id), ON DELETE RESTRICT
- muhendis_id -> ziraat_muhendisleri(kullanici_id), ON DELETE RESTRICT
- onaylayan_id -> kullanicilar(kullanici_id), ON DELETE RESTRICT

İndeksler:
- idx_rehber_mahsul_durum(mahsul_id, onay_durumu)
- idx_rehber_muhendis(muhendis_id)

Onay durumları:
- taslak
- bekliyor
- onaylandi
- reddedildi

Kurallar:
- Yalnızca aktif ve onaylanmış mühendisler içerik oluşturabilir.
- Yeni içerikler taslak durumunda oluşturulur.
- Mühendis kendi taslağını düzenleyebilir.
- Mühendis içeriği admin onayına gönderebilir.
- Onay bekleyen içerikler mühendis tarafından değiştirilemez.
- Yalnızca ADMIN içerik onaylayabilir veya reddedebilir.
- Reddedilen içeriklerde red_nedeni zorunludur.
- Reddedilen içerikler düzenlenip tekrar onaya gönderilebilir.
- Çiftçiler yalnızca onaylanan içerikleri görüntüleyebilir.
- Onaylanan içerik değiştirildiğinde yeniden onay gerekir.
- İçeriklerde güvenilir tarımsal kaynaklar belirtilmelidir.
- Onay veya ret sonucunda mühendise bildirim oluşturulmalıdır.

### 5.19. iptal_edilen_tokenlar

Oturumu kapatılan veya güvenlik nedeniyle geçersiz
hale getirilen JWT tokenlarının bilgilerini saklar.

| Alan | Veri tipi | Kısıtlama |
|---|---|---|
| iptal_id | INTEGER | IDENTITY, PRIMARY KEY |
| kullanici_id | INTEGER | NOT NULL, FOREIGN KEY |
| jti | VARCHAR(36) | NOT NULL, UNIQUE |
| iptal_nedeni | VARCHAR(30) | NOT NULL |
| iptal_tarihi | TIMESTAMPTZ | NOT NULL, DEFAULT CURRENT_TIMESTAMP |
| sona_erme_tarihi | TIMESTAMPTZ | NOT NULL |

İlişkiler:
- kullanici_id -> kullanicilar(kullanici_id), ON DELETE CASCADE

İndeksler:
- idx_iptal_token_sona_erme(sona_erme_tarihi)
- idx_iptal_token_kullanici(kullanici_id)

İptal nedenleri:
- cikis
- guvenlik
- sifre_degisikligi

Kurallar:
- JWT tokenının tamamı saklanmamalıdır.
- Tokenın benzersiz jti değeri saklanmalıdır.
- Çıkış işleminde token iptal kaydı oluşturulmalıdır.
- Her korumalı API isteğinde iptal listesi kontrol edilmelidir.
- İptal edilen token tekrar kullanılamamalıdır.
- Süresi dolmuş token kayıtları temizlenebilmelidir.
- İptal kayıtları sunucu yeniden başlatıldığında korunmalıdır.
- Bu tabloya mobil uygulama doğrudan erişememelidir.

### 5.20. bolge_uyarilari

id birincil anahtardır. admin_id kullanicilar tablosuna bağlanır. Yönetici silinirse alan boş kalır. il, isteğe bağlı ilce, seviye, baslik, mesaj, bitis, surum ve guncelleme alanları duyurunun kapsamını belirler.

### 5.21. bolge_okumalari

uyari_id ve kullanici_id birlikte birincil anahtardır. surum okunan sürümü belirtir. İlgili uyarı veya kullanıcı silinince okuma kaydı da silinir. [SQL](../backend/database/migrasyonlar/003_bolge_uyarilari.sql)

## 6. Veritabanı İlişkileri

| Ana tablo | İlişkili tablo | İlişki |
|---|---|---|
| roller | kullanicilar | 1:N |
| kullanicilar | ciftciler | 1:0..1 |
| kullanicilar | ziraat_muhendisleri | 1:0..1 |
| kullanicilar | tarlalar | 1:N |
| kullanicilar | toprak_analizleri | 1:N |
| kullanicilar | tarim_takvimi | 1:N |
| kullanicilar | gelir_gider | 1:N |
| kullanicilar | sulama_planlari | 1:N |
| kullanicilar | besin_degerlendirmeleri | 1:N |
| kullanicilar | bildirimler | 1:N |
| kullanicilar | tarimsal_uyarilar | 1:N |
| kullanicilar | ziraat_muhendisleri (onaylayan) | 1:N |
| kullanicilar | mahsul_rehberleri (onaylayan) | 1:N |
| mahsuller | tarlalar | 1:N |
| mahsuller | mahsul_onerileri | 1:N |
| mahsuller | mahsul_degerlendirmeleri | 1:N |
| mahsuller | mahsul_rehberleri | 1:N |
| mahsuller | sulama_planlari | 1:N |
| mahsuller | besin_degerlendirmeleri | 1:N |
| tarlalar | toprak_analizleri | 1:N |
| tarlalar | tarim_takvimi | 1:N |
| tarlalar | gelir_gider | 1:N |
| tarlalar | sulama_planlari | 1:N |
| tarlalar | besin_degerlendirmeleri | 1:N |
| tarlalar | tarimsal_uyarilar | 1:N |
| toprak_analizleri | mahsul_onerileri | 1:N |
| toprak_analizleri | mahsul_degerlendirmeleri | 1:0..1 |
| toprak_analizleri | danismanlik_talepleri | 1:N |
| ciftciler | danismanlik_talepleri | 1:N |
| ziraat_muhendisleri | danismanlik_talepleri | 1:N |
| ziraat_muhendisleri | uzman_tavsiyeleri | 1:N |
| ziraat_muhendisleri | mahsul_rehberleri | 1:N |
| danismanlik_talepleri | uzman_tavsiyeleri | 1:N |
| kullanicilar | iptal_edilen_tokenlar | 1:N |

1:N, bire çok ilişkiyi ifade eder.
1:0..1, isteğe bağlı bire bir ilişkiyi ifade eder.
Foreign Key alanlarının zorunluluğu ilgili tablo
tanımlarında belirtilmiştir.

## 7. Veri Bütünlüğü

- Her tabloda Primary Key bulunmalıdır.
- İlişkiler Foreign Key ile güvence altına alınmalıdır.
- Zorunlu alanlarda NOT NULL kullanılmalıdır.
- Benzersiz alanlarda UNIQUE kullanılmalıdır.
- Sayısal sınırlar CHECK ile kontrol edilmelidir.
- Durum ve kategori değerleri CHECK ile sınırlandırılmalıdır.
- Birbiriyle ilişkili kayıt işlemlerinde transaction kullanılmalıdır.
- Başarısız işlemlerde ROLLBACK uygulanmalıdır.
- Veri sahipliği backend tarafında doğrulanmalıdır.
- Kullanıcı kimliği doğrulanmış oturumdan alınmalıdır.
- Kullanıcıdan gelen kimlik bilgilerine doğrudan güvenilmemelidir.
- Rol ve profil tabloları arasındaki tutarlılık korunmalıdır.
- Tarih alanları UTC tabanlı saklanmalıdır.
- Parasal hesaplamalarda NUMERIC kullanılmalıdır.
- Sayısal ölçümlerde NaN ve sonsuz değerler engellenmelidir.

## 8. Veritabanı Dosya Yapısı

backend/
└── database/
    ├── baglanti.py
    ├── tablolar.sql
    ├── baslangic_verileri.sql
    ├── migrasyonlar/
    │   └── 001_coklu_rol_ve_moduller.sql
    └── admin_olustur.py

### baglanti.py
PostgreSQL bağlantısını yönetir.

### tablolar.sql
Temel 19 tabloyu oluşturur. Temiz kurulumda 003_bolge_uyarilari.sql ayrıca uygulanır.

### baslangic_verileri.sql
Üç kullanıcı rolünü ve mevcut 22 mahsul kaydını oluşturur.

### 001_coklu_rol_ve_moduller.sql
Mevcut altı tabloluk veritabanını yeni şemaya yükseltir.

### admin_olustur.py
Yetkili sistem operatörünün güvenli admin hesabı
oluşturmasını sağlar.

## 9. Kurulum ve yükseltme

1. Boş PostgreSQL veritabanında [şema ekini](ekler/01-sema-ve-baslangic.md) kullanın. Alternatif olarak temel tabloları, başlangıç kayıtlarını ve 003 bölge migrasyonunu sırayla uygulayın. İki yöntemi birlikte çalıştırmayın.
2. Var olan uygulamada önce yedek alın. Altı tablodan geçiş için 001, token sürümü eksikse 002, bölge tabloları yoksa 003 geçmişini inceleyin. Her betiği yalnız gerekli sürümde çalıştırın. 003 tekrar çalıştırmaya uygun değildir.
3. Uygulama ve test şemalarında 21 tabloyu ve temel mahsul kodlarını ayrı doğrulayın. Kullanıcı kimliklerini, analiz bağlantılarını ve görsel yollarını koruyun. Hata halinde başarısız değişikliği geri alın.

tarimsal_uyarilar eski şemada vardır. Güncel hava riski servis içinde hesaplanır. Admin duyuruları bolge_uyarilari tablosuna, okuma bilgileri bolge_okumalari tablosuna gider. Şemada tablo bulunması o tablonun her akışta kullanıldığı anlamına gelmez.

## 10. Veritabanı Kabul Kriterleri

- Toplam 21 uygulama tablosu bulunmalıdır.
- Mevcut 22 mahsul kaydı korunmalıdır.
- CIFTCI, MUHENDIS ve ADMIN rolleri bulunmalıdır.
- Aynı e-posta ile ikinci hesap oluşturulamamalıdır.
- Aynı diploma numarası tekrar kullanılamamalıdır.
- Geçersiz Foreign Key değerleri reddedilmelidir.
- Negatif tarla büyüklüğü kabul edilmemelidir.
- Geçersiz nem ve pH değerleri reddedilmelidir.
- Geçersiz model skorları reddedilmelidir.
- Negatif gelir ve gider tutarları reddedilmelidir.
- Yetkisiz kullanıcı işlemleri engellenmelidir.
- Başka kullanıcıya ait tarla ve analizlere
  yetkisiz erişim engellenmelidir.
- Onaylanmamış mühendisler giriş yapamamalıdır.
- Herkese açık kayıt üzerinden admin oluşturulamamalıdır.
- Mevcut veriler güncelleme sonrasında korunmalıdır.

## 11. PDD Uygulama Kuralları

Veritabanı kodu üretilirken bu doküman temel
referans olarak kullanılmalıdır.

Yapay zekâ, tanımlanan tablo isimlerini, sütunları,
veri tiplerini, ilişkileri ve iş kurallarını
kendiliğinden değiştirmemelidir.

Yeni kurulum SQL dosyası ile migrasyon dosyası
aynı nihai veritabanı şemasını oluşturmalıdır.

Veritabanı tasarımında değişiklik yapılması
gerektiğinde önce bu doküman güncellenmelidir.
