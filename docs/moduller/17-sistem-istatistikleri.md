# 17 · Sistem istatistikleri

FG-023 · [Üretim istemi](../prompts/17-sistem-istatistikleri.md)

## Kim, hangi işlemi yapar?

Yalnızca admin toplu sistem ölçümlerine erişir. Çiftçi ve mühendis için doğrudan API erişimi de reddedilmelidir.

## Kayıtlar ve bağlantılar

kullanicilar, ciftciler, ziraat_muhendisleri, tarlalar, toprak_analizleri, mahsuller ve danismanlik_talepleri üzerinden toplamlar hesaplanır. Modeldeki sınıf sayısı katalog büyüklüğü değildir.

[admin_ana_ekrani.dart](../../lib/screens/admin/admin_ana_ekrani.dart) · [sistem_istatistikleri_ekrani.dart](../../lib/screens/admin/sistem_istatistikleri_ekrani.dart) · [admin_routes.py](../../backend/routes/admin_routes.py) · [admin_repository.py](../../backend/repositories/admin_repository.py)

## İşlem akışı

Yönetim panelinden istatistikleri aç. Bir başvuruyu onaylayıp veriyi yeniden al. Başka değişiklik yoksa bekleyen sayısı bir azalıp onaylanan bir artmalı. Toplam hesap sayısı değişmemeli.

**Sınır durumu.** FG-023 ana panelde sayıları ister. Mevcut panel ayrı istatistik ekranına bağlantı verir. Ayrıca test_sistem_istatistikleri toplam_mahsul için 22 bekliyor. Bu yalnızca sabit test verisinde geçerlidir. Dinamik katalog testi ayrıca gereklidir.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-17.1 | Admin yanıtı temel sayaçları içerir. | [test_admin_api.py](../../backend/tests/test_admin_api.py) → `test_sistem_istatistikleri` |
| AC-17.2 | Oturumsuz istek reddedilir. | [test_admin_api.py](../../backend/tests/test_admin_api.py) → `test_tokensiz_admin_erisimi` |
| AC-17.3 | Özet değerleri ana panelde ve ayrı sayfada ayrı ayrı kontrol et. Eksik ana panel sayacını açık bırak. | Cihazda doğrulanacak |
| AC-17.4 | Aktif ve pasif kullanıcı toplamını genel toplamla karşılaştır. Yeni mahsul eklenince toplam bir artmalı. Ağ hatasını sıfır olarak sunma. | Elle doğrulanacak |

### AC-17.Ü • Yeniden üretim deneyi

Başvuru onayı bekleyen sayısını bir azaltır. Yeni katalog kaydı 22 olan toplamı 23 yapar. Sabit veri dışında 22 değerini bekleyen test kullanma.

**Girdi veya işlem.** İki çiftçi, bir mühendis ve bir admin bulunan test ortamında toplam 4. Bir hesabı pasifleştirince genel toplam 4 kalır, aktif bir azalır.
