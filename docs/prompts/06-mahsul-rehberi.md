# P-06 • Mahsul rehberi ve yayın onayı

FG-012, FG-022, FG-026 · Önce P-02, 04

## P-06.1 • Veri ve iş kuralları

Çiftçi yalnız yayinda, mühendis kendi veya yayinda, admin tum veya yayinda kapsamını kullanır. durum ve arama filtreleri uygula. Mühendis kendi taslağını oluşturur, bekleyen içerik kilitlenir. Yönetici onaylar veya gerekçeyle reddeder. Onaylı içerik değişirse taslağa dönsün. Taslak ve reddedilen kayıtlar sahibi tarafından silinebilsin. Başlık en fazla 150, içerik alanları en fazla 10000 karakter. Zorunlu alanlar örnektedir. İsteğe bağlı gubreleme_bilgisi, hastalik_ve_zararlilar ve genel_aciklama destekle.

- `mahsul_rehberleri` — rehber_id, mahsul_id, muhendis_id, baslik, ekim_bilgisi, hasat_bilgisi, sulama_bilgisi, toprak_gereksinimi, gubreleme_bilgisi, hastalik_ve_zararlilar, genel_aciklama, kaynaklar, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni, olusturma_tarihi, guncelleme_tarihi
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-06.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/rehberler/mahsuller` | CIFTCI, MUHENDIS, ADMIN |
| GET | `/api/rehberler` | CIFTCI, MUHENDIS, ADMIN |
| GET | `/api/rehberler/{rehber_id}` | CIFTCI, MUHENDIS, ADMIN |
| POST | `/api/rehberler` | MUHENDIS |
| PUT | `/api/rehberler/{rehber_id}` | MUHENDIS |
| DELETE | `/api/rehberler/{rehber_id}` | MUHENDIS |
| PATCH | `/api/rehberler/{rehber_id}/onaya-gonder` | MUHENDIS |
| PATCH | `/api/rehberler/{rehber_id}/onayla` | ADMIN |
| PATCH | `/api/rehberler/{rehber_id}/reddet` | ADMIN |

Liste için kapsam, durum, arama kullan. Durumlar taslak, bekliyor, onaylandi, reddedildi. Rette red_nedeni kaydet. Kapsam dışı sonuçları istemciye gönderme.

**Örnek kullanım.** {"mahsul_id":1,"baslik":"Deneme rehberi","ekim_bilgisi":"Ekim","hasat_bilgisi":"Hasat","sulama_bilgisi":"Sulama","toprak_gereksinimi":"Toprak","kaynaklar":"Test kaynağı"}

## P-06.3 • Mobil davranış

Listeyi arama ve durum filtreleriyle aç. Detayda mahsul fotoğrafı, başlık, ekim, hasat, sulama, toprak ve kaynaklar yer alsın. Mühendis düzenleme ve onaya gönderme, admin onay ve ret butonlarını görsün. Ret gerekçesini içerik sahibine göster.

## P-06.4 • Kabul ve teslim

**AC-06.Ü** — Çiftçi taslağı göremez. Onay sonrası görür. Bekleyen kaydı mühendis değiştiremez. Onaylı içerik değiştiğinde tekrar onay beklenir.

Şu hedefleri oluştur veya güncelle. `lib/screens/rehber` · `backend/routes/rehber_routes.py`

`backend/tests/test_rehber_api.py` içinde `test_ciftci_rehber_olusturamaz` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/06-mahsul-rehberi.md) · [Üretim sırası](README.md)
