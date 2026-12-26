# P-00 • Akıllı Tarım için üretim talimatı

## Görev

Boş bir dizinden başlayarak Türkçe Android uygulaması üret. Çiftçi tarlasını kaydedip analiz yapabilsin, onaylı ziraat mühendisi paylaşılan analizi değerlendirip yanıtlasın, yönetici yetki ve içerik akışlarını yönetsin. Flutter, Flask ve PostgreSQL arasında çalışan bir dikey akışı her aşamada çalıştır. Yalnızca ekran maketi veya sabit örnek yanıt teslim etme.

1. Önce P-01 ile projeyi ayağa kaldır. Sonra P-02 ve P-03 ile oturumu tamamla. P-16 için başlangıçta üç boş panel kabuğu aç. P-04–15 ilerledikçe kartları gerçek rotalara bağla. P-16–18 içinde navigasyonu ve izinleri tamamla. Her aşamada P-19 testlerini genişlet.
2. Her turda ilgili FG kodlarını ve etkilenecek dosyaları yaz. Çalışan kod, değiştirilmiş dosyalar, kurulum komutları, test sonucu ve kalan açıklar üret. Eski testleri devre dışı bırakma. Önceki aşamanın API alanlarını keyfî değiştirme.
3. Kimliği token içinden çöz. 401 oturum sorunu, 403 rol engeli, 404 erişilemeyen kayıt, 409 çakışma, 429 hız sınırı ve 503 dış hizmet sorunu için ayrı davranış tanımla. Doğrulama hatalarında formu koru. Ağ hatasında POST isteğini otomatik tekrarlama.
4. Aşağıdaki metin yeni üretim şartnamesidir. Geçmiş sohbetlerin birebir dökümü değildir. P-16 ve P-17 içindeki ana ekran özetleri mevcut sürümde ayrıca doğrulanmalıdır. Tasarım kararları hedefi tarif eder. Bir maddenin yazılmış olması onun test edildiğini göstermez.

## Ortam ve dosyalar

- Flutter proje adı akilli_tarim. Dart ^3.13.5, http ^1.6.0, flutter_secure_storage ^11.2.0, image_picker ^1.1.2, material_ui, flutter_test ve integration_test. Android emülatörü birincil hedef. Türkçe karakterleri ve ondalık virgülü koru.
- Flutter içinde lib/config, models, services, screens, widgets ve utils oluştur. JSON model dönüşümünü modellerde, HTTP ve zaman aşımını servislerde tut. Widget doğrudan veritabanına bağlanmasın.
- Python 3.12, PostgreSQL 15, Flask uygulama fabrikası, routes, services, repositories, middleware, database, training, models ve tests dizinleri. SQL parametreli, yazmalar atomik olsun. Tarih YYYY-MM-DD, zaman ISO 8601 ve yerel gün Europe/Istanbul. Testlerde saati sabitle.
- Sunucunun .env dosyasında DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD, JWT_SECRET_KEY, JWT_ACCESS_TOKEN_EXPIRES ve RATELIMIT_STORAGE_URI tanımla. Gizli değer üretip repoya yazma. JWT anahtarı en az 32 karakter, süre varsayılan 3600 saniye. Giriş 5/dk, kayıt ve şifre değişimi 3/dk.
- Mobil API_BASE_URL değerini dart-define ile al. Emülatör geliştirme adresi http://10.0.2.2:5000. Gerçek uzaktan çalışma için HTTPS, merkezi veritabanı ve kalıcı fotoğraf alanı gerekir. Test trafiği için ayrı veritabanı ve ayrı hesap kullan.
- UTF-8 JSON, Authorization Bearer. Normal başarı örneği {"basarili":true,"veri":{},"mesaj":"İşlem tamamlandı"}. Liste için veri dizi olabilir. Hata gövdesinde mesaj ve varsa hata_kodu bulunur. Tahmin, sağlık ve katalog yanıtları kendi alanlarını doğrudan kökte döndürebilir. GET için 200, oluşturma için çoğunlukla 201 kullan. İstemci tüm 2xx yanıtları işleyebilsin.

## Girdiler ve yeniden üretim sınırları

- Model için assets/Crop_recommendation.csv gerekir. 2200 kayıt, 22 sınıf, yedi girdi ve label. Seed 42 ve sınıf oranını koruyan ayrımda 1760 eğitim ve 440 test kaydı bulunur. Sadece eğitimde çapraz doğrulama yap. Testi parametre aramasına katma. Aynı model dosyası olmadan birebir skor garantisi verme.
- Özgün fotoğraflar yoksa yerel bitki simgesi ve açıklamalı boş durum kullan. İl ve ilçe seçimlerinde Türkiye listesi gerekir. Bulunmayan veri yerine rastgele tahmin, sahte ilçe veya sahte hava sonucu üretme. Model yoksa analiz servisi açık bir kullanılabilirlik hatası dönsün. Diğer modüller çalışmaya devam etsin.
- Tasarımda ana yeşil #205B39, yardımcı #81AD68, arka plan #F5F7EE, metin #26382B, bilgi #4B8FB8, uyarı #D5A34F, hata #C94C4C. SafeArea, 16–20 birim yatay boşluk, 16–20 köşe yarıçapı, en az 48 birim dokunma hedefi kullan. Başlıkları görünür tut. Formlar kaydırılabilir olsun. Uzun Türkçe metni kesme. Yükleme, boş liste, hata ve tekrar deneme durumları ayrı olsun.
- Sunucu bağımlılıkları aşağıda. Sabitlenmemiş sürümleri başarılı kurulumdan sonra kayıt altına al. Gerçek sürüm numarası uydurma.

```text
numpy
pandas
scipy
scikit-learn
joblib
flask
flask-cors
matplotlib
seaborn
imbalanced-learn
psycopg2-binary
python-dotenv
bcrypt
PyJWT
Flask-JWT-Extended==4.7.4
Flask-Limiter==4.1.1
Werkzeug==3.1.9
pytest==9.2.0
requests==2.34.2
Pillow>=11.3
```

[Şema ve başlangıç verileri](../ekler/01-sema-ve-baslangic.md) · [Uygulama sırası](README.md)
