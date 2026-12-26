# Bölgesel bildirimler

FG-027/029 · [Doğrulama istemi](../prompts/15-bolge.md) · Git c284ffc

Admin bölge ve bitiş tarihini seçsin. Bildirimleri izin ve konuma göre sun. Okuma durumunu kullanıcı ve sürüm bazında tut.

- Veri kaynağı — bolge_uyarilari, bolge_okumalari
- Ekran — [bolge_uyari_ekrani.dart](../../lib/screens/admin/bolge_uyari_ekrani.dart)
- API — [/api/bolge-uyarilari](../../backend/routes/bolge_routes.py)
- Test — [test_bolge_api.py](../../backend/tests/test_bolge_api.py)

## AC-15 • Kabul ölçütü

Yetkisiz yayın reddedilir. Bir kullanıcının okuması diğerinin kaydını değiştirmez.
