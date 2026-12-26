# P-17 • Yönetici istatistikleri

FG-023 · Önce P-13, 14

## P-17.1 • Veri ve iş kuralları

Admin için salt okunur sayaçları alt sorgularla say. Çoklu JOIN kaynaklı satır tekrarı oluşturma. Profil sayısı ile aktiflik durumunu ayır. Özel kayıtları veya kimlik bilgilerini döndürme. API verisindeki toplam_mahsul tüm katalogdur, modeldeki sınıf sayısı değildir.

- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `ciftciler` — kullanici_id, il, ilce
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi
- `toprak_analizleri` — analiz_id, kullanici_id, tarla_id, azot, fosfor, potasyum, sicaklik, nem, ph, yagis, algoritma, analiz_turu, analiz_tarihi
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif
- `danismanlik_talepleri` — talep_id, ciftci_id, muhendis_id, analiz_id, baslik, aciklama, durum, red_nedeni, olusturma_tarihi, guncelleme_tarihi

## P-17.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/admin/istatistikler` | ADMIN |

veri içinde toplam_kullanici, aktif_kullanici, pasif_kullanici, toplam_ciftci, toplam_muhendis, bekleyen_basvuru, toplam_tarla, toplam_analiz, toplam_mahsul, toplam_danismanlik ve karar sayaçlarını taşı.

**Örnek kullanım.** İki çiftçi, bir mühendis ve bir admin bulunan test ortamında toplam 4. Bir hesabı pasifleştirince genel toplam 4 kalır, aktif bir azalır.

## P-17.3 • Mobil davranış

Başlık altında kullanıcı özeti, aktif ve pasif hesaplar, çiftçi ve mühendis sayıları, bekleyen/onaylı/reddedilen başvurular, tarla, analiz, katalog ve danışmanlık sayıları göster. Yenilemede önceki veriyi hatadan ayır. Toplam sıfırsa oran hesabı sıfıra bölünmemeli.

## P-17.4 • Kabul ve teslim

**AC-17.Ü** — Başvuru onayı bekleyen sayısını bir azaltır. Yeni katalog kaydı 22 olan toplamı 23 yapar. Sabit veri dışında 22 değerini bekleyen test kullanma.

Şu hedefleri oluştur veya güncelle. `lib/screens/admin/sistem_istatistikleri_ekrani.dart` · `backend/repositories/admin_repository.py`

`backend/tests/test_admin_api.py` içinde `test_sistem_istatistikleri` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/17-sistem-istatistikleri.md) · [Üretim sırası](README.md)
