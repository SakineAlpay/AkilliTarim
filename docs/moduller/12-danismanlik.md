# 12 · Danışmanlık

FG-019, FG-020, FG-021 · [Üretim istemi](../prompts/12-danismanlik.md)

## Kim, hangi işlemi yapar?

Çiftçi kendi analizini seçtiği onaylı mühendisle paylaşır. Sadece ilgili mühendis karar verir ve tavsiye yazar.

## Kayıtlar ve bağlantılar

danismanlik_talepleri tarafları ve durumu, uzman_tavsiyeleri yanıtı, bildirimler gelişmeleri ilişkilendirir.

[danismanlik_ekrani.dart](../../lib/screens/danismanlik/danismanlik_ekrani.dart) · [danismanlik_routes.py](../../backend/routes/danismanlik_routes.py) · [danismanlik_servisi.py](../../backend/services/danismanlik_servisi.py)

## İşlem akışı

Çiftçi talep açınca listeyi filtreyi değiştirmeden kontrol et. Mühendis kabul edip yanıtlasın. Çiftçi aynı kayıtta yanıtı görsün. Ret akışını ikinci bir kayıtla dene.

**Sınır durumu.** Başka mühendise ait talebin analizi açılmamalı. Reddedilmiş talebe yanıt gönderilememeli.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-12.1 | Yetkisiz erişim engellenir. | [test_danismanlik_servisi.py](../../backend/tests/test_danismanlik_servisi.py) → `test_erisim` |
| AC-12.2 | Yanıt işlemi doğru talebe uygulanır. | [test_danismanlik_servisi.py](../../backend/tests/test_danismanlik_servisi.py) → `test_yanit` |
| AC-12.3 | Ret nedeni çiftçinin detayında görünür. | Cihazda doğrulanacak |
| AC-12.4 | İki ayrı mühendisle aynı kaydı dene. Yalnızca seçilen mühendis paylaşılan analizi okuyabilmeli. | Elle doğrulanacak |

### AC-12.Ü • Yeniden üretim deneyi

Başka mühendis analizi açamaz. Kabul öncesinde tavsiye yazılamaz. İkinci yanıt çift kayıt üretmez. Ret nedeni ve yanıt yalnız ilgili çiftçide görünür.

**Girdi veya işlem.** {"muhendis_id":7,"baslik":"Bahçe analizi","aciklama":"Raporu değerlendirir misiniz?","analiz_id":42} • Kabul {"kabul":true}. Ret {"kabul":false,"red_nedeni":"Uzmanlık alanım dışında"}.
