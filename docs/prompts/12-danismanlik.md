# P-12 • Danışmanlık

FG-019–021 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/12-danismanlik.md)

## P-12.1 • İş akışı

Çiftçi kendi analizini onaylı mühendise iletsin. Mühendis yalnızca kendisine gelen talebi işlesin. Yanıt veya ret sonrası çiftçi durumunu yenile.

## P-12.2 • Uygulama kontrolü

lib/screens/danismanlik/danismanlik_ekrani.dart ile backend/routes/danismanlik_routes.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-12.3 • Test

backend/tests/test_danismanlik_servisi.py içindeki senaryoları AC-12 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
