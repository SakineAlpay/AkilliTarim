# P-15 • Bölgesel uyarılar

FG-027, FG-029 · Önce P-02, 04

## P-15.1 • Veri ve iş kuralları

ADMIN il ve geçerli ilçe veya tüm il için ilce=null seçer. seviye dusuk, orta, yuksek olabilir. Başlık 1–150, mesaj 1–1500. Bitiş Türkiye gününden önce olamaz. Güncellemede surum zorunlu ve artırılır. Silme ve okuma URL içinde sürüm taşır. Eski sürüm çakışmasında 409. Çiftçi bildirim izni ve aktif tarlanın il/ilçesine göre süresi dolmamış kayıtları görür. Aynı bölgede iki tarla tek uyarı üretmeli. Okuma kullanıcı ve sürüm bazındadır.

- `bolge_uyarilari` — id, admin_id, il, ilce, seviye, baslik, mesaj, bitis, surum, guncelleme
- `bolge_okumalari` — uyari_id, kullanici_id, surum
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-15.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/bolge-uyarilari` | ADMIN, CIFTCI |
| POST | `/api/bolge-uyarilari` | ADMIN |
| PUT | `/api/bolge-uyarilari/{no}` | ADMIN |
| DELETE | `/api/bolge-uyarilari/{no}/{surum}` | ADMIN |
| PATCH | `/api/bolge-uyarilari/{no}/{surum}/oku` | CIFTCI |

Güncelleme gövdesine surum ekle. Bölge için ilce anahtarı zorunludur, değeri null olabilir. Eski sürümde 409 döndür ve yeniden yüklet.

**Örnek kullanım.** {"il":"Malatya","ilce":"Darende","seviye":"yuksek","baslik":"Deneme","mesaj":"Test duyurusu","bitis":"2099-01-01"}

## P-15.3 • Mobil davranış

Admin listesinde etkin ve süresi geçmiş duyuruları ayır. Bölgeyi yayımdan önce onaylat. Çiftçide Yeni işareti, seviye, yer ve bitiş göster. Detay açıldığında doğru sürümü okundu yap. Silmeyi iptal edince kaydı koru.

## P-15.4 • Kabul ve teslim

**AC-15.Ü** — İlçe dışı kullanıcı duyuruyu görmez. Bir çiftçinin okuması diğerini etkilemez. Yeni sürüm tekrar okunmamış görünür.

Şu hedefleri oluştur veya güncelle. `lib/screens/admin/bolge_uyari_ekrani.dart` · `backend/routes/bolge_routes.py`

`backend/tests/test_bolge_api.py` içinde `test_yetki` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/15-bolge.md) · [Üretim sırası](README.md)
