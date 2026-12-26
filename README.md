# Akıllı Tarım

Flutter istemcisi, Flask API ve PostgreSQL kullanan Android uygulaması. Çiftçi tarlasını takip eder, mühendis danışmanlık taleplerini yanıtlar, yönetici hesapları ve katalog içeriğini yönetir.

## Geliştirme ortamı

1. Flutter bağımlılıklarını proje kökünde `flutter pub get` ile yükleyin.
2. backend dizininde Python 3.12 sanal ortamı oluşturun. `python -m pip install -r requirements.txt` çalıştırın. .env.example şablonunu kendi yerel .env ayarlarınızla doldurun. Parolaları depoya eklemeyin.
3. Yalnızca boş PostgreSQL veritabanında database/tablolar.sql, database/baslangic_verileri.sql ve database/migrasyonlar/003_bolge_uyarilari.sql dosyalarını sırayla uygulayın. Testler için ayrı akilli_tarim_test veritabanını hazırlayın. Dolu veritabanında başlangıç betiklerini yeniden çalıştırmayın.
4. `python database/baglanti.py` ile bağlantıyı kontrol edin. Ardından `python app.py` ile geliştirme sunucusunu açın.
5. Proje kökünde `flutter run` ile Android emülatörünü kullanın. Varsayılan 10.0.2.2 adresi geliştirme bilgisayarına gider. Uzak kurulumda API_BASE_URL değerini --dart-define ile gerçek HTTPS adresine ayarlayın.

## Teslim kontrolleri

- [Gereksinimler](docs/02-fonksiyonel-gereksinimler.md) · [Veri modeli](docs/04-veritabani-tasarimi.md) · [PDD dizini](docs/prompts/README.md)
- Backend içinde test veritabanıyla `python -m pytest tests -q`, proje kökünde `flutter analyze` ve `flutter test` çalıştırın.
- Ayrı ağdan HTTPS ile oturum açma, kayıt ekleme ve yeniden başlatma sonrası okuma kanıtını kaydedin. Yüklenen mahsul fotoğrafları için sunucuda kalıcı depolamayı doğrulayın.
- Çiftçi talep açsın, ilgili mühendis yanıtlasın, çiftçi yanıtı görsün. Başka mühendis aynı kaydı açamamalı. Admin onayı ve yetkisiz işlem reddini de gösterin.
