# P-13 • Yönetici ve mühendis başvuruları

FG-005, FG-024, FG-025 · Önce P-02

## P-13.1 • Veri ve iş kuralları

Yalnız ADMIN. Kullanıcı listesinde rol, aktif ve arama, başvurularda onay_durumu filtreleri sun. Durum değişikliğinde yalnız aktif boolean al. Kendi hesabını pasifleştirmeyi engelle. Aktiften pasife geçişte token_surumu artır. Bekleyen başvuruda onay veya 5–500 karakter red_nedeni ile ret uygula. Tekrarlanan kararı engelle.

- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `roller` — rol_id, rol_kodu, rol_adi, aciklama
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni

## P-13.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/admin/muhendis-basvurulari` | ADMIN |
| PATCH | `/api/admin/muhendis-basvurulari/{muhendis_id}/onayla` | ADMIN |
| PATCH | `/api/admin/muhendis-basvurulari/{muhendis_id}/reddet` | ADMIN |
| GET | `/api/admin/kullanicilar` | ADMIN |
| PATCH | `/api/admin/kullanicilar/{kullanici_id}/durum` | ADMIN |

Başvuru filtresi onay_durumu. Kullanıcı listesinde aktif, rol ve arama kullan. Kişisel bilgi içeren yanıtları hata günlüğüne dökme.

**Örnek kullanım.** {"aktif":false} • Ret {"red_nedeni":"Diploma bilgisi doğrulanamadı."}

## P-13.3 • Mobil davranış

İki ayrı listede ad, rol, durum ve arama sun. Başvuruda uzmanlık ve diploma numarasını incelet. Pasifleştirmeden önce adla onay sor. Karar sonrası listeleri ve özetleri güncelle. Şifre veya hash gösterme.

## P-13.4 • Kabul ve teslim

**AC-13.Ü** — Kendi hesabını kapatamaz. Yeniden etkinleştirilen kullanıcının eski tokenı geçersiz kalır. Onaylı mühendis yeni girişle erişir.

Şu hedefleri oluştur veya güncelle. `lib/screens/admin/kullanici_yonetimi_ekrani.dart` · `lib/screens/admin/muhendis_basvurulari_ekrani.dart` · `backend/routes/admin_routes.py`

`backend/tests/test_admin_api.py` içinde `test_eski_token_gecersiz_kalmali` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/13-admin.md) · [Üretim sırası](README.md)
