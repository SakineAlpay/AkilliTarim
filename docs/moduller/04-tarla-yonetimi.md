# Tarla Yönetimi Modülü

## Amaç

Çiftçilerin tarımsal arazilerini dijital ortamda yönetmelerini
ve ilerleyen aşamalarda analizlerini tarlalarıyla ilişkilendirmelerini sağlamak.

## Kullanıcı Rolü

- Çiftçi (CIFTCI)

## Fonksiyonel Gereksinimler

- Tarla ekleme
- Tarlaları listeleme
- Tarla detaylarını görüntüleme
- Tarla bilgilerini güncelleme
- Tarla silme
- Tarla adına göre arama
- Kayıtlı mahsuller arasından mahsul seçme

## Veritabanı Tabloları

- tarlalar
- kullanicilar
- mahsuller

Mevcut veritabanı şeması korunacaktır.

## Veri Alanları

- Tarla adı
- İl
- İlçe
- Alan (dekar)
- Yetiştirilen mahsul
- Açıklama
- Aktiflik durumu
- Oluşturma ve güncelleme tarihleri

## İş Kuralları

- Tarla adı 1-100 karakter olmalıdır.
- İl bilgisi zorunludur ve en fazla 50 karakter olmalıdır.
- İlçe bilgisi isteğe bağlıdır ve en fazla 50 karakter olmalıdır.
- Tarla alanı sıfırdan büyük olmalıdır.
- Tarla alanı en fazla iki ondalık basamak içermelidir.
- Mahsul seçimi isteğe bağlıdır.
- Açıklama isteğe bağlıdır ve en fazla 1000 karakter olmalıdır.
- Çiftçi yalnızca kendi tarlalarını yönetebilir.
- Tarla silme işlemi mantıksal silme yöntemiyle yapılmalıdır.
- Pasif tarlalar aktif tarla listesinde görüntülenmemelidir.

## API Adresleri

- GET /api/tarlalar
- GET /api/tarlalar/{id}
- POST /api/tarlalar
- PUT /api/tarlalar/{id}
- DELETE /api/tarlalar/{id}
- GET /api/tarlalar/mahsuller

## Mobil Ekranlar

- Tarlalarım ekranı
- Tarla ekleme ekranı
- Tarla detay ekranı
- Tarla düzenleme ekranı

## Güvenlik

- JWT kimlik doğrulaması kullanılmalıdır.
- Çiftçi rolü backend tarafında doğrulanmalıdır.
- Tarla sahipliği tüm veri işlemlerinde kontrol edilmelidir.
- Kullanıcı kimliği JWT üzerinden alınmalıdır.
- Parametreli SQL sorguları kullanılmalıdır.

## Test Senaryoları

- Başarılı tarla ekleme
- Tarla listeleme ve detay görüntüleme
- Tarla güncelleme
- Mantıksal silme
- Negatif veya sıfır alan kontrolü
- Eksik zorunlu alan kontrolü
- Geçersiz mahsul kontrolü
- Başka kullanıcının tarlasına erişimin engellenmesi
- Yetkisiz rollerin erişiminin engellenmesi
- Tokensız erişimin engellenmesi

## Üretim bağlantısı

FG-010 · [P-04](../prompts/04-tarla-yonetimi.md) · [test_tarla_api.py](../../backend/tests/test_tarla_api.py)

### AC-04.Ü • Yeniden üretim deneyi

Sıfır alan reddedilir. İkinci çiftçi ilk kaydı göremez veya değiştiremez. Mahsulsüz tarla için sulama başlatılmaz.

**Girdi veya işlem.** {"tarla_adi":"Bahçe","il":"Malatya","ilce":"Darende","alan_dekar":4.5,"mahsul_id":null}
