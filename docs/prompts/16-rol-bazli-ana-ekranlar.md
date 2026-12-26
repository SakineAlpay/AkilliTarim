# P-16 • Başlangıç ve üç rolün ana ekranı

FG-001, FG-004, FG-006, FG-007, FG-020, FG-023 · Önce P-02–15

## P-16.1 • Veri ve iş kuralları

Başlangıçta tek bir oturum sorgusu ile kullanıcıyı çöz. CIFTCI, onaylı MUHENDIS ve ADMIN için ayrı menü ağacı oluştur. Bilinmeyen rolü varsayılan yönetici olarak açma. Aktif kullanıcı değişince IndexedStack dahil eski ekran durumunu at. Oturum kontrolü başarısızken özel veriyi gösterme.

- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `roller` — rol_id, rol_kodu, rol_adi, aciklama
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni

## P-16.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| POST | `/api/kimlik/kayit` | Açık |
| POST | `/api/kimlik/giris` | Açık |
| GET | `/api/kimlik/oturum` | Oturum |
| POST | `/api/kimlik/cikis` | Oturum |

Panel seçimi için mevcut oturum sözleşmesini kullan. Yeni bir rol tablosu veya ikinci giriş API’si oluşturma.

**Örnek kullanım.** Kayıtlı token → /api/kimlik/oturum → sunucudaki kullanıcı rolü → tek ana ekran. Çıkış → giriş. Aynı cihazda farklı kullanıcı ile devam et.

## P-16.3 • Mobil davranış

Çiftçi alt menüsünde Ana sayfa, Tarlalarım, Takvim ve Ayarlar sırası korunsun. Ana sayfada ad, hava, riskler ve tarım araçları olsun. Mühendiste 700 pikselden dar ekranda iki, genişte üç sütunlu görev kartları kullan. Talepler, kabul edilenler, tamamlananlar, rehber, bildirim ve profili aç. Admin panelinde başvuru, kullanıcı, katalog, rehber onayı, bölgesel uyarı, istatistik ve profil kartları olsun. Yardım, hakkında, lisans ve çıkış yollarını ekle. FG-020 ve FG-023 için hedef sürümde bekleyen işler ile özet sayıları doğrudan göster.

## P-16.4 • Kabul ve teslim

**AC-16.Ü** — Çiftçi yönetim kartı göremez. Onaysız mühendis paneli açamaz. Admin toplamları ayrı sayfadan da açabilir. Geri tuşu önceki hesaba dönmez.

Şu hedefleri oluştur veya güncelle. `lib/screens/ana_ekran.dart` · `lib/screens/ana_sayfa.dart` · `lib/screens/admin/admin_ana_ekrani.dart` · `lib/screens/muhendis/muhendis_ana_ekrani.dart`

`backend/tests/test_kimlik_api.py` içinde `test_muhendis_onay_bekliyor` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/16-rol-bazli-ana-ekranlar.md) · [Üretim sırası](README.md)
