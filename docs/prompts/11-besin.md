# P-11 • Toprak besinleri

FG-018 · Önce P-04

## P-11.1 • Veri ve iş kuralları

Tarla ile güncel mahsulü aynı işlemde doğrula. Genel yeterli aralıklar toplam azot %0,09–0,17, Olsen P 8–25 mg/kg, değişebilir K 140–370 mg/kg. Altı dusuk, üstü yuksek, iki sınır dahil yeterli. apple, apricot, peach, cherry, pear için ayrı WSU meyve bahçesi notu üret. P <10 düşük, 15–40 uygun, >50 yüksek. Yalnız amonyum asetat K için <120 düşük, 150–250 uygun, >300 yüksek. Araları belirsiz bırak. Bu grup için dahi azot geneldir. Değer, durum ve yorum kaydını sakla.

- `besin_degerlendirmeleri` — degerlendirme_id, kullanici_id, tarla_id, mahsul_id, azot, fosfor, potasyum, azot_durumu, fosfor_durumu, potasyum_durumu, oneri_metni, olusturma_tarihi
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-11.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| POST | `/api/besin` | CIFTCI |
| GET | `/api/besin` | CIFTCI |
| GET | `/api/besin/{no}` | CIFTCI |

Geçmişte isteğe bağlı tarla_id kullan. Sonuçta azot_durumu, fosfor_durumu, potasyum_durumu ve oneri_metni sakla. Mahsul kimliği uyuşmazsa kayıt yapma.

**Örnek kullanım.** {"tarla_id":1,"mahsul_id":2,"toplam_azot_yuzde":0.1,"olsen_p_mg_kg":10,"degisebilir_k_mg_kg":180}

## P-11.3 • Mobil davranış

Laboratuvar yöntemini birimle göster. Model girdilerinin buraya kopyalanmaması gerektiğini belirt. Sonuçta üç genel sınıf ile mahsul karşılaştırmasını ayır. Tarih ve tarla bazında geçmişe git. Eski yorumu yeni eşiklerle sessizce değiştirme.

## P-11.4 • Kabul ve teslim

**AC-11.Ü** — P 10 genel sınıfta yeterli, kayısı karşılaştırmasında ara bölgede olmalı. Bilinmeyen üründe yalnız genel sonuç göster. Yerel gübre dozu türetme.

Şu hedefleri oluştur veya güncelle. `lib/screens/besin` · `backend/services/besin_hesaplama.py`

`backend/tests/test_bahce.py` içinde `test_bahce` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/11-besin.md) · [Üretim sırası](README.md)
