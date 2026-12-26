# P-15 • Bölgesel bildirimler

FG-027/029 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/15-bolge.md)

## P-15.1 • İş akışı

Admin bölge ve bitiş tarihini seçsin. Bildirimleri izin ve konuma göre sun. Okuma durumunu kullanıcı ve sürüm bazında tut.

## P-15.2 • Uygulama kontrolü

lib/screens/admin/bolge_uyari_ekrani.dart ile backend/routes/bolge_routes.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-15.3 • Test

backend/tests/test_bolge_api.py içindeki senaryoları AC-15 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
