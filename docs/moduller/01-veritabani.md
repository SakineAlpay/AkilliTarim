# Veritabanı Modülü

## 1. Amaç

21 ilişkili tablo ile üç rolün verilerini ve tarım kayıtlarını saklamak. Altı tablodan 19 tabloya geçiş tarihsel bir aşamadır. Nihai şema iki bölge tablosunu da içerir.

## 2. Referans Dokümanlar

- docs/01-proje-tanimi.md
- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/06-kimlik-dogrulama-yetkilendirme.md

Tablo ve sütun tanımlarında 04-veritabani-tasarimi.md
temel referans olarak kullanılmalıdır.

## 3. Mevcut durum

19 temel tablo, bolge_uyarilari ve bolge_okumalari ile toplam 21 tablo. [Kurulum eki](../ekler/01-sema-ve-baslangic.md)

## 4. Oluşturulacak Dosyalar

- backend/database/migrasyonlar/001_coklu_rol_ve_moduller.sql (tarihsel)
- backend/database/migrasyonlar/002_token_surumu.sql (tarihsel)
- backend/database/migrasyonlar/003_bolge_uyarilari.sql
- backend/database/admin_olustur.py
- backend/tests/test_veritabani.py

## 5. Güncellenecek Dosyalar

- backend/database/tablolar.sql
- backend/database/baslangic_verileri.sql
- backend/database/baglanti.py

## 6. Fonksiyonel Gereksinimler

VT-001: Mevcut tablo ve kayıtlar korunmalıdır.

VT-002: 19 temel tablo ve iki bölge tablosu birlikte doğrulanmalıdır.

VT-003: Mevcut kullanicilar tablosu çoklu rol
mekanizmasına uygun güncellenmelidir.

VT-004: CIFTCI, MUHENDIS ve ADMIN rolleri
başlangıç verisi olarak eklenmelidir.

VT-005: Mevcut 22 mahsul kaydı korunmalıdır.

VT-006: İlişkiler, indeksler ve kısıtlamalar
veritabanı tasarım dokümanına uygun oluşturulmalıdır.

VT-007: Yeni kurulum ve mevcut veritabanının
güncellenmesi ayrı SQL dosyalarıyla desteklenmelidir.

VT-008: Admin hesabı güvenli bir Python betiğiyle
oluşturulabilmelidir.

VT-009: Veritabanı işlemlerinde parametreli SQL
sorguları kullanılmalıdır.

VT-010: Bağlantı bilgileri .env dosyasından alınmalıdır.

VT-011: Başarısız transaction işlemleri geri alınmalıdır.

VT-012: Kullanıcı rolleri, hesap durumları ve
veri sahipliği backend tarafından kontrol edilmelidir.

VT-013: Mevcut kullanıcıların eksik zorunlu bilgileri
uydurulmamalıdır. Migrasyon öncesinde kontrol edilmelidir.

## 7. Geliştirme sırası

Boş kurulumda şema ekini izle. Kurulu ortamlarda yalnız eksik migrasyonu yedek sonrası uygula. Yeni şemada 001 ve 002 tekrar çalıştırılmaz.

## 8. Test Senaryoları

| Test kodu | Senaryo | Beklenen sonuç |
|---|---|---|
| VT-T01 | Veritabanı bağlantısı | Başarılı |
| VT-T02 | Tablo sayısı | 21 |
| VT-T03 | Mahsul sayısı | Mevcut 22 kayıt korunmuş |
| VT-T04 | Rol sayısı | 3 |
| VT-T05 | Tekrarlanan e-posta | Reddedilir |
| VT-T06 | Tekrarlanan diploma | Reddedilir |
| VT-T07 | Geçersiz rol | Reddedilir |
| VT-T08 | Geçersiz Foreign Key | Reddedilir |
| VT-T09 | Negatif tarla büyüklüğü | Reddedilir |
| VT-T10 | Geçersiz pH değeri | Reddedilir |
| VT-T11 | Geçersiz nem değeri | Reddedilir |
| VT-T12 | Geçersiz model skoru | Reddedilir |
| VT-T13 | Negatif gelir-gider tutarı | Reddedilir |
| VT-T14 | Başarısız transaction | ROLLBACK |
| VT-T15 | Migrasyonun tekrar çalıştırılması | Mükerrer kayıt oluşmaz |
| VT-T16 | Mevcut kayıtların kontrolü | Veri kaybı yok |
| VT-T17 | Yeni kurulum ve migrasyon şeması | Birbiriyle uyumlu |
| VT-T18 | Admin hesabı oluşturma | Başarılı |
| VT-T19 | Şifre saklama kontrolü | Hashlenmiş |
| VT-T20 | Tekrarlanan token jti | Reddedilir |

## 9. Kabul Kriterleri

- Bütün tablolar eksiksiz oluşturulmalıdır.
- Mevcut veriler korunmalıdır.
- Bütün veritabanı testleri başarılı olmalıdır.
- SQL dosyaları yeniden kullanılabilir olmalıdır.
- Tanımlanan mimariye aykırı değişiklik yapılmamalıdır.
- Gizli bilgiler kaynak kodda bulunmamalıdır.
- Dokümantasyon ile gerçek veritabanı şeması uyuşmalıdır.

## 10. Yasaklanan İşlemler

- Mevcut veritabanını silmek.
- DROP TABLE veya TRUNCATE kullanmak.
- Mevcut mahsul kodlarını değiştirmek.
- Kullanıcı şifrelerini açık metin saklamak.
- Dokümanda bulunmayan tabloları izinsiz eklemek.
- Mevcut çalışan makine öğrenmesi altyapısını değiştirmek.
- Eksik kullanıcı bilgileri için sahte veri oluşturmak.

## Üretim bağlantısı

FG-002, FG-003, FG-005, FG-010, FG-026 · [P-01](../prompts/01-veritabani-gelistirme.md) · [test_veritabani.py](../../backend/tests/test_veritabani.py)

### AC-01.Ü • Yeniden üretim deneyi

21 tablo, üç rol ve 22 temel kod bulunur. Yeni katalog satırı temel kod kontrolünü bozmaz. Geçersiz rol veya sahipsiz kayıt kabul edilmez.

**Girdi veya işlem.** Boş şema → temel tablolar → bölge tabloları → başlangıç kayıtları. Test ve uygulama veritabanları farklı olmalı.
