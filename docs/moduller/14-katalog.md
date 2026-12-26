# Mahsul kataloğu

FG-026 · [Doğrulama istemi](../prompts/14-katalog.md) · Git 363cca5

Yönetici adı, kodu ve açıklamayı girsin. Kodu düzenlemeye kapat. Görseli doğrula. Model desteğini eğitilmiş sınıflardan al.

- Veri kaynağı — mahsuller
- Ekran — [katalog_ekrani.dart](../../lib/screens/admin/katalog_ekrani.dart)
- API — [/api/admin/mahsuller](../../backend/routes/katalog.py)
- Test — [test_katalog.py](../../backend/tests/test_katalog.py)

## AC-14 • Kabul ölçütü

Kayısı eklenince katalog büyür, model sınıf sayısı değişmez. Geçersiz görsel reddedilir. JPEG yükledikten sonra listeyi yenile.
