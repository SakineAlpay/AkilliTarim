# Gelir ve gider

FG-016 · [Doğrulama istemi](../prompts/09-gelir_gider.md) · Git 4c9d938

Çiftçinin hareketlerini tarla ve tarih bağlamında filtrele. Tutar pozitif olmalı. Geçersiz girişte formu koru.

- Veri kaynağı — gelir_gider
- Ekran — [gelir_gider_ekrani.dart](../../lib/screens/gelir_gider/gelir_gider_ekrani.dart)
- API — [/api/gelir-gider](../../backend/routes/gelir_gider_routes.py)
- Test — [test_gelir_gider_api.py](../../backend/tests/test_gelir_gider_api.py)

## AC-9 • Kabul ölçütü

100 TL gelir ve 35 TL gider için net 65 TL gösterilir. Silme sonrası toplam yenilenir.
