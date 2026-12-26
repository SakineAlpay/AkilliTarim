# P-8 • Takvim

FG-015 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/08-takvim.md)

## P-8.1 • İş akışı

Çiftçinin etkinliğini kendi tarlasına bağla. Tarih sırasını denetle. Düzenleme, tamamlama ve silme sonucunda listeyi yenile.

## P-8.2 • Uygulama kontrolü

lib/screens/takvim/takvim_ekrani.dart ile backend/routes/takvim_routes.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-8.3 • Test

backend/tests/test_takvim_api.py içindeki senaryoları AC-8 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
