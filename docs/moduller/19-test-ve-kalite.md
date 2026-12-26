# 19 · Test ve kalite

FG-001, FG-006, FG-019, FG-021, FG-023, FG-027, FG-029 · [Üretim istemi](../prompts/19-test-ve-kalite.md)

## Kim, hangi işlemi yapar?

İnceleyen kişi ayrı test hesaplarıyla üç rolü ve oturumsuz durumu sınar. P-01 ile P-18 arasındaki tüm kabul ölçütleri kapsamdadır.

## Kayıtlar ve bağlantılar

İzole akilli_tarim_test veritabanı, eğitim modeli ve Android test cihazı kullanılır. Test çıktısında gerçek kişi bilgisi, şifre veya oturum belirteci paylaşılmaz.

[widget_test.dart](../../test/widget_test.dart) · [backend_baglanti_test.dart](../../integration_test/backend_baglanti_test.dart) · [test_veritabani.py](../../backend/tests/test_veritabani.py)

## İşlem akışı

Admin test mühendisine onay verir. Çiftçi test tarlasını seçip analiz oluşturur ve ilgili mühendise gönderir. Mühendis yanıtlar. Çiftçi bildirimi açar ve aynı yanıtı görür.

**Sınır durumu.** Herhangi bir istemci isteği başarısızsa yalnızca başarısız adımı işaretle. Ağ kesintisini boş veri gibi sunma. Yetkisiz kullanıcıya önceki hesabın kayıtlarını gösterme.

## Kabul ölçütleri

| Kimlik | Gözlenebilir sonuç | İlgili test veya kontrol |
|---|---|---|
| AC-19.1 | Test şemasında 21 tablo beklenir. | [test_veritabani.py](../../backend/tests/test_veritabani.py) → `test_02_tablo_sayisi` |
| AC-19.2 | Güvenli çıkış sunucu tarafında denetlenir. | [test_kimlik_api.py](../../backend/tests/test_kimlik_api.py) → `test_guvenli_cikis` |
| AC-19.3 | Üç hesapla danışmanlık akışını tamamla ve her geçişin sonucunu ayrı kaydet. | Cihazda doğrulanacak |
| AC-19.4 | Farklı ağdaki cihazdan HTTPS ile veri ekle ve tekrar girişte oku. Emülatörün 10.0.2.2 adresi bu kontrolü karşılamaz. | Elle doğrulanacak |

## Tekrarlanabilir kontrol sırası

Önce test ortamında 003 bölge migrasyonunun uygulandığını ve test bağlantısının akilli_tarim_test veritabanına gittiğini doğrulayın. Gerçek hesaplarla veri değiştirmeyin.

```powershell
git rev-parse --short HEAD
git status --short
flutter analyze
flutter test
Push-Location backend
.\.venv\Scripts\python.exe -m pytest tests -q
Pop-Location
```

Sunucuyu ve cihazı hazırladıktan sonra bağlantı testini proje kökünden ayrı çalıştırın.

```powershell
flutter test integration_test/backend_baglanti_test.dart
```

Bu dosya tek başına üç rolü sınamaz. Uzak sunucu için API_BASE_URL değeri gerçek HTTPS adresini göstermeli. Cihazdan gerçek isteğin hedefini doğrulayın.

## Elle doğrulanacak akışlar

| Kod | Başlangıç ve işlem | Beklenen kanıt |
|---|---|---|
| E-01 | Yeni çiftçi → giriş → tarla ekleme → uygulamayı kapatıp açma | Aynı tarla görünür. İkinci çiftçinin listesinde görünmez. |
| E-02 | Mühendis başvurusu → admin onayı → yeniden giriş | Önce giriş engellenir, sonra mühendis paneli açılır. |
| E-03 | Çiftçi analizi → talep → mühendis yanıtı → bildirim | Doğru taraflar aynı kaydı görür. Başka mühendis erişemez. |
| E-04 | Mühendis rehber oluşturur → admin onaylar | Çiftçi onaydan önce içeriği göremez, sonrasında görür. |
| E-05 | Admin ürün ekler → fotoğraf yükler → istatistiği yeniler | Katalog bir artar, model sınıf sayısı sabit kalır. Görsel yeniden açılışta yüklenir. |
| E-06 | Dar ekran ve büyük yazı → klavye açık form → ağ kesintisi | Etiketler çakışmaz. Kaydet erişilebilir. Hata sonrası tekrar deneme çift kayıt oluşturmaz. |
| E-07 | Uzak HTTPS → oturum aç → kayıt ekle → çıkış → tekrar giriş | Aynı kayıt yerel geliştirme sunucusu olmadan okunur. |

## Test günlüğü

Her AC veya E kodu için bir satır ekleyin. Durum değerleri bekliyor, geçti, başarısız veya engellendi olabilir. Önceden paylaşılan 44 Flutter testi, bu sürümün tüm kabul adımlarının çalıştırıldığı anlamına gelmez.

| Tarih ve commit | Kod | Rol ve ortam | Beklenen | Gözlenen | Durum | Kanıt |
|---|---|---|---|---|---|---|
| — | E-03 | Android, üç rol | Yanıt doğru çiftçiye ulaşır | — | Bekliyor | — |
| — | E-07 | Ayrı ağ | Kayıt tekrar okunur | — | Bekliyor | — |

## Açık konular

- FG-018 için mahsule özgü azot eşikleri ve diğer ürün grupları eksik.
- FG-020 ve FG-023 için ana ekrandaki doğrudan özet ile detay ekranına geçiş ayrı ayrı sınanmalı.
- Katalog sayısı ile eğitim sınıfı sayısını ayıran dinamik istatistik testi hazırlanmalı.
- Online erişim ve sunucuda fotoğraf kalıcılığı gösterilmeli.

### AC-19.Ü • Yeniden üretim deneyi

Her çalıştırma için tarih, commit, ortam, test sayısı, başarısız ve atlanan testler ile kanıtı yaz. Çalışmayan komuta başarı yazma. Sıfırdan üretilen uygulamayı ölçüm formuyla karşılaştır.

**Girdi veya işlem.** python -m pytest tests -q komutunu backend içinde, flutter analyze ve flutter test komutlarını proje kökünde çalıştır. Ayrı aşamada gerçek Android cihaz veya emülatörle bağlantıyı doğrula.
