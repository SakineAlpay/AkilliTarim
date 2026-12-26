# P-10 • Akıllı sulama

FG-017 · Önce P-04, 07

## P-10.1 • Veri ve iş kuralları

Etkin, mahsullü ve kullanıcıya ait tarlanın alanı ve konumunu sunucudan al. Hacimsel nemler 0–100, kapasite solma noktasından büyük, kök cm pozitif, p (0,1] olmalı. Açık mm = max(0,(kapasite−nem)×kök/10). Eşik mm = (kapasite−solma)×kök×p/10. Açık ≥ eşik ise net litre = açık×dekar×1000, aksi halde 0. Yağışı bilgi olarak göster. Anlık ≤3 °C veya günlük minimum ≤0 °C ise hesapla, plan_id null ve durum sicaklik_uyarisi ver. Plan üretirken tarlanın güncelliğini doğrula. Kapatma durumları tamamlandi ve iptal_edildi.

- `sulama_planlari` — plan_id, kullanici_id, tarla_id, mahsul_id, toprak_nemi, sicaklik, beklenen_yagis, sulama_gerekli, onerilen_su_litre, planlanan_tarih, oneri_metni, durum, olusturma_tarihi, guncelleme_tarihi
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-10.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/sulama` | CIFTCI |
| POST | `/api/sulama` | CIFTCI |
| PATCH | `/api/sulama/{plan_id}/durum` | CIFTCI |

Ölçüm iki saatten eski veya 15 dakikadan fazla gelecekteyse ya da bugünün yağışı doğrulanamıyorsa 503 ile plan oluşturmayı durdur. Gerek yoksa 200 ve plan_id null. Oluşturulan plan için 201. PATCH durum değerleri tamamlandi ve iptal_edildi.

**Örnek kullanım.** {"tarla_id":1,"toprak_nemi":20,"tarla_kapasitesi":30,"solma_noktasi":10,"kok_derinligi_cm":40,"izinli_tuketim_orani":0.5}

## P-10.3 • Mobil davranış

Tarla seçildiğinde eski formu temizle. Düzenlenebilir p başlangıcı apple, apricot, peach, pear, cherry, orange, lentil, chickpea için 0,50. coffee 0,40, cotton 0,65, mungbean ve kidneybeans 0,45. Diğerlerinde boş bırak. Bu değerlerin FAO 56 Tablo 22 ve yaklaşık 5 mm/gün varsayımına dayandığını göster. Ölçüm, hesap, durum ve geçmişi ayrı sun.

## P-10.4 • Kabul ve teslim

**AC-10.Ü** — Örnekte 1 dekar için açık ve eşik 40 mm, hacim 40.000 L. Soğukta plan oluşmamalı. Kayısıdan tanımsız ürüne geçince p boş kalmalı.

Şu hedefleri oluştur veya güncelle. `lib/screens/sulama` · `backend/services/sulama_hesaplama.py`

`backend/tests/test_sulama_hesaplama.py` içinde `test_esik` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/10-sulama.md) · [Üretim sırası](README.md)
