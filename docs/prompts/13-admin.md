# P-13 • Yönetici işlemleri

FG-024/025 için geriye dönük doğrulama istemi. [Modül ve kabul ölçütü](../moduller/13-admin.md)

## P-13.1 • İş akışı

Admin yetkisini sunucuda denetle. Başvuruları duruma göre göster. Yönetici kendi hesabını pasifleştiremesin.

## P-13.2 • Uygulama kontrolü

lib/screens/admin/kullanici_yonetimi_ekrani.dart ile backend/routes/admin_routes.py arasındaki veri akışını incele. Yetkiyi yalnızca istemcide uygulama. Hatalı yanıt, boş sonuç ve bekleme durumlarını ayrı göster. Ağ hatasında tekrar denemeyi sağla. Mevcut JSON alanlarını koru.

## P-13.3 • Test

backend/tests/test_admin_api.py içindeki senaryoları AC-13 ile karşılaştır. Eksik kontrolleri ayrı test olarak ekle. Mobil adımlarda cihazı, beklenen ve gözlenen sonucu kaydet. Testi çalıştırmadan geçti olarak işaretleme.
