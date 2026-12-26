# P-07 • Hava ve tarımsal risk

FG-013, FG-014 · Önce P-04

## P-07.1 • Veri ve iş kuralları

Çiftçinin manuel il ve ilçesini veya kendi etkin tarlasının konumunu al. Open-Meteo geocoding-api.open-meteo.com/v1/search ile Türkiye konumu bul, api.open-meteo.com/v1/forecast ile anlık ve yedi günlük veri al. Günlük minimum ≤0 °C don, 0 üstü ve ≤3 °C don riski, maksimum ≥35 °C yüksek sıcaklık, yağış ≥20 mm yoğun yağış, aksi halde olasılık ≥%70 yağış ihtimali üretir. Null ölçümü sıfır sayma.

- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-07.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/hava-durumu` | CIFTCI |
| GET | `/api/hava-durumu/tarla/{tarla_id}` | CIFTCI |

konum, anlik_hava_durumu, haftalik_tahmin ve uyarilar alanlarını modelle. Anlık bölümde zaman, sicaklik, nem, hissedilen_sicaklik, ruzgar_hizi ve hava_kodu yer alır.

**Örnek kullanım.** GET /api/hava-durumu?il=Malatya&ilce=Darende → konum, anlik_hava_durumu, haftalik_tahmin ve risk kayıtları. Günlük satırda tarih, yağış miktarı ve ihtimali bulunur.

## P-07.3 • Mobil davranış

Önce il sonra ilçe seçtir. İl değişince ilçeyi ve eski sonucu temizle. Anlık kartta sıcaklık, hissedilen, nem ve rüzgâr, altında tarihli riskler ve günlerin düşük/yüksek sıcaklıkları ile yağışı göster. Yenileme ve kayıtlı tarlaya geçiş sun.

## P-07.4 • Kabul ve teslim

**AC-07.Ü** — 0 °C ve 35 °C sınırlarını sahte sağlayıcıyla sınayarak gerçek hava değişiminden bağımsız test yaz. Servis kesintisi eski ilçeye ait değerleri yeni konumda göstermemeli.

Şu hedefleri oluştur veya güncelle. `lib/screens/hava_durumu` · `backend/services/hava_uyari_servisi.py`

`backend/tests/test_hava_durumu_api.py` içinde `test_manuel_konum_ve_don` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/07-hava_durumu.md) · [Üretim sırası](README.md)
