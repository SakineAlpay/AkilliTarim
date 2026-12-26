# 11 · Toprak besinleri

FG-018 · [Üretim istemi](../prompts/11-besin.md)

## Kim, hangi işlemi yapar?

Çiftçi seçili tarlasının güncel mahsulüne ait laboratuvar ölçümlerini kaydeder.

## Kayıtlar ve bağlantılar

besin_degerlendirmeleri genel N, P, K sınıflarını ve öneri metnini saklar. Bahçe karşılaştırması kayıt anında öneri metnine eklenir. Eski kayıtlar yeniden hesaplanmaz.

[besin_ekrani.dart](../../lib/screens/besin/besin_ekrani.dart) · [besin_routes.py](../../backend/routes/besin_routes.py) · [besin_hesaplama.py](../../backend/services/besin_hesaplama.py) · [besin_repository.py](../../backend/repositories/besin_repository.py)

## İşlem akışı

Toplam azotu yüzde, Olsen fosforunu ve değişebilir potasyumu mg/kg olarak al. Genel sınıfları ayrı göster. Elma, kayısı, şeftali, kiraz ve armut için ek karşılaştırmada K yönteminin amonyum asetat olması koşulunu belirt.

**Sınır durumu.** FG-018 kısmen karşılanıyor. Her ürün için ayrı NPK eşikleri yok. Genel azot sonucunu ürüne özgü öneri gibi sunma.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-11.1 | Olsen P 10 mg/kg olduğunda bahçe değerlendirmesi ara bölgededir. | [test_bahce.py](../../backend/tests/test_bahce.py) → `test_bahce` |
| AC-11.2 | Tanımsız mahsulde genel yorum korunur. | [test_bahce.py](../../backend/tests/test_bahce.py) → `test_yeni_urun` |
| AC-11.3 | Kayısı sonucunda genel değerlendirme ve bahçe notu ayrı görünür. | Cihazda doğrulanacak |
| AC-11.4 | Eski bir kayıt açıldığında yeni kayıt gibi bahçe karşılaştırması eklenmez. | Elle doğrulanacak |

### AC-11.Ü • Yeniden üretim deneyi

P 10 genel sınıfta yeterli, kayısı karşılaştırmasında ara bölgede olmalı. Bilinmeyen üründe yalnız genel sonuç göster. Yerel gübre dozu türetme.

**Girdi veya işlem.** {"tarla_id":1,"mahsul_id":2,"toplam_azot_yuzde":0.1,"olsen_p_mg_kg":10,"degisebilir_k_mg_kg":180}
