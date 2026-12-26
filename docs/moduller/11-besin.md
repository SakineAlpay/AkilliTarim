# Besin değerlendirmesi

FG-018 · [Doğrulama istemi](../prompts/11-besin.md) · Git 79f70f2, f218c25

Genel toprak sınıfını ayrı göster. Elma ve kayısı dahil desteklenen bahçe grubunda yöntem ve birimleri belirterek P ve K karşılaştırması ekle.

- Veri kaynağı — besin_degerlendirmeleri
- Ekran — [besin_ekrani.dart](../../lib/screens/besin/besin_ekrani.dart)
- API — [/api/besin](../../backend/routes/besin_routes.py)
- Test — [test_bahce.py](../../backend/tests/test_bahce.py)

## AC-11 • Kabul ölçütü

Olsen P 10 mg/kg olduğunda bahçe karşılaştırması ara bölgeyi gösterir. Bilinmeyen ürüne özel eşik atanmaz.
