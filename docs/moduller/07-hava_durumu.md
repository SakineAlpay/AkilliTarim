# Hava ve risk

FG-013/014 · [Doğrulama istemi](../prompts/07-hava_durumu.md) · Git 6776961

İl ve ilçeyi doğrula. Don, sıcaklık ve yağış risklerini gerçek yanıt üzerinden göster. Servis hatasını sıfır derece gibi gösterme.

- Veri kaynağı — Konum ve hava servisi
- Ekran — [hava_durumu_ekrani.dart](../../lib/screens/hava_durumu/hava_durumu_ekrani.dart)
- API — [/api/hava-durumu](../../backend/routes/hava_durumu_routes.py)
- Test — [test_hava_durumu_api.py](../../backend/tests/test_hava_durumu_api.py)

## AC-7 • Kabul ölçütü

Geçersiz il reddedilir. Don senaryosunda uyarı görünür.
