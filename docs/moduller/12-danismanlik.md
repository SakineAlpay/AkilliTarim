# Danışmanlık

FG-019–021 · [Doğrulama istemi](../prompts/12-danismanlik.md) · Git 009d6e0

Çiftçi kendi analizini onaylı mühendise iletsin. Mühendis yalnızca kendisine gelen talebi işlesin. Yanıt veya ret sonrası çiftçi durumunu yenile.

- Veri kaynağı — danismanlik_talepleri, uzman_tavsiyeleri
- Ekran — [danismanlik_ekrani.dart](../../lib/screens/danismanlik/danismanlik_ekrani.dart)
- API — [/api/danismanlik](../../backend/routes/danismanlik_routes.py)
- Test — [test_danismanlik_servisi.py](../../backend/tests/test_danismanlik_servisi.py)

## AC-12 • Kabul ölçütü

Başka mühendis talebi yanıtlayamaz. Doğru mühendisin yanıtı çiftçinin hesabında görünür.
