# 14 · Mahsul kataloğu ve fotoğraf

FG-026 · [Üretim istemi](../prompts/14-katalog.md)

## Kim, hangi işlemi yapar?

Admin ekleme ve düzenleme yapar. Rehber onay süreci P-06 kapsamındadır. Katalogda silme işlemi tanımlı değildir.

## Kayıtlar ve bağlantılar

mahsuller kimliği ve kodu sabittir. gorsel_yolu yerleşik bir dosya veya sunucudaki görsel yoludur. model_destegi eğitim sınıflarından hesaplanır.

[katalog_ekrani.dart](../../lib/screens/admin/katalog_ekrani.dart) · [katalog.py](../../backend/routes/katalog.py) · [mahsul_fotografi.dart](../../lib/widgets/mahsul_fotografi.dart) · [katalog_test.dart](../../test/katalog_test.dart)

## İşlem akışı

Test hesabıyla benzersiz bir ürün ekle. Ürün model dışı filtresinde görünmeli. Galeriden JPEG yükle. Düzenleme sonrasında listeyi yenile ve açıklamayı fotoğraf seçmeden güncelle.

**Sınır durumu.** En fazla 5 MB ve 16 megapiksel JPEG, PNG veya WebP kabul edilir. Geçersiz görselde önceki kayıt korunmalı. Kamera iptali otomatik kayıt oluşturmamalı.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-14.1 | Mükerrer kod çakışma üretir. | [test_katalog.py](../../backend/tests/test_katalog.py) → `test_cakisma` |
| AC-14.2 | Bozuk görsel ve doğrudan dosya yolu reddedilir. | [test_katalog.py](../../backend/tests/test_katalog.py) → `test_fotograf` |
| AC-14.3 | Galeriden ve kameradan kaydı ayrı ayrı dene. Uygulamayı yeniden açınca yeni fotoğraf görünür. | Cihazda doğrulanacak |
| AC-14.4 | Katalog bir ürün büyürken model sınıfları aynı kalır. Sunucu yeniden yayımlandığında görsel erişimi ayrıca sınanır. | Elle doğrulanacak |

### AC-14.Ü • Yeniden üretim deneyi

Başlangıçta 22/22, ilk kayısı eklemesinde 23/22. Model dışı filtrede kayısı bulunur. JPEG açılıp kaydedilir. Bozuk görsel eski dosyayı değiştirmez.

**Girdi veya işlem.** {"mahsul_kodu":"apricot","mahsul_adi":"Kayısı","aciklama":"Örnek kayıt"} → liste anahtarı mahsuller, kayıt anahtarı mahsul, hata anahtarı mesaj.
