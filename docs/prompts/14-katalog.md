# P-14 • Mahsul kataloğu

FG-026 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/14-katalog.md)

## P-14.1 • İş akışı

Yönetici adı, kodu ve açıklamayı girsin. Kodu düzenlemeye kapat. Görseli doğrula. Model desteğini eğitilmiş sınıflardan al.

## P-14.2 • Uygulama kontrolü

lib/screens/admin/katalog_ekrani.dart ile backend/routes/katalog.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-14.3 • Test

backend/tests/test_katalog.py içindeki senaryoları AC-14 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
