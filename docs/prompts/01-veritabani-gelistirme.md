# P-01 • Proje ve veri modeli

FG-002, FG-003, FG-005, FG-010, FG-026 · Önce P-00

## P-01.1 • Veri ve iş kuralları

Flutter projesi akilli_tarim ve backend uygulama fabrikasını kur. PostgreSQL şema ekindeki 21 tabloyu önce boş test veritabanında oluştur. roller.rol_kodu, kullanıcı e-postası ve mahsul kodu benzersiz kalmalı. Her çiftçi ve mühendis için ana kullanıcı ve alt profil aynı işlemde yazılmalı. İkinci kayıt başarısızsa ilkini geri al. Yöneticiyi yalnızca sunucudaki etkileşimli yönetim betiğiyle oluştur. API sağlığında basarili ve model adını döndür.

- `roller` — rol_id, rol_kodu, rol_adi, aciklama
- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `ciftciler` — kullanici_id, il, ilce
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-01.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/saglik` | Açık |

Sağlık yanıtı basarili, model ve mesaj içersin. Model dosyası bulunmuyorsa sağlıklı model varmış gibi yanıt verme.

**Örnek kullanım.** Boş şema → temel tablolar → bölge tabloları → başlangıç kayıtları. Test ve uygulama veritabanları farklı olmalı.

## P-01.3 • Mobil davranış

İlk açılışta uygulama adı ve ilerleme göstergesi görünsün. API adresi tek yapılandırmadan gelsin. Bağlantı kesilirse kullanıcıya tekrar deneme sun. Şifre ve bağlantı dizesini ekrana yazma.

## P-01.4 • Kabul ve teslim

**AC-01.Ü** — 21 tablo, üç rol ve 22 temel kod bulunur. Yeni katalog satırı temel kod kontrolünü bozmaz. Geçersiz rol veya sahipsiz kayıt kabul edilmez.

Şu hedefleri oluştur veya güncelle. `backend/app.py` · `backend/database/tablolar.sql` · `backend/database/baslangic_verileri.sql` · `backend/database/migrasyonlar/003_bolge_uyarilari.sql`

`backend/tests/test_veritabani.py` içinde `test_02_tablo_sayisi` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/01-veritabani.md) · [Üretim sırası](README.md)
