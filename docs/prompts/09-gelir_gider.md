# P-9 • Gelir ve gider

FG-016 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/09-gelir_gider.md)

## P-9.1 • İş akışı

Çiftçinin hareketlerini tarla ve tarih bağlamında filtrele. Tutar pozitif olmalı. Geçersiz girişte formu koru.

## P-9.2 • Uygulama kontrolü

lib/screens/gelir_gider/gelir_gider_ekrani.dart ile backend/routes/gelir_gider_routes.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-9.3 • Test

backend/tests/test_gelir_gider_api.py içindeki senaryoları AC-9 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
