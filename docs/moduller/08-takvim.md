# Takvim

FG-015 · [Doğrulama istemi](../prompts/08-takvim.md) · Git 6776961

Çiftçinin etkinliğini kendi tarlasına bağla. Tarih sırasını denetle. Düzenleme, tamamlama ve silme sonucunda listeyi yenile.

- Veri kaynağı — tarim_takvimi
- Ekran — [takvim_ekrani.dart](../../lib/screens/takvim/takvim_ekrani.dart)
- API — [/api/takvim](../../backend/routes/takvim_routes.py)
- Test — [test_takvim_api.py](../../backend/tests/test_takvim_api.py)

## AC-8 • Kabul ölçütü

Bitiş başlangıçtan önceyse kayıt oluşmaz. Başka çiftçinin kaydı değiştirilemez.
