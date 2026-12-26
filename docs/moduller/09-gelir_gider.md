# 09 · Gelir ve gider

FG-016 · [Üretim istemi](../prompts/09-gelir_gider.md)

## Kim, hangi işlemi yapar?

Çiftçi kendi finans hareketlerini tarla, kategori ve zaman bağlamında izler.

## Kayıtlar ve bağlantılar

gelir_gider kaydında işlem türü, pozitif tutar, kategori, tarih ve tarla bilgisi değerlendirilir. Net kazanç gelirden gider çıkarılarak hesaplanır.

[gelir_gider_ekrani.dart](../../lib/screens/gelir_gider/gelir_gider_ekrani.dart) · [islem_formu.dart](../../lib/screens/gelir_gider/islem_formu.dart) · [gelir_gider_routes.py](../../backend/routes/gelir_gider_routes.py)

## İşlem akışı

100 TL gelir ve 35 TL gider gir. Net 65 TL olmalı. Gideri 40 TL yapınca özet ve grafikte net 60 TL olmalı.

**Sınır durumu.** Sıfır veya negatif tutarı reddet. Filtre boş sonuç verdiğinde önceki toplamı gösterme.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-09.1 | Filtre ile özet aynı kayıt kümesine dayanır. | [test_gelir_gider_servisi.py](../../backend/tests/test_gelir_gider_servisi.py) → `test_filtre_ozet` |
| AC-09.2 | İzinsiz kayıt erişimi reddedilir. | [test_gelir_gider_api.py](../../backend/tests/test_gelir_gider_api.py) → `test_erisim_yok` |
| AC-09.3 | Gider silinince net tutar tekrar 100 TL olur. | Cihazda doğrulanacak |
| AC-09.4 | Kategori ve tarih filtrelerini birlikte değiştirip sonra temizle. Liste ve toplam aynı kapsamı göstermeli. | Elle doğrulanacak |

### AC-09.Ü • Yeniden üretim deneyi

100 TL gelir ve 35 TL gider 65 TL net verir. Gideri 40 yapınca 60, silince 100 olmalı. Boş filtre toplamı sıfırlar.

**Girdi veya işlem.** {"islem_turu":"gider","kategori":"tohum","tutar":35.00,"islem_tarihi":"2026-12-26","aciklama":"Deneme"}
