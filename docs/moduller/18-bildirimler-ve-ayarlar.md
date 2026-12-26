# 18 · Bildirimler ve ayarlar

FG-006, FG-027, FG-028, FG-029 · [Üretim istemi](../prompts/18-bildirimler-ve-ayarlar.md)

## Kim, hangi işlemi yapar?

Çiftçi ve mühendis kendi danışmanlık bildirimlerini okur. Çiftçi ayrıca bölge uyarılarını, takvim görevlerini ve sulama planlarını görür. Admin duyuru yönetimi P-15 kapsamındadır.

## Kayıtlar ve bağlantılar

Profilde bildirim_izni uygulama içindeki tercihtir. Danışmanlık okuma durumu bildirimler kaydında, bölge okuması bolge_okumalari içinde tutulur. Takvim ve sulama ayrı kaynaklardır. Cihaz push bildirimi varsayılmaz.

[bildirimler_ekrani.dart](../../lib/screens/bildirimler_ekrani.dart) · [bildirim_ayarlari_ekrani.dart](../../lib/screens/profil/bildirim_ayarlari_ekrani.dart) · [profil_routes.py](../../backend/routes/profil_routes.py) · [danismanlik_routes.py](../../backend/routes/danismanlik_routes.py) · [bolge_routes.py](../../backend/routes/bolge_routes.py) · [profil_test.dart](../../test/profil_test.dart)

## İşlem akışı

Tercihi kapat, kaydet ve ekranı tekrar aç. Kapalı durumda kişisel liste çekilmemeli. Yeniden açınca danışmanlık bildirimine dokun ve geri dön. Mühendis ekranı çiftçi kaynaklarını istememeli.

**Sınır durumu.** Profil okunamıyorsa izin kapalı sanılmamalı. Kaynaklardan biri başarısız olduğunda diğer geçerli sonuçlar korunmalı ve hangi bölümün yüklenemediği belirtilmeli.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-18.1 | Bildirim erişiminde rol denetlenir. | [test_danismanlik_api.py](../../backend/tests/test_danismanlik_api.py) → `test_bildirim_yetki` |
| AC-18.2 | Profil güncellemesiyle rol değiştirilemez. | [test_kimlik_api.py](../../backend/tests/test_kimlik_api.py) → `test_rol_degistirme_engellenmeli` |
| AC-18.3 | Tercih tekrar giriş sonrasında korunur. Okuma sonrasında yeni işareti kalkar. | Cihazda doğrulanacak |
| AC-18.4 | İkinci kullanıcı ilk kullanıcının bildirimini okuyamaz. İzin değişikliği diğer kullanıcıyı etkilemez. | Elle doğrulanacak |

### AC-18.Ü • Yeniden üretim deneyi

Bir sağlayıcı arızalandığında diğer sonuçlar kalır. İzin hesap bazında korunur. Başka kullanıcının bildirimi okundu yapılamaz.

**Girdi veya işlem.** PATCH /api/profil {"bildirim_izni":true} ardından GET /api/danismanlik/bildirimler. Bu kapsam uygulama içi bildirimdir. İşletim sistemi push servisi gerekmez.
