# Yönetici işlemleri

FG-024/025 · [Doğrulama istemi](../prompts/13-admin.md) · Git 3c58d47

Admin yetkisini sunucuda denetle. Başvuruları duruma göre göster. Yönetici kendi hesabını pasifleştiremesin.

- Veri kaynağı — kullanicilar, ziraat_muhendisleri
- Ekran — [kullanici_yonetimi_ekrani.dart](../../lib/screens/admin/kullanici_yonetimi_ekrani.dart)
- API — [/api/admin](../../backend/routes/admin_routes.py)
- Test — [test_admin_api.py](../../backend/tests/test_admin_api.py)

## AC-13 • Kabul ölçütü

Çiftçi yönetici işlemine erişemez. Onaylanan mühendis uygun yetkilerle giriş yapabilir.
