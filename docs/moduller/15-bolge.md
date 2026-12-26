# 15 · Bölgesel uyarılar

FG-027, FG-029 · [Üretim istemi](../prompts/15-bolge.md)

## Kim, hangi işlemi yapar?

Admin uyarı yayımlar, değiştirir veya siler. Çiftçi bölgesine uygun uyarıyı okur. Mühendise bu yönetim yetkisi verilmez.

## Kayıtlar ve bağlantılar

bolge_uyarilari il, ilçe, seviye, bitiş ve sürüm tutar. bolge_okumalari kullanıcı ve uyarı bazında okunan sürümü saklar.

[bolge_uyari_ekrani.dart](../../lib/screens/admin/bolge_uyari_ekrani.dart) · [bildirimler_ekrani.dart](../../lib/screens/bildirimler_ekrani.dart) · [bolge_routes.py](../../backend/routes/bolge_routes.py) · [bolge_repository.py](../../backend/repositories/bolge_repository.py) · [bolge_uyari_test.dart](../../test/bolge_uyari_test.dart)

## İşlem akışı

Bir ilçeye süreli uyarı oluştur. Aynı ilçe ve farklı ilçeden iki çiftçi ile listeyi karşılaştır. İlk kullanıcı okuduktan sonra admin metni değiştirsin.

**Sınır durumu.** Eski sürümle yapılan çakışmalı işlemde 409 yanıtı alınırsa listeyi yenile. Sunucudaki güncel metni ezme.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-15.1 | Yetkisiz rol yayına müdahale edemez. | [test_bolge_api.py](../../backend/tests/test_bolge_api.py) → `test_yetki` |
| AC-15.2 | Geçersiz uyarı reddedilir. | [test_bolge_api.py](../../backend/tests/test_bolge_api.py) → `test_gecersiz` |
| AC-15.3 | Yeni sürüm uygun çiftçiye tekrar okunmamış görünür. | Cihazda doğrulanacak |
| AC-15.4 | Süresi geçmiş veya başka ilçeye ait uyarı görünmez. Silme onayı iptal edilirse kayıt korunur. | Elle doğrulanacak |

### AC-15.Ü • Yeniden üretim deneyi

İlçe dışı kullanıcı duyuruyu görmez. Bir çiftçinin okuması diğerini etkilemez. Yeni sürüm tekrar okunmamış görünür.

**Girdi veya işlem.** {"il":"Malatya","ilce":"Darende","seviye":"yuksek","baslik":"Deneme","mesaj":"Test duyurusu","bitis":"2099-01-01"}
