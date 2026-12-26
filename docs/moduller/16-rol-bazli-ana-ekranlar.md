# 16 · Rol bazlı ana ekranlar

FG-001, FG-004, FG-006, FG-007, FG-020, FG-023 · [Üretim istemi](../prompts/16-rol-bazli-ana-ekranlar.md)

## Kim, hangi işlemi yapar?

Giriş ve oturum kontrolü ortaktır. Çiftçi üretim araçlarını, onaylı mühendis danışmanlık işlemlerini, admin yönetim menüsünü görür.

## Kayıtlar ve bağlantılar

Rol ve onay bilgisi oturumdaki kullanıcıdan gelir. Bu ekranlar için yeni tablo gerekmez. Menü görünürlüğünden bağımsız olarak her korumalı API kendi yetkisini denetler.

[baslangic_ekrani.dart](../../lib/screens/kimlik/baslangic_ekrani.dart) · [ana_ekran.dart](../../lib/screens/ana_ekran.dart) · [ana_sayfa.dart](../../lib/screens/ana_sayfa.dart) · [muhendis_ana_ekrani.dart](../../lib/screens/muhendis/muhendis_ana_ekrani.dart) · [admin_ana_ekrani.dart](../../lib/screens/admin/admin_ana_ekrani.dart) · [widget_test.dart](../../test/widget_test.dart)

## İşlem akışı

Çiftçi ana ekranından tarla ve takvime git. Mühendis panelinde gelen talepleri ve yanıtlanan işleri aç. Admin panelinden başvurulara, kullanıcı yönetimine, kataloğa ve istatistiklere geç. Her geçişte geri dönüşü dene.

**Sınır durumu.** FG-020 ve FG-023 için menü kısayolu ile ana ekranda doğrudan görünen veriyi ayrı değerlendir. Bekleyen işler ile özet sayıların ana ekranda görünmesi ayrıca doğrulanmalı.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-16.1 | Onayı bekleyen mühendisin giriş kuralı uygulanır. | [test_kimlik_api.py](../../backend/tests/test_kimlik_api.py) → `test_muhendis_onay_bekliyor` |
| AC-16.2 | Çiftçi yönetim işlemine erişemez. | [test_admin_api.py](../../backend/tests/test_admin_api.py) → `test_ciftci_yetkisiz_erisim` |
| AC-16.3 | Her rolde çıkış sonrası geri tuşuyla önceki hesaba dönülemez. | Cihazda doğrulanacak |
| AC-16.4 | Aynı cihazda rol değiştirince önceki kullanıcının adı, tarla veya talep bilgisi görünmez. | Elle doğrulanacak |

## Menü ve erişim karşılaştırması

| Hedef | Çiftçi | Mühendis | Admin |
|---|---|---|---|
| Tarla ve analiz | Kendi kayıtları | Talepte paylaşılan analizle sınırlı | Çiftçi ekranı beklenmez |
| Danışmanlık | Talep oluşturur | Kendisine atananı yanıtlar | İstatistikte toplamı görür |
| Rehber | Onaylı içeriği okur | Kendi içeriğini hazırlar | Onaylar veya reddeder |
| Bölge | Uygun uyarıyı okur | Yayın yetkisi yok | Yayını yönetir |
| Profil | Kendi hesabı | Kendi hesabı | Kendi hesabı |

Başlangıç widget testleri yalnızca açılış ve yüklenme durumunu kontrol eder. Üç rolün geçişlerini kanıtlamak için P-19 akışlarını ayrıca çalıştırın.

### AC-16.Ü • Yeniden üretim deneyi

Çiftçi yönetim kartı göremez. Onaysız mühendis paneli açamaz. Admin toplamları ayrı sayfadan da açabilir. Geri tuşu önceki hesaba dönmez.

**Girdi veya işlem.** Kayıtlı token → /api/kimlik/oturum → sunucudaki kullanıcı rolü → tek ana ekran. Çıkış → giriş. Aynı cihazda farklı kullanıcı ile devam et.
