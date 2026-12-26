# Analiz Yönetimi Modülü

## Amaç

Toprak analizi ve mahsul değerlendirme sonuçlarının kullanıcı
hesabıyla ve isteğe bağlı olarak kayıtlı tarlalarla ilişkilendirilmesi.

## Kullanıcı Rolü

- Çiftçi (CIFTCI)

## Fonksiyonel Gereksinimler

- Toprak analizi gerçekleştirme
- Mahsul önerilerini kaydetme
- Seçilen mahsulün uygunluğunu değerlendirme
- Alternatif mahsulleri kaydetme
- Kayıtlı tarlalardan seçim yapma
- Analiz geçmişini listeleme
- Analiz detaylarını görüntüleme
- Tarlaya göre analiz geçmişini filtreleme

## Veritabanı Tabloları

- toprak_analizleri
- mahsul_onerileri
- mahsul_degerlendirmeleri
- kullanicilar
- tarlalar
- mahsuller

Mevcut veritabanı şeması korunacaktır.

## Analiz Girdileri

- Azot (N)
- Fosfor (P)
- Potasyum (K)
- Sıcaklık
- Nem
- pH
- Yağış
- Tarla seçimi (isteğe bağlı)

## Analiz Çıktıları

- Kullanılan algoritma
- Önerilen mahsuller
- Model skorları
- Seçilen mahsulün değerlendirme sonucu
- Analiz tarihi

## İş Kuralları

- Mevcut eğitilmiş Random Forest modeli kullanılmalıdır.
- Kullanıcı tarla seçmeden de analiz yapabilmelidir.
- Seçilen tarla kullanıcıya ait ve aktif olmalıdır.
- Başarılı analizler kullanıcının hesabına kaydedilmelidir.
- Analiz ve sonuç kayıtları aynı transaction içinde oluşturulmalıdır.
- Kullanıcı yalnızca kendi analizlerine erişebilmelidir.
- Pasif tarlalara ait geçmiş analizler korunmalıdır.
- Model skorları kesin yetişme garantisi olarak sunulmamalıdır.

## API Adresleri

- POST /api/analizler/toprak
- POST /api/analizler/mahsul-kontrolu
- GET /api/analizler
- GET /api/analizler/{id}
- GET /api/analizler?tarla_id={id}

## Güvenlik

- JWT kimlik doğrulaması kullanılmalıdır.
- Çiftçi rolü doğrulanmalıdır.
- Tarla ve analiz sahipliği backend tarafında kontrol edilmelidir.
- Kullanıcı kimliği token üzerinden alınmalıdır.

## Test Senaryoları

- Başarılı toprak analizi kaydı
- Başarılı mahsul değerlendirme kaydı
- Tarla seçmeden analiz
- Tarlaya bağlı analiz
- Başka kullanıcının tarlasına erişimin engellenmesi
- Analiz geçmişinin listelenmesi
- Analiz detayının görüntülenmesi
- Yetkisiz erişimin engellenmesi
- Hatalı verilerin kaydedilmemesi
- Transaction bütünlüğünün korunması

## Üretim bağlantısı

FG-008, FG-009, FG-011 · [P-05](../prompts/05-analiz-yonetimi.md) · [test_analiz_api.py](../../backend/tests/test_analiz_api.py)

### AC-05.Ü • Yeniden üretim deneyi

pH 14 kabul edilir, 14,1 reddedilir. Katalogdaki model dışı kayısı tahmin seçeneği olamaz. Başka kullanıcı analiz detayını göremez.

**Girdi veya işlem.** {"N":90,"P":42,"K":43,"temperature":20.88,"humidity":82,"ph":6.5,"rainfall":202.9} • Uygunluk için secilen_mahsul="rice" ekle. Tahmin yanıtında algoritma, tahmin, oneriler[{mahsul,skor}], girilen_veriler ve kayıtlı istekte analiz_id ile tarla_id olsun.
