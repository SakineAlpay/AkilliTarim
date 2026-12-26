# 08 · Tarım takvimi

FG-015 · [Üretim istemi](../prompts/08-takvim.md)

## Kim, hangi işlemi yapar?

Çiftçi kendi etkinliğini ekler, düzenler, tamamlar ve siler.

## Kayıtlar ve bağlantılar

tarim_takvimi kaydı kullanıcıya, seçilmişse tarlaya bağlıdır. Başlangıç, bitiş, hatırlatma ve tamamlanma ayrı alanlardır.

[takvim_ekrani.dart](../../lib/screens/takvim/takvim_ekrani.dart) · [takvim_routes.py](../../backend/routes/takvim_routes.py) · [takvim_servisi.py](../../backend/services/takvim_servisi.py)

## İşlem akışı

Aynı tarlaya ekim ve sulama etkinliği ekle. Birini tamamla. Gün görünümüne dönüp yalnızca ilgili etkinliğin durumunun değiştiğini doğrula.

**Sınır durumu.** Bitiş başlangıçtan önceyse formdaki diğer alanlar kaybolmadan tarih hatası görünmeli.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-08.1 | Geçersiz tarihler kabul edilmez. | [test_takvim_servisi.py](../../backend/tests/test_takvim_servisi.py) → `test_tarih` |
| AC-08.2 | İstemci kayıt sahibini değiştiremez. | [test_takvim_api.py](../../backend/tests/test_takvim_api.py) → `test_sahip_degistirilemez` |
| AC-08.3 | Tamamlanan iş yeniden açılışta tamamlanmış görünür. | Cihazda doğrulanacak |
| AC-08.4 | Silinen etkinlik takvimde ve ilgili görev listesinde kalmaz. | Elle doğrulanacak |

### AC-08.Ü • Yeniden üretim deneyi

Bir işi tamamlamak aynı günün başka işini değiştirmez. Ters tarih aralığı 400 verir. Farklı çiftçi düzenleyemez.

**Girdi veya işlem.** {"baslik":"Bahçe sulama","etkinlik_turu":"sulama","baslangic_tarihi":"2027-01-02","bitis_tarihi":"2027-01-03","hatirlatma_aktif":false}
