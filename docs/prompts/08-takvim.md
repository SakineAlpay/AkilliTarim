# P-08 • Tarım takvimi

FG-015 · Önce P-04

## P-08.1 • Veri ve iş kuralları

Çiftçinin tarih aralığını baslangic ve bitis parametreleriyle filtrele. Yalnız kendi tarlasını bağla. Etkinlik türleri ekim, sulama, gubreleme, ilaclama, hasat, bakim ve diger. Bitiş başlangıçtan önce olamaz. Hatırlatma kapalıysa zamanı temizle. Tamamlanma için ayrı PATCH gövdesinde yalnız tamamlandi adlı boolean al.

- `tarim_takvimi` — etkinlik_id, kullanici_id, tarla_id, baslik, etkinlik_turu, aciklama, baslangic_tarihi, bitis_tarihi, tamamlandi, hatirlatma_aktif, hatirlatma_zamani, olusturma_tarihi, guncelleme_tarihi
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-08.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/takvim` | CIFTCI |
| POST | `/api/takvim` | CIFTCI |
| GET | `/api/takvim/{etkinlik_id}` | CIFTCI |
| PATCH | `/api/takvim/{etkinlik_id}` | CIFTCI |
| PATCH | `/api/takvim/{etkinlik_id}/durum` | CIFTCI |
| DELETE | `/api/takvim/{etkinlik_id}` | CIFTCI |

Etkinlikte tarla_id, aciklama ve hatirlatma_zamani isteğe bağlıdır. Hatırlatma kapalıyken zaman gönderme. Durum örneği {"tamamlandi":true}.

**Örnek kullanım.** {"baslik":"Bahçe sulama","etkinlik_turu":"sulama","baslangic_tarihi":"2027-01-02","bitis_tarihi":"2027-01-03","hatirlatma_aktif":false}

## P-08.3 • Mobil davranış

Ay ve gün seçimi, seçili günün işleri, tamamlanma işareti ve ekleme düğmesi göster. Satıra dokununca tarihi, türü, tarlayı, açıklamayı ve hatırlatmayı düzenlet. Silmede onay iste. Değişiklikte seçili gün ile bildirim görevlerini yenile.

## P-08.4 • Kabul ve teslim

**AC-08.Ü** — Bir işi tamamlamak aynı günün başka işini değiştirmez. Ters tarih aralığı 400 verir. Farklı çiftçi düzenleyemez.

Şu hedefleri oluştur veya güncelle. `lib/screens/takvim` · `backend/services/takvim_servisi.py`

`backend/tests/test_takvim_servisi.py` içinde `test_tarih` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/08-takvim.md) · [Üretim sırası](README.md)
