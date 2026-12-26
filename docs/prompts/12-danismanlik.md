# P-12 • Danışmanlık ve analiz paylaşımı

FG-019, FG-020, FG-021 · Önce P-02, 05

## P-12.1 • Veri ve iş kuralları

Çiftçi etkin ve onaylı mühendis seçsin, varsa yalnız kendi analizini ilişkilendirsin. Başlık 1–150, açıklama zorunlu. İlk durum bekliyor. Çiftçi beklerken iptal_edildi yapabilir. Atanan mühendis bekleyeni kabul_edildi veya reddedildi yapabilir. Karar gövdesi kabul boolean, yalnız rette red_nedeni zorunlu. Paylaşılmış analiz yalnız ilgili mühendis tarafından kabul_edildi veya tamamlandi durumunda okunur. Tavsiye için baslik ve tavsiye_metni al. Tek işlemde yanıtı kaydet, tamamlandi yap ve ilgili bildirimi yaz.

- `danismanlik_talepleri` — talep_id, ciftci_id, muhendis_id, analiz_id, baslik, aciklama, durum, red_nedeni, olusturma_tarihi, guncelleme_tarihi
- `uzman_tavsiyeleri` — tavsiye_id, talep_id, muhendis_id, baslik, tavsiye_metni, olusturma_tarihi, guncelleme_tarihi
- `bildirimler` — bildirim_id, kullanici_id, baslik, mesaj, bildirim_turu, okundu, olusturma_tarihi, okunma_tarihi

## P-12.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/danismanlik/muhendisler` | CIFTCI |
| POST | `/api/danismanlik` | CIFTCI |
| GET | `/api/danismanlik` | CIFTCI, MUHENDIS |
| GET | `/api/danismanlik/{no}` | CIFTCI, MUHENDIS |
| GET | `/api/danismanlik/{no}/analiz` | MUHENDIS |
| PATCH | `/api/danismanlik/{no}/karar` | MUHENDIS |
| PATCH | `/api/danismanlik/{no}/iptal` | CIFTCI |
| POST | `/api/danismanlik/{no}/tavsiye` | MUHENDIS |

İstek durumları bekliyor, kabul_edildi, reddedildi, iptal_edildi, tamamlandi. Tavsiye gövdesi {"baslik":"Yanıt","tavsiye_metni":"Analiz incelendi."}. Okuma çağrısına kullanıcı kimliğini istemciden alma.

**Örnek kullanım.** {"muhendis_id":7,"baslik":"Bahçe analizi","aciklama":"Raporu değerlendirir misiniz?","analiz_id":42} • Kabul {"kabul":true}. Ret {"kabul":false,"red_nedeni":"Uzmanlık alanım dışında"}.

## P-12.3 • Mobil davranış

Çiftçide yeni talep, mühendis seçimi, analiz seçimi, durum filtreleri ve detay oluştur. Mühendiste gelen, kabul edilen ve tamamlanan işlere geçiş, ret gerekçesi, analiz detayları ve tavsiye formu sun. Kayıt sonrası filtreyi elle değiştirme zorunluluğu olmasın.

## P-12.4 • Kabul ve teslim

**AC-12.Ü** — Başka mühendis analizi açamaz. Kabul öncesinde tavsiye yazılamaz. İkinci yanıt çift kayıt üretmez. Ret nedeni ve yanıt yalnız ilgili çiftçide görünür.

Şu hedefleri oluştur veya güncelle. `lib/screens/danismanlik` · `backend/services/danismanlik_servisi.py`

`backend/tests/test_danismanlik_servisi.py` içinde `test_yanit` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/12-danismanlik.md) · [Üretim sırası](README.md)
