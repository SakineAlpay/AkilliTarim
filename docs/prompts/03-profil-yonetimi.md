# P-03 • Profil, parola ve tercihler

FG-028, FG-029 · Önce P-02

## P-03.1 • Veri ve iş kuralları

Kimliği yalnız JWT üzerinden al. Profilde ad, soyad, eposta, telefon, rol, bildirim_izni ve role özel alanları getir. Değiştirilebilir alanları sunucuda izin listesiyle sınırla. rol, aktif, onay ve başka kullanıcı kimliğini reddet. Şifre isteğinde mevcut_sifre doğrulanmalı, yeni_sifre farklı ve yeni_sifre_tekrar ile aynı olmalı. Değişimde eski oturumu geçersiz kıl.

- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `ciftciler` — kullanici_id, il, ilce
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni

## P-03.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/profil` | Oturum |
| PATCH | `/api/profil` | Oturum |
| PATCH | `/api/profil/sifre` | Oturum |

Yalnız ad, soyad, telefon, bildirim_izni ve role göre çiftçide il, ilce veya mühendiste uzmanlik_alani güncellenebilir. Şifre değişiminde yeniden_giris_gerekli değerini işle.

**Örnek kullanım.** PATCH /api/profil gövdesi {"bildirim_izni":false}. Ayrı bir istekte {"rol":"ADMIN"} reddedilmeli.

## P-03.3 • Mobil davranış

Profil özetinden düzenleme, şifre ve bildirim ayarlarına geç. Güncel alanları forma yükle, değişmeyen veriyi koru. Başarıda önceki ekranın adını yenile. Parolayı gizle, değişim sonrası tekrar girişe yönlendir.

## P-03.4 • Kabul ve teslim

**AC-03.Ü** — Bir hesap kendi yetkisini yükseltemez. Yanlış mevcut parola veriyi değiştirmez. Tercih tekrar girişte korunur.

Şu hedefleri oluştur veya güncelle. `lib/screens/profil` · `backend/routes/profil_routes.py`

`backend/tests/test_kimlik_api.py` içinde `test_rol_degistirme_engellenmeli` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/03-profil-yonetimi.md) · [Üretim sırası](README.md)
