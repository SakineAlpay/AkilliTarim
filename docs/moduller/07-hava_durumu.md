# 07 · Hava durumu ve tarımsal risk

FG-013, FG-014 · [Üretim istemi](../prompts/07-hava_durumu.md)

## Kim, hangi işlemi yapar?

Çiftçi il ve ilçe seçer veya kendisine ait kayıtlı tarlanın konumunu kullanır.

## Kayıtlar ve bağlantılar

Konum tarlalar kaydından veya formdan gelir. Hava verisi ve risk değerlendirmesi ayrı servislerde işlenir.

[hava_durumu_ekrani.dart](../../lib/screens/hava_durumu/hava_durumu_ekrani.dart) · [hava_durumu_routes.py](../../backend/routes/hava_durumu_routes.py) · [hava_uyari_servisi.py](../../backend/services/hava_uyari_servisi.py)

## İşlem akışı

İl değiştiğinde önceki ilçeyi temizle. Seçilen konumun sıcaklığı ile don, sıcaklık ve yağış uyarılarını aynı konum için karşılaştır.

**Sınır durumu.** Servis kesildiğinde sıcaklık yerine hata göster. Önceki konumun tahminini yeni konuma taşıma.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-07.1 | Manuel konumda don verisi uyarı üretir. | [test_hava_durumu_api.py](../../backend/tests/test_hava_durumu_api.py) → `test_manuel_konum_ve_don` |
| AC-07.2 | Hava sağlayıcısı hatası başarılı sonuç gibi dönmez. | [test_hava_durumu_api.py](../../backend/tests/test_hava_durumu_api.py) → `test_servis_hatasi` |
| AC-07.3 | İki il arasında geçiş yapınca başlık ve ilçeler birlikte değişir. | Cihazda doğrulanacak |
| AC-07.4 | Başka çiftçinin tarlasının konumu ve hava bilgisi gösterilmez. | Elle doğrulanacak |

### AC-07.Ü • Yeniden üretim deneyi

0 °C ve 35 °C sınırlarını sahte sağlayıcıyla sınayarak gerçek hava değişiminden bağımsız test yaz. Servis kesintisi eski ilçeye ait değerleri yeni konumda göstermemeli.

**Girdi veya işlem.** GET /api/hava-durumu?il=Malatya&ilce=Darende → konum, anlik_hava_durumu, haftalik_tahmin ve risk kayıtları. Günlük satırda tarih, yağış miktarı ve ihtimali bulunur.
