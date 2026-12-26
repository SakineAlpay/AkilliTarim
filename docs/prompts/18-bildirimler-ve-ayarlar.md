# P-18 • Bildirimler ve tercihler

FG-006, FG-027, FG-028, FG-029 · Önce P-03, 08, 10, 12, 15

## P-18.1 • Veri ve iş kuralları

Önce profil bildirim_izni değerini oku. Kapalıysa özel kaynakları çekme. Çiftçi ve mühendis için danışmanlık bildirimlerini yükle. Yalnız çiftçide ayrıca bölge, takvim ve sulamayı birbirinden bağımsız getir. Danışmanlıkta bildirim_id, bölgesel uyarıda id ve surum ile okuma kaydet. Görev tamamlamayı bildirim okumayla karıştırma.

- `bildirimler` — bildirim_id, kullanici_id, baslik, mesaj, bildirim_turu, okundu, olusturma_tarihi, okunma_tarihi
- `bolge_okumalari` — uyari_id, kullanici_id, surum
- `tarim_takvimi` — etkinlik_id, kullanici_id, tarla_id, baslik, etkinlik_turu, aciklama, baslangic_tarihi, bitis_tarihi, tamamlandi, hatirlatma_aktif, hatirlatma_zamani, olusturma_tarihi, guncelleme_tarihi
- `sulama_planlari` — plan_id, kullanici_id, tarla_id, mahsul_id, toprak_nemi, sicaklik, beklenen_yagis, sulama_gerekli, onerilen_su_litre, planlanan_tarih, oneri_metni, durum, olusturma_tarihi, guncelleme_tarihi
- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu

## P-18.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/profil` | Oturum |
| PATCH | `/api/profil` | Oturum |
| GET | `/api/danismanlik/bildirimler` | CIFTCI, MUHENDIS |
| PATCH | `/api/danismanlik/bildirimler/{no}/oku` | CIFTCI, MUHENDIS |
| GET | `/api/bolge-uyarilari` | ADMIN, CIFTCI |
| PATCH | `/api/bolge-uyarilari/{no}/{surum}/oku` | CIFTCI |

Danışmanlık ve bölge bildirimlerini ayrı kimliklerle güncelle. Uygulama tercihi ile işletim sistemi iznini birbirine bağlama.

**Örnek kullanım.** PATCH /api/profil {"bildirim_izni":true} ardından GET /api/danismanlik/bildirimler. Bu kapsam uygulama içi bildirimdir. İşletim sistemi push servisi gerekmez.

## P-18.3 • Mobil davranış

Profilde izin anahtarı ve değişiklik kaydet düğmesi olsun. Kapalı izin, bağlantı sorunu ve boş liste görünümlerini ayır. Yeni satırları metinle ayırt et. Danışmanlık satırını ilgili ekrana, uyarıyı detaya, görevi takvime bağla. Başarılı okuma sonrası geri dönüşte listeyi yenile. Admin için duyuru yönetimi P-15 kapsamındadır.

## P-18.4 • Kabul ve teslim

**AC-18.Ü** — Bir sağlayıcı arızalandığında diğer sonuçlar kalır. İzin hesap bazında korunur. Başka kullanıcının bildirimi okundu yapılamaz.

Şu hedefleri oluştur veya güncelle. `lib/screens/bildirimler_ekrani.dart` · `lib/screens/profil/bildirim_ayarlari_ekrani.dart`

`backend/tests/test_danismanlik_api.py` içinde `test_bildirim_yetki` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/18-bildirimler-ve-ayarlar.md) · [Üretim sırası](README.md)
