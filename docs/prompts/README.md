# Akıllı Tarım • PDD çalışma dizini

**Sıfırdan üretim için** [tek dosyayı](../YENIDEN-URETIM.md) ve orada belirtilen kaynak verilerini yeni bir oturuma verin. Ayrı modüllerle çalışılıyorsa [P-00](00-baslangic.md), ilgili P numarası ve [SQL eki](../ekler/01-sema-ve-baslangic.md) birlikte okunmalıdır.

**Değerlendirme için** [karşılaştırma formunu](../ekler/02-yeniden-uretim-kontrolu.md) kullanın. Adım sayısı veya bağlantı sayısı başarı yüzdesini ölçmez. Bağımsız üretim deneyi henüz yapılmadı.

## Sürüm ve kaynak ayrımı

İlk geliştirme belgeleri ile sonradan hazırlanan doğrulama metinleri farklı zamanda yazıldı. Bu dizindeki güncel istemler yeniden üretim amacıyla düzenlendi. Önceki metinlerin Git kayıtlarına aşağıdaki tabloda yer verildi. Bunlar birebir sohbet kaydı olduğunu kanıtlamaz. Yeni işlemlerde kullanılan istemi ve çıktısını [geliştirme günlüğüne](../PDD-GUNLUGU.md) ekleyin.

| İstem | Gereksinim | Modül | İlgili kod | Örnek test |
|---|---|---|---|---|
| [P-01 · Proje ve veri modeli](01-veritabani-gelistirme.md) | FG-002, FG-003, FG-005, FG-010, FG-026 | [AC-01.Ü](../moduller/01-veritabani.md) | [app.py](../../backend/app.py) | [test_veritabani.py](../../backend/tests/test_veritabani.py) → `test_02_tablo_sayisi` |
| [P-02 · Kimlik, kayıt ve oturum](02-kimlik-dogrulama.md) | FG-001, FG-002, FG-003, FG-004, FG-005, FG-006 | [AC-02.Ü](../moduller/02-kimlik-dogrulama.md) | [kimlik](../../lib/screens/kimlik) | [test_kimlik_api.py](../../backend/tests/test_kimlik_api.py) → `test_guvenli_cikis` |
| [P-03 · Profil, parola ve tercihler](03-profil-yonetimi.md) | FG-028, FG-029 | [AC-03.Ü](../moduller/03-profil-yonetimi.md) | [profil](../../lib/screens/profil) | [test_kimlik_api.py](../../backend/tests/test_kimlik_api.py) → `test_rol_degistirme_engellenmeli` |
| [P-04 · Tarla yönetimi](04-tarla-yonetimi.md) | FG-010 | [AC-04.Ü](../moduller/04-tarla-yonetimi.md) | [tarla](../../lib/screens/tarla) | [test_tarla_api.py](../../backend/tests/test_tarla_api.py) → `test_baska_kullanicinin_tarlasina_erisim` |
| [P-05 · Tahmin, uygunluk ve analiz geçmişi](05-analiz-yonetimi.md) | FG-008, FG-009, FG-011 | [AC-05.Ü](../moduller/05-analiz-yonetimi.md) | [analiz](../../lib/screens/analiz) | [test_analiz_api.py](../../backend/tests/test_analiz_api.py) → `test_tarlaya_bagli_analiz` |
| [P-06 · Mahsul rehberi ve yayın onayı](06-mahsul-rehberi.md) | FG-012, FG-022, FG-026 | [AC-06.Ü](../moduller/06-mahsul-rehberi.md) | [rehber](../../lib/screens/rehber) | [test_rehber_api.py](../../backend/tests/test_rehber_api.py) → `test_ciftci_rehber_olusturamaz` |
| [P-07 · Hava ve tarımsal risk](07-hava_durumu.md) | FG-013, FG-014 | [AC-07.Ü](../moduller/07-hava_durumu.md) | [hava_durumu](../../lib/screens/hava_durumu) | [test_hava_durumu_api.py](../../backend/tests/test_hava_durumu_api.py) → `test_manuel_konum_ve_don` |
| [P-08 · Tarım takvimi](08-takvim.md) | FG-015 | [AC-08.Ü](../moduller/08-takvim.md) | [takvim](../../lib/screens/takvim) | [test_takvim_servisi.py](../../backend/tests/test_takvim_servisi.py) → `test_tarih` |
| [P-09 · Gelir ve gider](09-gelir_gider.md) | FG-016 | [AC-09.Ü](../moduller/09-gelir_gider.md) | [gelir_gider](../../lib/screens/gelir_gider) | [test_gelir_gider_servisi.py](../../backend/tests/test_gelir_gider_servisi.py) → `test_filtre_ozet` |
| [P-10 · Akıllı sulama](10-sulama.md) | FG-017 | [AC-10.Ü](../moduller/10-sulama.md) | [sulama](../../lib/screens/sulama) | [test_sulama_hesaplama.py](../../backend/tests/test_sulama_hesaplama.py) → `test_esik` |
| [P-11 · Toprak besinleri](11-besin.md) | FG-018 | [AC-11.Ü](../moduller/11-besin.md) | [besin](../../lib/screens/besin) | [test_bahce.py](../../backend/tests/test_bahce.py) → `test_bahce` |
| [P-12 · Danışmanlık ve analiz paylaşımı](12-danismanlik.md) | FG-019, FG-020, FG-021 | [AC-12.Ü](../moduller/12-danismanlik.md) | [danismanlik](../../lib/screens/danismanlik) | [test_danismanlik_servisi.py](../../backend/tests/test_danismanlik_servisi.py) → `test_yanit` |
| [P-13 · Yönetici ve mühendis başvuruları](13-admin.md) | FG-005, FG-024, FG-025 | [AC-13.Ü](../moduller/13-admin.md) | [kullanici_yonetimi_ekrani.dart](../../lib/screens/admin/kullanici_yonetimi_ekrani.dart) | [test_admin_api.py](../../backend/tests/test_admin_api.py) → `test_eski_token_gecersiz_kalmali` |
| [P-14 · Mahsul ve fotoğraf yönetimi](14-katalog.md) | FG-026 | [AC-14.Ü](../moduller/14-katalog.md) | [katalog_ekrani.dart](../../lib/screens/admin/katalog_ekrani.dart) | [test_katalog.py](../../backend/tests/test_katalog.py) → `test_fotograf` |
| [P-15 · Bölgesel uyarılar](15-bolge.md) | FG-027, FG-029 | [AC-15.Ü](../moduller/15-bolge.md) | [bolge_uyari_ekrani.dart](../../lib/screens/admin/bolge_uyari_ekrani.dart) | [test_bolge_api.py](../../backend/tests/test_bolge_api.py) → `test_yetki` |
| [P-16 · Başlangıç ve üç rolün ana ekranı](16-rol-bazli-ana-ekranlar.md) | FG-001, FG-004, FG-006, FG-007, FG-020, FG-023 | [AC-16.Ü](../moduller/16-rol-bazli-ana-ekranlar.md) | [ana_ekran.dart](../../lib/screens/ana_ekran.dart) | [test_kimlik_api.py](../../backend/tests/test_kimlik_api.py) → `test_muhendis_onay_bekliyor` |
| [P-17 · Yönetici istatistikleri](17-sistem-istatistikleri.md) | FG-023 | [AC-17.Ü](../moduller/17-sistem-istatistikleri.md) | [sistem_istatistikleri_ekrani.dart](../../lib/screens/admin/sistem_istatistikleri_ekrani.dart) | [test_admin_api.py](../../backend/tests/test_admin_api.py) → `test_sistem_istatistikleri` |
| [P-18 · Bildirimler ve tercihler](18-bildirimler-ve-ayarlar.md) | FG-006, FG-027, FG-028, FG-029 | [AC-18.Ü](../moduller/18-bildirimler-ve-ayarlar.md) | [bildirimler_ekrani.dart](../../lib/screens/bildirimler_ekrani.dart) | [test_danismanlik_api.py](../../backend/tests/test_danismanlik_api.py) → `test_bildirim_yetki` |
| [P-19 · Test, kalite ve yeniden üretim](19-test-ve-kalite.md) | FG-001, FG-006, FG-019, FG-021, FG-023, FG-027, FG-029 | [AC-19.Ü](../moduller/19-test-ve-kalite.md) | [tests](../../backend/tests) | [test_veritabani.py](../../backend/tests/test_veritabani.py) → `test_02_tablo_sayisi` |

## Geçmiş kod referansları

| Kapsam | Git kaydı |
|---|---|
| İlk altyapı, kimlik, ML, yönetim | 3c58d47 |
| Profil, tarla, analiz, rehber | fe4dcfe, a661c91, 57fd62d, 47e563f |
| Hava, takvim, gelir-gider | 6776961, 4c9d938 |
| Sulama, besin, sonraki karşılaştırmalar | 550f9fa, 79f70f2, f218c25 |
| Navigasyon, danışmanlık, bölgesel uyarılar | 873c341, 009d6e0, c284ffc |
| Mahsul kataloğu ve fotoğraf | 363cca5 |
| Önceki PDD düzenlemesi | 5b217c8 |

[Şema](../04-veritabani-tasarimi.md) · [İşlevler ve açık konular](../02-fonksiyonel-gereksinimler.md) · [Ekranlar](../05-arayuz-tasarimi.md) · [API yetkileri](../06-kimlik-dogrulama-yetkilendirme.md)
