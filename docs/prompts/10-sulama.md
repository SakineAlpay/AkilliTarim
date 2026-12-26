# P-10 • Sulama

FG-017 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/10-sulama.md)

## P-10.1 • İş akışı

Toprak nemini hava neminden ayır. Kök derinliği ve tüketim oranıyla eşiği hesapla. Tarla değişiminde eski değerleri temizle.

## P-10.2 • Uygulama kontrolü

lib/screens/sulama/sulama_ekrani.dart ile backend/routes/sulama_routes.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-10.3 • Test

backend/tests/test_sulama_hesaplama.py içindeki senaryoları AC-10 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
