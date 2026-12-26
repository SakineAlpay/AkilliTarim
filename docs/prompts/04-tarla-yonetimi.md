# P-04 • Tarla yönetimi

FG-010 · Önce P-02

## P-04.1 • Veri ve iş kuralları

Kullanıcıyı oturumdan belirle. tarla_adi 1–100, il 1–50, ilce en fazla 50, alan_dekar pozitif, aciklama en fazla 1000 karakter. mahsul_id boş olabilir, doluysa etkin mahsulü doğrula. Liste ve detayda mahsul_adi ile değişmez mahsul_kodu döndür. Silmede aktifliği kapat, geçmiş analizleri koru. Yabancı kayıtta bilgi sızdırma.

- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-04.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/tarlalar` | CIFTCI |
| GET | `/api/tarlalar/{tarla_id}` | CIFTCI |
| POST | `/api/tarlalar` | CIFTCI |
| PUT | `/api/tarlalar/{tarla_id}` | CIFTCI |
| DELETE | `/api/tarlalar/{tarla_id}` | CIFTCI |
| GET | `/api/tarlalar/mahsuller` | CIFTCI |

Detayda tarla_id, tarla_adi, alan_dekar, il, ilce, mahsul_id, mahsul_adi, mahsul_kodu ve aktif alanlarını kullan. Tarlalar ve aktif mahsuller listelerini ayır.

**Örnek kullanım.** {"tarla_adi":"Bahçe","il":"Malatya","ilce":"Darende","alan_dekar":4.5,"mahsul_id":null}

## P-04.3 • Mobil davranış

Tarlalarım ekranında arama, yeni tarla, alan ve konum özeti göster. Detaydan dolu forma ve silme onayına git. Başarılı eklemede aramayı temizle. Etkin tarlaları analiz, takvim, finans, sulama ve besin seçicilerinde kullan.

## P-04.4 • Kabul ve teslim

**AC-04.Ü** — Sıfır alan reddedilir. İkinci çiftçi ilk kaydı göremez veya değiştiremez. Mahsulsüz tarla için sulama başlatılmaz.

Şu hedefleri oluştur veya güncelle. `lib/screens/tarla` · `backend/routes/tarla_routes.py`

`backend/tests/test_tarla_api.py` içinde `test_baska_kullanicinin_tarlasina_erisim` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/04-tarla-yonetimi.md) · [Üretim sırası](README.md)
