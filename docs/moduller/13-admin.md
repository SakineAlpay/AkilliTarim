# 13 · Kullanıcı ve mühendis yönetimi

FG-005, FG-024, FG-025 · [Üretim istemi](../prompts/13-admin.md)

## Kim, hangi işlemi yapar?

Admin kullanıcıları arar, aktiflik durumunu değiştirir ve mühendis başvurusunu inceler. Çiftçi ve mühendis yönetici yetkisi alamaz.

## Kayıtlar ve bağlantılar

kullanicilar tablosundaki aktiflik ve token_surumu alanları oturumu etkiler. ziraat_muhendisleri onay durumu başvuru kararını tutar.

[kullanici_yonetimi_ekrani.dart](../../lib/screens/admin/kullanici_yonetimi_ekrani.dart) · [muhendis_basvurulari_ekrani.dart](../../lib/screens/admin/muhendis_basvurulari_ekrani.dart) · [admin_routes.py](../../backend/routes/admin_routes.py) · [admin_repository.py](../../backend/repositories/admin_repository.py)

## İşlem akışı

Bekleyen başvuruyu aç. Ret nedenini doğrula. Farklı bir başvuruyu onayla ve bekleyenler filtresini yenile. Kullanıcının hesap durumuyla başvuru kararını karıştırma.

**Sınır durumu.** Yönetici kendi hesabını pasifleştiremez. Pasifleştirilen kullanıcının önceki oturumu tekrar etkinleştirmeyle geçerli hale gelmemeli.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-13.1 | Kendi hesabını kapatma engellenir. | [test_admin_api.py](../../backend/tests/test_admin_api.py) → `test_admin_kendisini_pasiflestiremez` |
| AC-13.2 | Eski token geçersiz kalır. | [test_admin_api.py](../../backend/tests/test_admin_api.py) → `test_eski_token_gecersiz_kalmali` |
| AC-13.3 | Ret gerekçesi eksikse karar kaydedilmez ve başvuru listeden düşmez. | Cihazda doğrulanacak |
| AC-13.4 | Onay bekleyen mühendis korumalı menüye giremez. Onay sonrası yeni girişle kendi panelini görür. | Elle doğrulanacak |

### AC-13.Ü • Yeniden üretim deneyi

Kendi hesabını kapatamaz. Yeniden etkinleştirilen kullanıcının eski tokenı geçersiz kalır. Onaylı mühendis yeni girişle erişir.

**Girdi veya işlem.** {"aktif":false} • Ret {"red_nedeni":"Diploma bilgisi doğrulanamadı."}
