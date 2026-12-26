# P-11 • Besin değerlendirmesi

FG-018 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/11-besin.md)

## P-11.1 • İş akışı

Genel toprak sınıfını ayrı göster. Elma ve kayısı dahil desteklenen bahçe grubunda yöntem ve birimleri belirterek P ve K karşılaştırması ekle.

## P-11.2 • Uygulama kontrolü

lib/screens/besin/besin_ekrani.dart ile backend/routes/besin_routes.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-11.3 • Test

backend/tests/test_bahce.py içindeki senaryoları AC-11 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
