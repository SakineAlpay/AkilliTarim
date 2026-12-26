# P-09 • Gelir ve gider

FG-016 · Önce P-04

## P-09.1 • Veri ve iş kuralları

Para için Decimal kullan, geçersiz veya pozitif olmayan tutarı reddet. Gelir kategorileri mahsul_satisi, devlet_destegi, diger_gelir. Gider kategorileri tohum, gubre, ilac, sulama, yakit, iscilik, ekipman, diger_gider. Filtreler yil, ay, tarla_id. Seçili kategoriyi yalnız uygun türe bağla. Finans kaydının sahibi JWT kullanıcısıdır.

- `gelir_gider` — kayit_id, kullanici_id, tarla_id, islem_turu, kategori, tutar, aciklama, islem_tarihi, olusturma_tarihi, guncelleme_tarihi
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-09.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/gelir-gider` | CIFTCI |
| POST | `/api/gelir-gider` | CIFTCI |
| GET | `/api/gelir-gider/{kayit_id}` | CIFTCI |
| PATCH | `/api/gelir-gider/{kayit_id}` | CIFTCI |
| DELETE | `/api/gelir-gider/{kayit_id}` | CIFTCI |

Kayıt kimliği kayit_id. Tarih YYYY-MM-DD. Virgül ondalık olabilir, binlik ayırıcı kabul etme. Kategori dağılımını gelir ve gider toplamlarından ayrı tut.

**Örnek kullanım.** {"islem_turu":"gider","kategori":"tohum","tutar":35.00,"islem_tarihi":"2026-12-26","aciklama":"Deneme"}

## P-09.3 • Mobil davranış

Üstte toplam gelir, gider, net, altında kategori dağılımı ve hareket listesi olsun. Formda tür değişince uyumsuz kategoriyi temizle. Tarih ve tarla filtrelerinde özetleri aynı kayıt kümesinden üret. Düzenleme ve onaylı silme sonrası grafik de yenilensin.

## P-09.4 • Kabul ve teslim

**AC-09.Ü** — 100 TL gelir ve 35 TL gider 65 TL net verir. Gideri 40 yapınca 60, silince 100 olmalı. Boş filtre toplamı sıfırlar.

Şu hedefleri oluştur veya güncelle. `lib/screens/gelir_gider` · `backend/services/gelir_gider_servisi.py`

`backend/tests/test_gelir_gider_servisi.py` içinde `test_filtre_ozet` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/09-gelir_gider.md) · [Üretim sırası](README.md)
