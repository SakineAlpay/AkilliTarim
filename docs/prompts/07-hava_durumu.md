# P-7 • Hava ve risk

FG-013/014 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/07-hava_durumu.md)

## P-7.1 • İş akışı

İl ve ilçeyi doğrula. Don, sıcaklık ve yağış risklerini gerçek yanıt üzerinden göster. Servis hatasını sıfır derece gibi gösterme.

## P-7.2 • Uygulama kontrolü

lib/screens/hava_durumu/hava_durumu_ekrani.dart ile backend/routes/hava_durumu_routes.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-7.3 • Test

backend/tests/test_hava_durumu_api.py içindeki senaryoları AC-7 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
