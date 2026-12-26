# P-02 • Kimlik, kayıt ve oturum

FG-001, FG-002, FG-003, FG-004, FG-005, FG-006 · Önce P-01

## P-02.1 • Veri ve iş kuralları

Kayıtta ad ve soyad 2–50 karakter, eposta normalize ve benzersiz, telefon 10–15 rakam, sifre 8–128 karakter ve sifre_tekrar eşit olmalı. CIFTCI için il ve ilce, MUHENDIS için uzmanlik_alani ve diploma_numarasi al. ADMIN kaydını reddet. Mühendisi bekliyor durumunda oluştur. Werkzeug scrypt kullan. Girişte yalnız eposta ve sifre al. Pasif veya onaysız hesapta token üretme. Başarıda veri içinde access_token ve kullanici dön. JWT kimliğini sunucuda aktiflik, rol, onay, token_surumu ve iptal edilmiş jti ile doğrula. Çıkışta jti kaydını tut.

- `roller` — rol_id, rol_kodu, rol_adi, aciklama
- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `ciftciler` — kullanici_id, il, ilce
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni
- `iptal_edilen_tokenlar` — iptal_id, kullanici_id, jti, iptal_nedeni, iptal_tarihi, sona_erme_tarihi

## P-02.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| POST | `/api/kimlik/kayit` | Açık |
| POST | `/api/kimlik/giris` | Açık |
| GET | `/api/kimlik/oturum` | Oturum |
| POST | `/api/kimlik/cikis` | Oturum |

Girişte token_turu Bearer, access_token ve kullanici alanlarını veri içine koy. Çıkış ve oturum kontrolünde Authorization başlığı zorunludur.

**Örnek kullanım.** {"ad":"Deniz","soyad":"Kaya","eposta":"deniz@example.test","telefon":"5551234567","rol":"CIFTCI","il":"Malatya","ilce":"Darende","sifre":"OrnekTest47!","sifre_tekrar":"OrnekTest47!"}

## P-02.3 • Mobil davranış

Başlangıçta güvenli depodan token oku ve oturumu sunucuda kontrol et. Geçerli oturumu P-16 paneline taşı. Diğer durumda ortak giriş ve kayıt bağlantısı göster. Kayıtta rol değişince gereksiz alanları temizle. Hatalı şifrede hangi alanın yanlış olduğunu açığa çıkarma. Çıkışta korumalı ekran yığınını temizle.

## P-02.4 • Kabul ve teslim

**AC-02.Ü** — İkinci e-posta kaydı engellenir. Onaysız mühendis ve pasif hesap giriş yapamaz. Çıkıştan önceki token ile oturum tekrar açılamaz.

Şu hedefleri oluştur veya güncelle. `lib/screens/kimlik` · `backend/routes/kimlik_routes.py` · `backend/middleware/yetkilendirme.py`

`backend/tests/test_kimlik_api.py` içinde `test_guvenli_cikis` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/02-kimlik-dogrulama.md) · [Üretim sırası](README.md)
