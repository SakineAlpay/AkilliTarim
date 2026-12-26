# Sulama

FG-017 · [Doğrulama istemi](../prompts/10-sulama.md) · Git 550f9fa, f218c25

Toprak nemini hava neminden ayır. Kök derinliği ve tüketim oranıyla eşiği hesapla. Tarla değişiminde eski değerleri temizle.

- Veri kaynağı — sulama_planlari
- Ekran — [sulama_ekrani.dart](../../lib/screens/sulama/sulama_ekrani.dart)
- API — [/api/sulama](../../backend/routes/sulama_routes.py)
- Test — [test_sulama_hesaplama.py](../../backend/tests/test_sulama_hesaplama.py)

## AC-10 • Kabul ölçütü

Kayısıda başlangıç oranı 0,50 olur. Bilinmeyen üründe alan boş kalır. Eşik altında önerilen hacim sıfırdır.
