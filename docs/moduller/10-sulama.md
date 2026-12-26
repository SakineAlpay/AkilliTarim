# 10 · Akıllı sulama

FG-017 · [Üretim istemi](../prompts/10-sulama.md)

## Kim, hangi işlemi yapar?

Çiftçi aktif ve mahsul atanmış bir tarla seçer. Öneri kullanıcı girdileri ve hava koşullarına bağlıdır.

## Kayıtlar ve bağlantılar

sulama_planlari kaydı tarlayla ilişkilidir. Alan dekar, etkin kök derinliği cm, nem hacimsel yüzde, izinli tüketim oranı 0 ile 1 arasındadır. Başlangıç oranı değiştirilebilir.

[sulama_ekrani.dart](../../lib/screens/sulama/sulama_ekrani.dart) · [sulama_routes.py](../../backend/routes/sulama_routes.py) · [sulama_hesaplama.py](../../backend/services/sulama_hesaplama.py) · [sulama_servisi.py](../../backend/services/sulama_servisi.py) · [mahsul_referans_test.dart](../../test/mahsul_referans_test.dart)

## İşlem akışı

Kayısı tarlasında oran 0,50 ile başlamalı. Referansı bilinmeyen ürüne geçince oran temizlenmeli. Tarla kapasitesi solma noktasından büyük olmalı. Eşiğe ulaşma ile plan oluşumunu ayrı değerlendir.

**Sınır durumu.** Anlık sıcaklık 3 °C veya altında ya da günün en düşük tahmini 0 °C veya altındaysa hesap gösterilir, otomatik plan oluşturulmaz.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-10.1 | Su açığı eşiğe eşit olduğunda sulama gerekli sayılır. | [test_sulama_hesaplama.py](../../backend/tests/test_sulama_hesaplama.py) → `test_esik` |
| AC-10.2 | Soğuk koşulda hesap ile plan ayrılır. | [test_sulama_servisi.py](../../backend/tests/test_sulama_servisi.py) → `test_sogukta_sadece_hesap` |
| AC-10.3 | Tarla değiştirilince önceki oran, nem ve sonuç taşınmaz. | Cihazda doğrulanacak |
| AC-10.4 | Kapalı plan yeniden tamamlanamaz. Hava alınamazsa başarılı kayıt mesajı gösterilmez. | Elle doğrulanacak |

### AC-10.Ü • Yeniden üretim deneyi

Örnekte 1 dekar için açık ve eşik 40 mm, hacim 40.000 L. Soğukta plan oluşmamalı. Kayısıdan tanımsız ürüne geçince p boş kalmalı.

**Girdi veya işlem.** {"tarla_id":1,"toprak_nemi":20,"tarla_kapasitesi":30,"solma_noktasi":10,"kok_derinligi_cm":40,"izinli_tuketim_orani":0.5}
