# Akıllı Tarım • Tek dosyada yeniden üretim

Bu belgeyi yeni bir yapay zekâ oturumuna verin. Uygulamanın Python ve Dart kaynakları gerekmez. Veri ve görsel bağımlılıkları aşağıda belirtilmiştir. P-00 ile başla. P-01 aşamasında sonda bulunan PostgreSQL ekini kullan. P-19 sonunda ayrı bir karşılaştırma tablosu teslim et. Bir aşamada eksik dış girdi varsa kaydet ve bağımsız adımları sürdür.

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

## Girdi dosyaları

| Dosya | Kullanım | Sağlanmazsa |
|---|---|---|
| assets/Crop_recommendation.csv | 2200 satır, 22 etiketli model eğitimi | Modeli uydurma. Veri sağlanana kadar analizi engellenmiş olarak işaretle. |
| backend/services/bolge_iller.json | İl ve ilçe eşleşmesi | Doğrulanmış idari liste iste. |
| assets/images/mahsuller/ ve assets/images/tarim.jpg | Yerel görseller | Tasarımda bitki simgesi kullan, eksik görseli raporla. |
| backend/models/en_iyi_model.joblib | İsteğe bağlı hazır güvenilir eğitim çıktısı | CSV üzerinden modeli yeniden eğit. |

Veri dosyalarının kendisi bu metinde bulunmaz. Modeli yeniden eğitme deneyinde hazır modeli vermeyin. Görsellerin birebir aynı olması gerekiyorsa kullanma izni bulunan dosyaları sağlayın. Aşağıdaki özetler yalnızca kullanılan girdiyi tanımak içindir.

- `assets/Crop_recommendation.csv` SHA-256 `54a5a6e5408668e668667efc50de2fc867c1b875e0431b4f54dd331b0a109a4e`
- `backend/services/bolge_iller.json` SHA-256 `cc400a6693d9177289181a1252b9329d6da33dd255dd2468834d89c36bb5f3cd`

### İlk kurulumu doğrulama

1. Android uygulamasını ve Flask servislerini ayrı dizinlerde başlat. Flutter bağımlılıklarını çöz. Python için sanal ortam kullan. Şema ekini yalnız boş test ve geliştirme veritabanlarında birer kez uygula. Gerçek kişi hesabı oluşturma.
2. Üç rolün arayüzünü incelemek için yalnızca yerel test ortamında bir yönetici, iki çiftçi, bir bekleyen ve bir onaylı mühendis oluştur. Farklı bir çiftçinin tarlasına ve mühendisin talebine erişim denemeleri izole test verisiyle yapılmalı.
3. GET /api/saglik sonucunu ve gerçek modelin tahmin yapabildiğini ayrı doğrula. Sağlık yanıtını tam sistem testi sayma. Ağ yoksa gerçek tahmin verisiyle dış hava servisini karıştırma.
4. Test sonunda kendi oluşturduğun örnekleri temizle. Gerçek hesap şifresi, .env, token, kullanıcı fotoğrafı veya özel analiz geçmişi teslim etme.


## Ekran ve form eşleştirmesi

Yollar lib/screens altındadır. Ortak form ve ekran sarmalayıcıları bağımsız işlev olarak saymayın.

| Bileşen | Dosya | İstem |
|---|---|---|
| AdminAnaEkrani | `admin/admin_ana_ekrani.dart` | P-16 |
| BolgeUyariEkrani | `admin/bolge_uyari_ekrani.dart` | P-15 |
| KatalogEkrani | `admin/katalog_ekrani.dart` | P-14 |
| KullaniciYonetimiEkrani | `admin/kullanici_yonetimi_ekrani.dart` | P-13 |
| MuhendisBasvurulariEkrani | `admin/muhendis_basvurulari_ekrani.dart` | P-13 |
| SistemIstatistikleriEkrani | `admin/sistem_istatistikleri_ekrani.dart` | P-17 |
| AnaEkran | `ana_ekran.dart` | P-16 |
| AnaSayfa | `ana_sayfa.dart` | P-16 |
| AnalizDetayEkrani | `analiz/analiz_detay_ekrani.dart` | P-05 |
| AnalizFormu | `analiz/analiz_formu.dart` | P-05 |
| AnalizGecmisiEkrani | `analiz/analiz_gecmisi_ekrani.dart` | P-05 |
| BesinEkrani | `besin/besin_ekrani.dart` | P-11 |
| BildirimlerEkrani | `bildirimler_ekrani.dart` | P-18 |
| DanismanlikEkrani | `danismanlik/danismanlik_ekrani.dart` | P-12 |
| GelirGiderEkrani | `gelir_gider/gelir_gider_ekrani.dart` | P-09 |
| HavaDurumuEkrani | `hava_durumu/hava_durumu_ekrani.dart` | P-07 |
| BaslangicEkrani | `kimlik/baslangic_ekrani.dart` | P-02 |
| GirisEkrani | `kimlik/giris_ekrani.dart` | P-02 |
| KayitEkrani | `kimlik/kayit_ekrani.dart` | P-02 |
| MahsulKontrolEkrani | `mahsul_kontrolu/mahsul_kontrol_ekrani.dart` | P-05 |
| MahsulKontrolSonucEkrani | `mahsul_kontrolu/mahsul_kontrol_sonuc_ekrani.dart` | P-05 |
| MuhendisAnaEkrani | `muhendis/muhendis_ana_ekrani.dart` | P-16 |
| BildirimAyarlariEkrani | `profil/bildirim_ayarlari_ekrani.dart` | P-18 |
| ProfilDuzenlemeEkrani | `profil/profil_duzenleme_ekrani.dart` | P-03 |
| ProfilEkrani | `profil/profil_ekrani.dart` | P-03 |
| SifreDegistirmeEkrani | `profil/sifre_degistirme_ekrani.dart` | P-03 |
| RehberDetayEkrani | `rehber/rehber_detay_ekrani.dart` | P-06 |
| RehberFormEkrani | `rehber/rehber_form_ekrani.dart` | P-06 |
| RehberListeEkrani | `rehber/rehber_liste_ekrani.dart` | P-06 |
| SulamaEkrani | `sulama/sulama_ekrani.dart` | P-10 |
| TakvimEkrani | `takvim/takvim_ekrani.dart` | P-08 |
| TarlaDetayEkrani | `tarla/tarla_detay_ekrani.dart` | P-04 |
| TarlaFormEkrani | `tarla/tarla_form_ekrani.dart` | P-04 |
| TarlalarimEkrani | `tarla/tarlalarim_ekrani.dart` | P-04 |
| ToprakAnaliziEkrani | `toprak_analizi/toprak_analizi_ekrani.dart` | P-05 |
| ToprakAnaliziSonucEkrani | `toprak_analizi/toprak_analizi_sonuc_ekrani.dart` | P-05 |
| YardimEkrani | `uygulama_bilgileri.dart` | P-16 |
| HakkindaEkrani | `uygulama_bilgileri.dart` | P-16 |

# P-01 • Proje ve veri modeli

FG-002, FG-003, FG-005, FG-010, FG-026 · Önce P-00

## P-01.1 • Veri ve iş kuralları

Flutter projesi akilli_tarim ve backend uygulama fabrikasını kur. PostgreSQL şema ekindeki 21 tabloyu önce boş test veritabanında oluştur. roller.rol_kodu, kullanıcı e-postası ve mahsul kodu benzersiz kalmalı. Her çiftçi ve mühendis için ana kullanıcı ve alt profil aynı işlemde yazılmalı. İkinci kayıt başarısızsa ilkini geri al. Yöneticiyi yalnızca sunucudaki etkileşimli yönetim betiğiyle oluştur. API sağlığında basarili ve model adını döndür.

- `roller` — rol_id, rol_kodu, rol_adi, aciklama
- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `ciftciler` — kullanici_id, il, ilce
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-01.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/saglik` | Açık |

Sağlık yanıtı basarili, model ve mesaj içersin. Model dosyası bulunmuyorsa sağlıklı model varmış gibi yanıt verme.

**Örnek kullanım.** Boş şema → temel tablolar → bölge tabloları → başlangıç kayıtları. Test ve uygulama veritabanları farklı olmalı.

## P-01.3 • Mobil davranış

İlk açılışta uygulama adı ve ilerleme göstergesi görünsün. API adresi tek yapılandırmadan gelsin. Bağlantı kesilirse kullanıcıya tekrar deneme sun. Şifre ve bağlantı dizesini ekrana yazma.

## P-01.4 • Kabul ve teslim

**AC-01.Ü** — 21 tablo, üç rol ve 22 temel kod bulunur. Yeni katalog satırı temel kod kontrolünü bozmaz. Geçersiz rol veya sahipsiz kayıt kabul edilmez.

Şu hedefleri oluştur veya güncelle. `backend/app.py` · `backend/database/tablolar.sql` · `backend/database/baslangic_verileri.sql` · `backend/database/migrasyonlar/003_bolge_uyarilari.sql`

`backend/tests/test_veritabani.py` içinde `test_02_tablo_sayisi` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-02 • Kimlik, kayıt ve oturum

FG-001, FG-002, FG-003, FG-004, FG-005, FG-006 · Önce P-01

## P-02.1 • Veri ve iş kuralları

Kayıtta ad ve soyad 2–50 karakter, eposta normalize ve benzersiz, telefon 10–15 rakam, sifre 8–128 karakter ve sifre_tekrar eşit olmalı. CIFTCI için il ve ilce, MUHENDIS için uzmanlik_alani ve diploma_numarasi al. ADMIN kaydını reddet. Mühendisi bekliyor durumunda oluştur. Werkzeug scrypt kullan. Girişte yalnız eposta ve sifre al. Pasif veya onaysız hesapta token üretme. Başarıda veri içinde access_token ve kullanici dön. JWT kimliğini sunucuda aktiflik, rol, onay, token_surumu ve iptal edilmiş jti ile doğrula. Çıkışta jti kaydını tut.

- `roller` — rol_id, rol_kodu, rol_adi, aciklama
- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `ciftciler` — kullanici_id, il, ilce
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni
- `iptal_edilen_tokenlar` — iptal_id, kullanici_id, jti, iptal_nedeni, iptal_tarihi, sona_erme_tarihi

## P-02.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| POST | `/api/kimlik/kayit` | Açık |
| POST | `/api/kimlik/giris` | Açık |
| GET | `/api/kimlik/oturum` | Oturum |
| POST | `/api/kimlik/cikis` | Oturum |

Girişte token_turu Bearer, access_token ve kullanici alanlarını veri içine koy. Çıkış ve oturum kontrolünde Authorization başlığı zorunludur.

**Örnek kullanım.** {"ad":"Deniz","soyad":"Kaya","eposta":"deniz@example.test","telefon":"5551234567","rol":"CIFTCI","il":"Malatya","ilce":"Darende","sifre":"OrnekTest47!","sifre_tekrar":"OrnekTest47!"}

## P-02.3 • Mobil davranış

Başlangıçta güvenli depodan token oku ve oturumu sunucuda kontrol et. Geçerli oturumu P-16 paneline taşı. Diğer durumda ortak giriş ve kayıt bağlantısı göster. Kayıtta rol değişince gereksiz alanları temizle. Hatalı şifrede hangi alanın yanlış olduğunu açığa çıkarma. Çıkışta korumalı ekran yığınını temizle.

## P-02.4 • Kabul ve teslim

**AC-02.Ü** — İkinci e-posta kaydı engellenir. Onaysız mühendis ve pasif hesap giriş yapamaz. Çıkıştan önceki token ile oturum tekrar açılamaz.

Şu hedefleri oluştur veya güncelle. `lib/screens/kimlik` · `backend/routes/kimlik_routes.py` · `backend/middleware/yetkilendirme.py`

`backend/tests/test_kimlik_api.py` içinde `test_guvenli_cikis` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-03 • Profil, parola ve tercihler

FG-028, FG-029 · Önce P-02

## P-03.1 • Veri ve iş kuralları

Kimliği yalnız JWT üzerinden al. Profilde ad, soyad, eposta, telefon, rol, bildirim_izni ve role özel alanları getir. Değiştirilebilir alanları sunucuda izin listesiyle sınırla. rol, aktif, onay ve başka kullanıcı kimliğini reddet. Şifre isteğinde mevcut_sifre doğrulanmalı, yeni_sifre farklı ve yeni_sifre_tekrar ile aynı olmalı. Değişimde eski oturumu geçersiz kıl.

- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `ciftciler` — kullanici_id, il, ilce
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni

## P-03.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/profil` | Oturum |
| PATCH | `/api/profil` | Oturum |
| PATCH | `/api/profil/sifre` | Oturum |

Yalnız ad, soyad, telefon, bildirim_izni ve role göre çiftçide il, ilce veya mühendiste uzmanlik_alani güncellenebilir. Şifre değişiminde yeniden_giris_gerekli değerini işle.

**Örnek kullanım.** PATCH /api/profil gövdesi {"bildirim_izni":false}. Ayrı bir istekte {"rol":"ADMIN"} reddedilmeli.

## P-03.3 • Mobil davranış

Profil özetinden düzenleme, şifre ve bildirim ayarlarına geç. Güncel alanları forma yükle, değişmeyen veriyi koru. Başarıda önceki ekranın adını yenile. Parolayı gizle, değişim sonrası tekrar girişe yönlendir.

## P-03.4 • Kabul ve teslim

**AC-03.Ü** — Bir hesap kendi yetkisini yükseltemez. Yanlış mevcut parola veriyi değiştirmez. Tercih tekrar girişte korunur.

Şu hedefleri oluştur veya güncelle. `lib/screens/profil` · `backend/routes/profil_routes.py`

`backend/tests/test_kimlik_api.py` içinde `test_rol_degistirme_engellenmeli` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-04 • Tarla yönetimi

FG-010 · Önce P-02

## P-04.1 • Veri ve iş kuralları

Kullanıcıyı oturumdan belirle. tarla_adi 1–100, il 1–50, ilce en fazla 50, alan_dekar pozitif, aciklama en fazla 1000 karakter. mahsul_id boş olabilir, doluysa etkin mahsulü doğrula. Liste ve detayda mahsul_adi ile değişmez mahsul_kodu döndür. Silmede aktifliği kapat, geçmiş analizleri koru. Yabancı kayıtta bilgi sızdırma.

- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-04.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/tarlalar` | CIFTCI |
| GET | `/api/tarlalar/{tarla_id}` | CIFTCI |
| POST | `/api/tarlalar` | CIFTCI |
| PUT | `/api/tarlalar/{tarla_id}` | CIFTCI |
| DELETE | `/api/tarlalar/{tarla_id}` | CIFTCI |
| GET | `/api/tarlalar/mahsuller` | CIFTCI |

Detayda tarla_id, tarla_adi, alan_dekar, il, ilce, mahsul_id, mahsul_adi, mahsul_kodu ve aktif alanlarını kullan. Tarlalar ve aktif mahsuller listelerini ayır.

**Örnek kullanım.** {"tarla_adi":"Bahçe","il":"Malatya","ilce":"Darende","alan_dekar":4.5,"mahsul_id":null}

## P-04.3 • Mobil davranış

Tarlalarım ekranında arama, yeni tarla, alan ve konum özeti göster. Detaydan dolu forma ve silme onayına git. Başarılı eklemede aramayı temizle. Etkin tarlaları analiz, takvim, finans, sulama ve besin seçicilerinde kullan.

## P-04.4 • Kabul ve teslim

**AC-04.Ü** — Sıfır alan reddedilir. İkinci çiftçi ilk kaydı göremez veya değiştiremez. Mahsulsüz tarla için sulama başlatılmaz.

Şu hedefleri oluştur veya güncelle. `lib/screens/tarla` · `backend/routes/tarla_routes.py`

`backend/tests/test_tarla_api.py` içinde `test_baska_kullanicinin_tarlasina_erisim` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-05 • Tahmin, uygunluk ve analiz geçmişi

FG-008, FG-009, FG-011 · Önce P-04

## P-05.1 • Veri ve iş kuralları

CSV etiket sütunu label. Özellik sırasını N, P, K, temperature, humidity, ph, rainfall olarak kilitle. Bool, eksik ve sonlu olmayan değerleri reddet. Sıcaklık hariç değerler negatif olamaz, nem en çok 100, pH en çok 14. Eğitim ve test ayrımı %80/%20, stratify=y, random_state=42. RandomForestClassifier ile 200 ağaç, min_samples_split=5 ve random_state=42 kullan. Modeli, model_adi ve oznitelikler ile birlikte sakla. predict_proba skorlarını yüzdeye çevir. Pozitif ilk üçü büyükten küçüğe iki ondalıkla oneriler listesine koy. Uygunlukta secilen_mahsul model sınıfı olmalı. Yuvarlamadan önce ≥70 yuksek, ≥40 orta, kalan dusuk. Son ikisinde uyari=true. Seçilen hariç üç pozitif alternatife kadar göster. Kayıtlı uçlarda kendi tarla_id değerini doğrula. Kayıt ve çocuk satırlarını tek işlemde yaz. Açık tahmin uçları kullanıcı geçmişine erişmesin.

- `toprak_analizleri` — analiz_id, kullanici_id, tarla_id, azot, fosfor, potasyum, sicaklik, nem, ph, yagis, algoritma, analiz_turu, analiz_tarihi
- `mahsul_onerileri` — oneri_id, analiz_id, mahsul_id, skor, sira
- `mahsul_degerlendirmeleri` — degerlendirme_id, analiz_id, secilen_mahsul_id, model_skoru, durum, uyari, mesaj

## P-05.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| POST | `/api/analizler/toprak` | CIFTCI |
| POST | `/api/analizler/mahsul-kontrolu` | CIFTCI |
| GET | `/api/analizler` | CIFTCI |
| GET | `/api/analizler/{analiz_id}` | CIFTCI |
| POST | `/api/mahsul/tahmin` | Açık |
| POST | `/api/mahsul/degerlendir` | Açık |

Kayıtlı analiz için 201, geçmişte isteğe bağlı tarla_id filtresi. Kontrol yanıtında secilen_mahsul, secilen_mahsul_skoru, durum, uyari, mesaj, en_iyi_mahsul, alternatifler, girilen_veriler alanlarını destekle.

**Örnek kullanım.** {"N":90,"P":42,"K":43,"temperature":20.88,"humidity":82,"ph":6.5,"rainfall":202.9} • Uygunluk için secilen_mahsul="rice" ekle. Tahmin yanıtında algoritma, tahmin, oneriler[{mahsul,skor}], girilen_veriler ve kayıtlı istekte analiz_id ile tarla_id olsun.

## P-05.3 • Mobil davranış

Analiz formunda isteğe bağlı tarla ve yedi sayısal giriş göster. Uygunluk modunda modeldeki ürünleri seçtir. Sonuçta birinci mahsul, skor, alternatifler ve giriş özeti yer alsın. Skoru tarımsal başarı garantisi olarak sunma. Geçmişi tarla bazında filtrele, detayda kayıt anındaki değerleri göster.

## P-05.4 • Kabul ve teslim

**AC-05.Ü** — pH 14 kabul edilir, 14,1 reddedilir. Katalogdaki model dışı kayısı tahmin seçeneği olamaz. Başka kullanıcı analiz detayını göremez.

Şu hedefleri oluştur veya güncelle. `lib/screens/analiz` · `lib/screens/toprak_analizi` · `lib/screens/mahsul_kontrolu` · `backend/services/mahsul_tahmin_servisi.py` · `backend/routes/analiz_routes.py`

`backend/tests/test_analiz_api.py` içinde `test_tarlaya_bagli_analiz` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-06 • Mahsul rehberi ve yayın onayı

FG-012, FG-022, FG-026 · Önce P-02, 04

## P-06.1 • Veri ve iş kuralları

Çiftçi yalnız yayinda, mühendis kendi veya yayinda, admin tum veya yayinda kapsamını kullanır. durum ve arama filtreleri uygula. Mühendis kendi taslağını oluşturur, bekleyen içerik kilitlenir. Yönetici onaylar veya gerekçeyle reddeder. Onaylı içerik değişirse taslağa dönsün. Taslak ve reddedilen kayıtlar sahibi tarafından silinebilsin. Başlık en fazla 150, içerik alanları en fazla 10000 karakter. Zorunlu alanlar örnektedir. İsteğe bağlı gubreleme_bilgisi, hastalik_ve_zararlilar ve genel_aciklama destekle.

- `mahsul_rehberleri` — rehber_id, mahsul_id, muhendis_id, baslik, ekim_bilgisi, hasat_bilgisi, sulama_bilgisi, toprak_gereksinimi, gubreleme_bilgisi, hastalik_ve_zararlilar, genel_aciklama, kaynaklar, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni, olusturma_tarihi, guncelleme_tarihi
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-06.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/rehberler/mahsuller` | CIFTCI, MUHENDIS, ADMIN |
| GET | `/api/rehberler` | CIFTCI, MUHENDIS, ADMIN |
| GET | `/api/rehberler/{rehber_id}` | CIFTCI, MUHENDIS, ADMIN |
| POST | `/api/rehberler` | MUHENDIS |
| PUT | `/api/rehberler/{rehber_id}` | MUHENDIS |
| DELETE | `/api/rehberler/{rehber_id}` | MUHENDIS |
| PATCH | `/api/rehberler/{rehber_id}/onaya-gonder` | MUHENDIS |
| PATCH | `/api/rehberler/{rehber_id}/onayla` | ADMIN |
| PATCH | `/api/rehberler/{rehber_id}/reddet` | ADMIN |

Liste için kapsam, durum, arama kullan. Durumlar taslak, bekliyor, onaylandi, reddedildi. Rette red_nedeni kaydet. Kapsam dışı sonuçları istemciye gönderme.

**Örnek kullanım.** {"mahsul_id":1,"baslik":"Deneme rehberi","ekim_bilgisi":"Ekim","hasat_bilgisi":"Hasat","sulama_bilgisi":"Sulama","toprak_gereksinimi":"Toprak","kaynaklar":"Test kaynağı"}

## P-06.3 • Mobil davranış

Listeyi arama ve durum filtreleriyle aç. Detayda mahsul fotoğrafı, başlık, ekim, hasat, sulama, toprak ve kaynaklar yer alsın. Mühendis düzenleme ve onaya gönderme, admin onay ve ret butonlarını görsün. Ret gerekçesini içerik sahibine göster.

## P-06.4 • Kabul ve teslim

**AC-06.Ü** — Çiftçi taslağı göremez. Onay sonrası görür. Bekleyen kaydı mühendis değiştiremez. Onaylı içerik değiştiğinde tekrar onay beklenir.

Şu hedefleri oluştur veya güncelle. `lib/screens/rehber` · `backend/routes/rehber_routes.py`

`backend/tests/test_rehber_api.py` içinde `test_ciftci_rehber_olusturamaz` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-07 • Hava ve tarımsal risk

FG-013, FG-014 · Önce P-04

## P-07.1 • Veri ve iş kuralları

Çiftçinin manuel il ve ilçesini veya kendi etkin tarlasının konumunu al. Open-Meteo geocoding-api.open-meteo.com/v1/search ile Türkiye konumu bul, api.open-meteo.com/v1/forecast ile anlık ve yedi günlük veri al. Günlük minimum ≤0 °C don, 0 üstü ve ≤3 °C don riski, maksimum ≥35 °C yüksek sıcaklık, yağış ≥20 mm yoğun yağış, aksi halde olasılık ≥%70 yağış ihtimali üretir. Null ölçümü sıfır sayma.

- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-07.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/hava-durumu` | CIFTCI |
| GET | `/api/hava-durumu/tarla/{tarla_id}` | CIFTCI |

konum, anlik_hava_durumu, haftalik_tahmin ve uyarilar alanlarını modelle. Anlık bölümde zaman, sicaklik, nem, hissedilen_sicaklik, ruzgar_hizi ve hava_kodu yer alır.

**Örnek kullanım.** GET /api/hava-durumu?il=Malatya&ilce=Darende → konum, anlik_hava_durumu, haftalik_tahmin ve risk kayıtları. Günlük satırda tarih, yağış miktarı ve ihtimali bulunur.

## P-07.3 • Mobil davranış

Önce il sonra ilçe seçtir. İl değişince ilçeyi ve eski sonucu temizle. Anlık kartta sıcaklık, hissedilen, nem ve rüzgâr, altında tarihli riskler ve günlerin düşük/yüksek sıcaklıkları ile yağışı göster. Yenileme ve kayıtlı tarlaya geçiş sun.

## P-07.4 • Kabul ve teslim

**AC-07.Ü** — 0 °C ve 35 °C sınırlarını sahte sağlayıcıyla sınayarak gerçek hava değişiminden bağımsız test yaz. Servis kesintisi eski ilçeye ait değerleri yeni konumda göstermemeli.

Şu hedefleri oluştur veya güncelle. `lib/screens/hava_durumu` · `backend/services/hava_uyari_servisi.py`

`backend/tests/test_hava_durumu_api.py` içinde `test_manuel_konum_ve_don` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-08 • Tarım takvimi

FG-015 · Önce P-04

## P-08.1 • Veri ve iş kuralları

Çiftçinin tarih aralığını baslangic ve bitis parametreleriyle filtrele. Yalnız kendi tarlasını bağla. Etkinlik türleri ekim, sulama, gubreleme, ilaclama, hasat, bakim ve diger. Bitiş başlangıçtan önce olamaz. Hatırlatma kapalıysa zamanı temizle. Tamamlanma için ayrı PATCH gövdesinde yalnız tamamlandi adlı boolean al.

- `tarim_takvimi` — etkinlik_id, kullanici_id, tarla_id, baslik, etkinlik_turu, aciklama, baslangic_tarihi, bitis_tarihi, tamamlandi, hatirlatma_aktif, hatirlatma_zamani, olusturma_tarihi, guncelleme_tarihi
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-08.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/takvim` | CIFTCI |
| POST | `/api/takvim` | CIFTCI |
| GET | `/api/takvim/{etkinlik_id}` | CIFTCI |
| PATCH | `/api/takvim/{etkinlik_id}` | CIFTCI |
| PATCH | `/api/takvim/{etkinlik_id}/durum` | CIFTCI |
| DELETE | `/api/takvim/{etkinlik_id}` | CIFTCI |

Etkinlikte tarla_id, aciklama ve hatirlatma_zamani isteğe bağlıdır. Hatırlatma kapalıyken zaman gönderme. Durum örneği {"tamamlandi":true}.

**Örnek kullanım.** {"baslik":"Bahçe sulama","etkinlik_turu":"sulama","baslangic_tarihi":"2027-01-02","bitis_tarihi":"2027-01-03","hatirlatma_aktif":false}

## P-08.3 • Mobil davranış

Ay ve gün seçimi, seçili günün işleri, tamamlanma işareti ve ekleme düğmesi göster. Satıra dokununca tarihi, türü, tarlayı, açıklamayı ve hatırlatmayı düzenlet. Silmede onay iste. Değişiklikte seçili gün ile bildirim görevlerini yenile.

## P-08.4 • Kabul ve teslim

**AC-08.Ü** — Bir işi tamamlamak aynı günün başka işini değiştirmez. Ters tarih aralığı 400 verir. Farklı çiftçi düzenleyemez.

Şu hedefleri oluştur veya güncelle. `lib/screens/takvim` · `backend/services/takvim_servisi.py`

`backend/tests/test_takvim_servisi.py` içinde `test_tarih` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-09 • Gelir ve gider

FG-016 · Önce P-04

## P-09.1 • Veri ve iş kuralları

Para için Decimal kullan, geçersiz veya pozitif olmayan tutarı reddet. Gelir kategorileri mahsul_satisi, devlet_destegi, diger_gelir. Gider kategorileri tohum, gubre, ilac, sulama, yakit, iscilik, ekipman, diger_gider. Filtreler yil, ay, tarla_id. Seçili kategoriyi yalnız uygun türe bağla. Finans kaydının sahibi JWT kullanıcısıdır.

- `gelir_gider` — kayit_id, kullanici_id, tarla_id, islem_turu, kategori, tutar, aciklama, islem_tarihi, olusturma_tarihi, guncelleme_tarihi
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-09.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/gelir-gider` | CIFTCI |
| POST | `/api/gelir-gider` | CIFTCI |
| GET | `/api/gelir-gider/{kayit_id}` | CIFTCI |
| PATCH | `/api/gelir-gider/{kayit_id}` | CIFTCI |
| DELETE | `/api/gelir-gider/{kayit_id}` | CIFTCI |

Kayıt kimliği kayit_id. Tarih YYYY-MM-DD. Virgül ondalık olabilir, binlik ayırıcı kabul etme. Kategori dağılımını gelir ve gider toplamlarından ayrı tut.

**Örnek kullanım.** {"islem_turu":"gider","kategori":"tohum","tutar":35.00,"islem_tarihi":"2026-12-26","aciklama":"Deneme"}

## P-09.3 • Mobil davranış

Üstte toplam gelir, gider, net, altında kategori dağılımı ve hareket listesi olsun. Formda tür değişince uyumsuz kategoriyi temizle. Tarih ve tarla filtrelerinde özetleri aynı kayıt kümesinden üret. Düzenleme ve onaylı silme sonrası grafik de yenilensin.

## P-09.4 • Kabul ve teslim

**AC-09.Ü** — 100 TL gelir ve 35 TL gider 65 TL net verir. Gideri 40 yapınca 60, silince 100 olmalı. Boş filtre toplamı sıfırlar.

Şu hedefleri oluştur veya güncelle. `lib/screens/gelir_gider` · `backend/services/gelir_gider_servisi.py`

`backend/tests/test_gelir_gider_servisi.py` içinde `test_filtre_ozet` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-10 • Akıllı sulama

FG-017 · Önce P-04, 07

## P-10.1 • Veri ve iş kuralları

Etkin, mahsullü ve kullanıcıya ait tarlanın alanı ve konumunu sunucudan al. Hacimsel nemler 0–100, kapasite solma noktasından büyük, kök cm pozitif, p (0,1] olmalı. Açık mm = max(0,(kapasite−nem)×kök/10). Eşik mm = (kapasite−solma)×kök×p/10. Açık ≥ eşik ise net litre = açık×dekar×1000, aksi halde 0. Yağışı bilgi olarak göster. Anlık ≤3 °C veya günlük minimum ≤0 °C ise hesapla, plan_id null ve durum sicaklik_uyarisi ver. Plan üretirken tarlanın güncelliğini doğrula. Kapatma durumları tamamlandi ve iptal_edildi.

- `sulama_planlari` — plan_id, kullanici_id, tarla_id, mahsul_id, toprak_nemi, sicaklik, beklenen_yagis, sulama_gerekli, onerilen_su_litre, planlanan_tarih, oneri_metni, durum, olusturma_tarihi, guncelleme_tarihi
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-10.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/sulama` | CIFTCI |
| POST | `/api/sulama` | CIFTCI |
| PATCH | `/api/sulama/{plan_id}/durum` | CIFTCI |

Ölçüm iki saatten eski veya 15 dakikadan fazla gelecekteyse ya da bugünün yağışı doğrulanamıyorsa 503 ile plan oluşturmayı durdur. Gerek yoksa 200 ve plan_id null. Oluşturulan plan için 201. PATCH durum değerleri tamamlandi ve iptal_edildi.

**Örnek kullanım.** {"tarla_id":1,"toprak_nemi":20,"tarla_kapasitesi":30,"solma_noktasi":10,"kok_derinligi_cm":40,"izinli_tuketim_orani":0.5}

## P-10.3 • Mobil davranış

Tarla seçildiğinde eski formu temizle. Düzenlenebilir p başlangıcı apple, apricot, peach, pear, cherry, orange, lentil, chickpea için 0,50. coffee 0,40, cotton 0,65, mungbean ve kidneybeans 0,45. Diğerlerinde boş bırak. Bu değerlerin FAO 56 Tablo 22 ve yaklaşık 5 mm/gün varsayımına dayandığını göster. Ölçüm, hesap, durum ve geçmişi ayrı sun.

## P-10.4 • Kabul ve teslim

**AC-10.Ü** — Örnekte 1 dekar için açık ve eşik 40 mm, hacim 40.000 L. Soğukta plan oluşmamalı. Kayısıdan tanımsız ürüne geçince p boş kalmalı.

Şu hedefleri oluştur veya güncelle. `lib/screens/sulama` · `backend/services/sulama_hesaplama.py`

`backend/tests/test_sulama_hesaplama.py` içinde `test_esik` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-11 • Toprak besinleri

FG-018 · Önce P-04

## P-11.1 • Veri ve iş kuralları

Tarla ile güncel mahsulü aynı işlemde doğrula. Genel yeterli aralıklar toplam azot %0,09–0,17, Olsen P 8–25 mg/kg, değişebilir K 140–370 mg/kg. Altı dusuk, üstü yuksek, iki sınır dahil yeterli. apple, apricot, peach, cherry, pear için ayrı WSU meyve bahçesi notu üret. P <10 düşük, 15–40 uygun, >50 yüksek. Yalnız amonyum asetat K için <120 düşük, 150–250 uygun, >300 yüksek. Araları belirsiz bırak. Bu grup için dahi azot geneldir. Değer, durum ve yorum kaydını sakla.

- `besin_degerlendirmeleri` — degerlendirme_id, kullanici_id, tarla_id, mahsul_id, azot, fosfor, potasyum, azot_durumu, fosfor_durumu, potasyum_durumu, oneri_metni, olusturma_tarihi
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-11.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| POST | `/api/besin` | CIFTCI |
| GET | `/api/besin` | CIFTCI |
| GET | `/api/besin/{no}` | CIFTCI |

Geçmişte isteğe bağlı tarla_id kullan. Sonuçta azot_durumu, fosfor_durumu, potasyum_durumu ve oneri_metni sakla. Mahsul kimliği uyuşmazsa kayıt yapma.

**Örnek kullanım.** {"tarla_id":1,"mahsul_id":2,"toplam_azot_yuzde":0.1,"olsen_p_mg_kg":10,"degisebilir_k_mg_kg":180}

## P-11.3 • Mobil davranış

Laboratuvar yöntemini birimle göster. Model girdilerinin buraya kopyalanmaması gerektiğini belirt. Sonuçta üç genel sınıf ile mahsul karşılaştırmasını ayır. Tarih ve tarla bazında geçmişe git. Eski yorumu yeni eşiklerle sessizce değiştirme.

## P-11.4 • Kabul ve teslim

**AC-11.Ü** — P 10 genel sınıfta yeterli, kayısı karşılaştırmasında ara bölgede olmalı. Bilinmeyen üründe yalnız genel sonuç göster. Yerel gübre dozu türetme.

Şu hedefleri oluştur veya güncelle. `lib/screens/besin` · `backend/services/besin_hesaplama.py`

`backend/tests/test_bahce.py` içinde `test_bahce` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-12 • Danışmanlık ve analiz paylaşımı

FG-019, FG-020, FG-021 · Önce P-02, 05

## P-12.1 • Veri ve iş kuralları

Çiftçi etkin ve onaylı mühendis seçsin, varsa yalnız kendi analizini ilişkilendirsin. Başlık 1–150, açıklama zorunlu. İlk durum bekliyor. Çiftçi beklerken iptal_edildi yapabilir. Atanan mühendis bekleyeni kabul_edildi veya reddedildi yapabilir. Karar gövdesi kabul boolean, yalnız rette red_nedeni zorunlu. Paylaşılmış analiz yalnız ilgili mühendis tarafından kabul_edildi veya tamamlandi durumunda okunur. Tavsiye için baslik ve tavsiye_metni al. Tek işlemde yanıtı kaydet, tamamlandi yap ve ilgili bildirimi yaz.

- `danismanlik_talepleri` — talep_id, ciftci_id, muhendis_id, analiz_id, baslik, aciklama, durum, red_nedeni, olusturma_tarihi, guncelleme_tarihi
- `uzman_tavsiyeleri` — tavsiye_id, talep_id, muhendis_id, baslik, tavsiye_metni, olusturma_tarihi, guncelleme_tarihi
- `bildirimler` — bildirim_id, kullanici_id, baslik, mesaj, bildirim_turu, okundu, olusturma_tarihi, okunma_tarihi

## P-12.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/danismanlik/muhendisler` | CIFTCI |
| POST | `/api/danismanlik` | CIFTCI |
| GET | `/api/danismanlik` | CIFTCI, MUHENDIS |
| GET | `/api/danismanlik/{no}` | CIFTCI, MUHENDIS |
| GET | `/api/danismanlik/{no}/analiz` | MUHENDIS |
| PATCH | `/api/danismanlik/{no}/karar` | MUHENDIS |
| PATCH | `/api/danismanlik/{no}/iptal` | CIFTCI |
| POST | `/api/danismanlik/{no}/tavsiye` | MUHENDIS |

İstek durumları bekliyor, kabul_edildi, reddedildi, iptal_edildi, tamamlandi. Tavsiye gövdesi {"baslik":"Yanıt","tavsiye_metni":"Analiz incelendi."}. Okuma çağrısına kullanıcı kimliğini istemciden alma.

**Örnek kullanım.** {"muhendis_id":7,"baslik":"Bahçe analizi","aciklama":"Raporu değerlendirir misiniz?","analiz_id":42} • Kabul {"kabul":true}. Ret {"kabul":false,"red_nedeni":"Uzmanlık alanım dışında"}.

## P-12.3 • Mobil davranış

Çiftçide yeni talep, mühendis seçimi, analiz seçimi, durum filtreleri ve detay oluştur. Mühendiste gelen, kabul edilen ve tamamlanan işlere geçiş, ret gerekçesi, analiz detayları ve tavsiye formu sun. Kayıt sonrası filtreyi elle değiştirme zorunluluğu olmasın.

## P-12.4 • Kabul ve teslim

**AC-12.Ü** — Başka mühendis analizi açamaz. Kabul öncesinde tavsiye yazılamaz. İkinci yanıt çift kayıt üretmez. Ret nedeni ve yanıt yalnız ilgili çiftçide görünür.

Şu hedefleri oluştur veya güncelle. `lib/screens/danismanlik` · `backend/services/danismanlik_servisi.py`

`backend/tests/test_danismanlik_servisi.py` içinde `test_yanit` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-13 • Yönetici ve mühendis başvuruları

FG-005, FG-024, FG-025 · Önce P-02

## P-13.1 • Veri ve iş kuralları

Yalnız ADMIN. Kullanıcı listesinde rol, aktif ve arama, başvurularda onay_durumu filtreleri sun. Durum değişikliğinde yalnız aktif boolean al. Kendi hesabını pasifleştirmeyi engelle. Aktiften pasife geçişte token_surumu artır. Bekleyen başvuruda onay veya 5–500 karakter red_nedeni ile ret uygula. Tekrarlanan kararı engelle.

- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `roller` — rol_id, rol_kodu, rol_adi, aciklama
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni

## P-13.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/admin/muhendis-basvurulari` | ADMIN |
| PATCH | `/api/admin/muhendis-basvurulari/{muhendis_id}/onayla` | ADMIN |
| PATCH | `/api/admin/muhendis-basvurulari/{muhendis_id}/reddet` | ADMIN |
| GET | `/api/admin/kullanicilar` | ADMIN |
| PATCH | `/api/admin/kullanicilar/{kullanici_id}/durum` | ADMIN |

Başvuru filtresi onay_durumu. Kullanıcı listesinde aktif, rol ve arama kullan. Kişisel bilgi içeren yanıtları hata günlüğüne dökme.

**Örnek kullanım.** {"aktif":false} • Ret {"red_nedeni":"Diploma bilgisi doğrulanamadı."}

## P-13.3 • Mobil davranış

İki ayrı listede ad, rol, durum ve arama sun. Başvuruda uzmanlık ve diploma numarasını incelet. Pasifleştirmeden önce adla onay sor. Karar sonrası listeleri ve özetleri güncelle. Şifre veya hash gösterme.

## P-13.4 • Kabul ve teslim

**AC-13.Ü** — Kendi hesabını kapatamaz. Yeniden etkinleştirilen kullanıcının eski tokenı geçersiz kalır. Onaylı mühendis yeni girişle erişir.

Şu hedefleri oluştur veya güncelle. `lib/screens/admin/kullanici_yonetimi_ekrani.dart` · `lib/screens/admin/muhendis_basvurulari_ekrani.dart` · `backend/routes/admin_routes.py`

`backend/tests/test_admin_api.py` içinde `test_eski_token_gecersiz_kalmali` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-14 • Mahsul ve fotoğraf yönetimi

FG-026 · Önce P-01, 02, 05

## P-14.1 • Veri ve iş kuralları

ADMIN listesinde q ve model=1 veya 0 filtrelerini destekle. Yeni ad 1–100, kod küçük harfle başlar ve a-z, 0-9, alt çizgiden oluşur, en çok 50. Açıklama en çok 2000. Aynı ad veya kodda 409. PUT sırasında kimlik, kod ve doğrudan dosya yolu kabul etme. model_destegi model.classes_ üyeliğidir. Base64 fotograf isteğe bağlıdır. En çok 5 MB ve 16 megapiksel sabit JPEG, PNG, WebP kabul et. Pillow ile doğrula, yönü düzelt, 1200 piksel kutusuna sığdır, metadata olmadan UUID adlı JPEG sakla. Veritabanı hatasında yeni dosyayı kaldır.

- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-14.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/admin/mahsuller` | ADMIN |
| POST | `/api/admin/mahsuller` | ADMIN |
| PUT | `/api/admin/mahsuller/{kimlik}` | ADMIN |

PUT tam ad ve açıklama taşır. fotograf isteğe bağlı base64 metindir. Form verisini JWT ile JSON olarak gönder. Sadece model filtresi 1 veya 0 kabul edilir.

**Örnek kullanım.** {"mahsul_kodu":"apricot","mahsul_adi":"Kayısı","aciklama":"Örnek kayıt"} → liste anahtarı mahsuller, kayıt anahtarı mahsul, hata anahtarı mesaj.

## P-14.3 • Mobil davranış

Toplam ve desteklenen sayısı, ad/kod arama, Tümü, Modelde ve Model dışında filtreleri, görselli satırlar ve düzenleme kalemi göster. Ekleme formunda galeri, kamera, önizleme ve seçimi geri alma sun. Yeni görsel yoksa ilk kayıtta assets/images/tarim.jpg, güncellemede eski görsel korunur. /static/mahsuller/ yollarını sunucudan aç. Kod açıklaması ve form alanları çakışmasın.

## P-14.4 • Kabul ve teslim

**AC-14.Ü** — Başlangıçta 22/22, ilk kayısı eklemesinde 23/22. Model dışı filtrede kayısı bulunur. JPEG açılıp kaydedilir. Bozuk görsel eski dosyayı değiştirmez.

Şu hedefleri oluştur veya güncelle. `lib/screens/admin/katalog_ekrani.dart` · `lib/services/katalog_api.dart` · `backend/routes/katalog.py`

`backend/tests/test_katalog.py` içinde `test_fotograf` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-15 • Bölgesel uyarılar

FG-027, FG-029 · Önce P-02, 04

## P-15.1 • Veri ve iş kuralları

ADMIN il ve geçerli ilçe veya tüm il için ilce=null seçer. seviye dusuk, orta, yuksek olabilir. Başlık 1–150, mesaj 1–1500. Bitiş Türkiye gününden önce olamaz. Güncellemede surum zorunlu ve artırılır. Silme ve okuma URL içinde sürüm taşır. Eski sürüm çakışmasında 409. Çiftçi bildirim izni ve aktif tarlanın il/ilçesine göre süresi dolmamış kayıtları görür. Aynı bölgede iki tarla tek uyarı üretmeli. Okuma kullanıcı ve sürüm bazındadır.

- `bolge_uyarilari` — id, admin_id, il, ilce, seviye, baslik, mesaj, bitis, surum, guncelleme
- `bolge_okumalari` — uyari_id, kullanici_id, surum
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi

## P-15.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/bolge-uyarilari` | ADMIN, CIFTCI |
| POST | `/api/bolge-uyarilari` | ADMIN |
| PUT | `/api/bolge-uyarilari/{no}` | ADMIN |
| DELETE | `/api/bolge-uyarilari/{no}/{surum}` | ADMIN |
| PATCH | `/api/bolge-uyarilari/{no}/{surum}/oku` | CIFTCI |

Güncelleme gövdesine surum ekle. Bölge için ilce anahtarı zorunludur, değeri null olabilir. Eski sürümde 409 döndür ve yeniden yüklet.

**Örnek kullanım.** {"il":"Malatya","ilce":"Darende","seviye":"yuksek","baslik":"Deneme","mesaj":"Test duyurusu","bitis":"2099-01-01"}

## P-15.3 • Mobil davranış

Admin listesinde etkin ve süresi geçmiş duyuruları ayır. Bölgeyi yayımdan önce onaylat. Çiftçide Yeni işareti, seviye, yer ve bitiş göster. Detay açıldığında doğru sürümü okundu yap. Silmeyi iptal edince kaydı koru.

## P-15.4 • Kabul ve teslim

**AC-15.Ü** — İlçe dışı kullanıcı duyuruyu görmez. Bir çiftçinin okuması diğerini etkilemez. Yeni sürüm tekrar okunmamış görünür.

Şu hedefleri oluştur veya güncelle. `lib/screens/admin/bolge_uyari_ekrani.dart` · `backend/routes/bolge_routes.py`

`backend/tests/test_bolge_api.py` içinde `test_yetki` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-16 • Başlangıç ve üç rolün ana ekranı

FG-001, FG-004, FG-006, FG-007, FG-020, FG-023 · Önce P-02–15

## P-16.1 • Veri ve iş kuralları

Başlangıçta tek bir oturum sorgusu ile kullanıcıyı çöz. CIFTCI, onaylı MUHENDIS ve ADMIN için ayrı menü ağacı oluştur. Bilinmeyen rolü varsayılan yönetici olarak açma. Aktif kullanıcı değişince IndexedStack dahil eski ekran durumunu at. Oturum kontrolü başarısızken özel veriyi gösterme.

- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `roller` — rol_id, rol_kodu, rol_adi, aciklama
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni

## P-16.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| POST | `/api/kimlik/kayit` | Açık |
| POST | `/api/kimlik/giris` | Açık |
| GET | `/api/kimlik/oturum` | Oturum |
| POST | `/api/kimlik/cikis` | Oturum |

Panel seçimi için mevcut oturum sözleşmesini kullan. Yeni bir rol tablosu veya ikinci giriş API’si oluşturma.

**Örnek kullanım.** Kayıtlı token → /api/kimlik/oturum → sunucudaki kullanıcı rolü → tek ana ekran. Çıkış → giriş. Aynı cihazda farklı kullanıcı ile devam et.

## P-16.3 • Mobil davranış

Çiftçi alt menüsünde Ana sayfa, Tarlalarım, Takvim ve Ayarlar sırası korunsun. Ana sayfada ad, hava, riskler ve tarım araçları olsun. Mühendiste 700 pikselden dar ekranda iki, genişte üç sütunlu görev kartları kullan. Talepler, kabul edilenler, tamamlananlar, rehber, bildirim ve profili aç. Admin panelinde başvuru, kullanıcı, katalog, rehber onayı, bölgesel uyarı, istatistik ve profil kartları olsun. Yardım, hakkında, lisans ve çıkış yollarını ekle. FG-020 ve FG-023 için hedef sürümde bekleyen işler ile özet sayıları doğrudan göster.

## P-16.4 • Kabul ve teslim

**AC-16.Ü** — Çiftçi yönetim kartı göremez. Onaysız mühendis paneli açamaz. Admin toplamları ayrı sayfadan da açabilir. Geri tuşu önceki hesaba dönmez.

Şu hedefleri oluştur veya güncelle. `lib/screens/ana_ekran.dart` · `lib/screens/ana_sayfa.dart` · `lib/screens/admin/admin_ana_ekrani.dart` · `lib/screens/muhendis/muhendis_ana_ekrani.dart`

`backend/tests/test_kimlik_api.py` içinde `test_muhendis_onay_bekliyor` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-17 • Yönetici istatistikleri

FG-023 · Önce P-13, 14

## P-17.1 • Veri ve iş kuralları

Admin için salt okunur sayaçları alt sorgularla say. Çoklu JOIN kaynaklı satır tekrarı oluşturma. Profil sayısı ile aktiflik durumunu ayır. Özel kayıtları veya kimlik bilgilerini döndürme. API verisindeki toplam_mahsul tüm katalogdur, modeldeki sınıf sayısı değildir.

- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu
- `ciftciler` — kullanici_id, il, ilce
- `ziraat_muhendisleri` — kullanici_id, uzmanlik_alani, diploma_numarasi, onay_durumu, onaylayan_id, onay_tarihi, red_nedeni
- `tarlalar` — tarla_id, kullanici_id, mahsul_id, tarla_adi, il, ilce, alan_dekar, aciklama, aktif, olusturma_tarihi, guncelleme_tarihi
- `toprak_analizleri` — analiz_id, kullanici_id, tarla_id, azot, fosfor, potasyum, sicaklik, nem, ph, yagis, algoritma, analiz_turu, analiz_tarihi
- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif
- `danismanlik_talepleri` — talep_id, ciftci_id, muhendis_id, analiz_id, baslik, aciklama, durum, red_nedeni, olusturma_tarihi, guncelleme_tarihi

## P-17.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/admin/istatistikler` | ADMIN |

veri içinde toplam_kullanici, aktif_kullanici, pasif_kullanici, toplam_ciftci, toplam_muhendis, bekleyen_basvuru, toplam_tarla, toplam_analiz, toplam_mahsul, toplam_danismanlik ve karar sayaçlarını taşı.

**Örnek kullanım.** İki çiftçi, bir mühendis ve bir admin bulunan test ortamında toplam 4. Bir hesabı pasifleştirince genel toplam 4 kalır, aktif bir azalır.

## P-17.3 • Mobil davranış

Başlık altında kullanıcı özeti, aktif ve pasif hesaplar, çiftçi ve mühendis sayıları, bekleyen/onaylı/reddedilen başvurular, tarla, analiz, katalog ve danışmanlık sayıları göster. Yenilemede önceki veriyi hatadan ayır. Toplam sıfırsa oran hesabı sıfıra bölünmemeli.

## P-17.4 • Kabul ve teslim

**AC-17.Ü** — Başvuru onayı bekleyen sayısını bir azaltır. Yeni katalog kaydı 22 olan toplamı 23 yapar. Sabit veri dışında 22 değerini bekleyen test kullanma.

Şu hedefleri oluştur veya güncelle. `lib/screens/admin/sistem_istatistikleri_ekrani.dart` · `backend/repositories/admin_repository.py`

`backend/tests/test_admin_api.py` içinde `test_sistem_istatistikleri` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-18 • Bildirimler ve tercihler

FG-006, FG-027, FG-028, FG-029 · Önce P-03, 08, 10, 12, 15

## P-18.1 • Veri ve iş kuralları

Önce profil bildirim_izni değerini oku. Kapalıysa özel kaynakları çekme. Çiftçi ve mühendis için danışmanlık bildirimlerini yükle. Yalnız çiftçide ayrıca bölge, takvim ve sulamayı birbirinden bağımsız getir. Danışmanlıkta bildirim_id, bölgesel uyarıda id ve surum ile okuma kaydet. Görev tamamlamayı bildirim okumayla karıştırma.

- `bildirimler` — bildirim_id, kullanici_id, baslik, mesaj, bildirim_turu, okundu, olusturma_tarihi, okunma_tarihi
- `bolge_okumalari` — uyari_id, kullanici_id, surum
- `tarim_takvimi` — etkinlik_id, kullanici_id, tarla_id, baslik, etkinlik_turu, aciklama, baslangic_tarihi, bitis_tarihi, tamamlandi, hatirlatma_aktif, hatirlatma_zamani, olusturma_tarihi, guncelleme_tarihi
- `sulama_planlari` — plan_id, kullanici_id, tarla_id, mahsul_id, toprak_nemi, sicaklik, beklenen_yagis, sulama_gerekli, onerilen_su_litre, planlanan_tarih, oneri_metni, durum, olusturma_tarihi, guncelleme_tarihi
- `kullanicilar` — kullanici_id, ad, soyad, eposta, sifre_hash, telefon, aktif, olusturma_tarihi, rol_id, bildirim_izni, guncelleme_tarihi, token_surumu

## P-18.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/profil` | Oturum |
| PATCH | `/api/profil` | Oturum |
| GET | `/api/danismanlik/bildirimler` | CIFTCI, MUHENDIS |
| PATCH | `/api/danismanlik/bildirimler/{no}/oku` | CIFTCI, MUHENDIS |
| GET | `/api/bolge-uyarilari` | ADMIN, CIFTCI |
| PATCH | `/api/bolge-uyarilari/{no}/{surum}/oku` | CIFTCI |

Danışmanlık ve bölge bildirimlerini ayrı kimliklerle güncelle. Uygulama tercihi ile işletim sistemi iznini birbirine bağlama.

**Örnek kullanım.** PATCH /api/profil {"bildirim_izni":true} ardından GET /api/danismanlik/bildirimler. Bu kapsam uygulama içi bildirimdir. İşletim sistemi push servisi gerekmez.

## P-18.3 • Mobil davranış

Profilde izin anahtarı ve değişiklik kaydet düğmesi olsun. Kapalı izin, bağlantı sorunu ve boş liste görünümlerini ayır. Yeni satırları metinle ayırt et. Danışmanlık satırını ilgili ekrana, uyarıyı detaya, görevi takvime bağla. Başarılı okuma sonrası geri dönüşte listeyi yenile. Admin için duyuru yönetimi P-15 kapsamındadır.

## P-18.4 • Kabul ve teslim

**AC-18.Ü** — Bir sağlayıcı arızalandığında diğer sonuçlar kalır. İzin hesap bazında korunur. Başka kullanıcının bildirimi okundu yapılamaz.

Şu hedefleri oluştur veya güncelle. `lib/screens/bildirimler_ekrani.dart` · `lib/screens/profil/bildirim_ayarlari_ekrani.dart`

`backend/tests/test_danismanlik_api.py` içinde `test_bildirim_yetki` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


# P-19 • Test, kalite ve yeniden üretim

FG-001, FG-006, FG-019, FG-021, FG-023, FG-027, FG-029 · Önce P-01–18

## P-19.1 • Veri ve iş kuralları

Her modül için geçerli örnek, sınır, bozuk veri, yanlış rol ve gerekiyorsa ikinci kayıt sahibiyle test yaz. pytest ile gerçek PostgreSQL kullanan testlerde önce current_database() değerinin akilli_tarim_test olduğunu doğrula. Sahte dış servis ile canlı ağ testini ayır. Gerçek kullanıcının verisini değiştirme. Tüm test adlarını ilgili AC ile eşle.



## P-19.2 • Servis sözleşmesi



Yalnız test çıktıları ve gözlenen kanıtları raporla. Bu aşama yeni bir HTTP uç noktası gerektirmez.

**Örnek kullanım.** python -m pytest tests -q komutunu backend içinde, flutter analyze ve flutter test komutlarını proje kökünde çalıştır. Ayrı aşamada gerçek Android cihaz veya emülatörle bağlantıyı doğrula.

## P-19.3 • Mobil davranış

Flutter testlerinde yükleniyor, boş, hata, yeniden deneme ve başarılı durumları kontrol et. 360 ve 800 mantıksal piksel genişlikte, büyütülmüş yazıda ve klavye açıkken kayıt düğmesini sınayarak taşmaları düzelt. Cihazda çiftçi → mühendis → admin geçişlerini ve yeniden başlatmayı kaydet.

## P-19.4 • Kabul ve teslim

**AC-19.Ü** — Her çalıştırma için tarih, commit, ortam, test sayısı, başarısız ve atlanan testler ile kanıtı yaz. Çalışmayan komuta başarı yazma. Sıfırdan üretilen uygulamayı ölçüm formuyla karşılaştır.

Şu hedefleri oluştur veya güncelle. `backend/tests` · `test` · `integration_test/backend_baglanti_test.dart`

`backend/tests/test_veritabani.py` içinde `test_02_tablo_sayisi` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.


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



# Bağımsız yeniden üretim kontrolü

Amaç aynı iş akışlarını gözleyebilmek. Bu önerilen iç kontrol ölçeğidir. Öğretmenin resmî puanlama anahtarı değildir. Kod satırlarının benzerliğini veya akademik notu ölçmez.

Boş bir dizin ve yeni bir oturum kullanın. Yalnızca üretim metnini ve sağlanan kaynak verilerini verin. Orijinal Dart veya Python dosyalarını göstermeyin. Sağlanan veri ve destekleri günlüğe yazın. Her satırda dört ayrı deney vardır. Her başarılı deney 1,25 puan getirir. Gösterilmeyen, başarısız veya engellenen adım puan almaz. 64/80 deney hedefi 80 puandır. Eksik yetki denetimi, kullanıcılar arası veri sızıntısı veya kalıcı kayıt olmaması durumunda puana bakılmadan teslimi durdurun.

| No | Konu | Deney 1 | Deney 2 | Deney 3 | Deney 4 |
|---|---|---|---|---|---|
| 1 | Kurulum | Boş şema kurulur | 21 tablo bulunur | Üç rol eklenir | 22 temel kod doğrulanır |
| 2 | Kayıt | Çiftçi açılır | Mühendis bekler | Admin kaydı reddedilir | Aynı e-posta engellenir |
| 3 | Oturum | Başarılı giriş | Yanlış şifre reddi | Yeniden açılışta oturum | Çıkış sonrası token reddi |
| 4 | Profil | Ad güncellenir | Rol değişmez | Yanlış eski parola reddi | Doğru parola değişiminde tekrar giriş |
| 5 | Tarla | Kayıt eklenir | Alan düzenlenir | Silinen listeden çıkar | İkinci kullanıcı erişemez |
| 6 | Tahmin | Yedi değer alınır | Gerçek model çalışır | Skorlar sıralanır | pH 15 reddedilir |
| 7 | Uygunluk | Seçim zorunlu | Model dışı kod engellenir | Alternatiften seçilen çıkar | Geçmişten detay okunur |
| 8 | Rehber | Mühendis taslağı | Admin onayı | Ret gerekçesi görünür | Onaysız metin çiftçiden gizlenir |
| 9 | Hava | İlçe seçilir | Tarla konumu gelir | Don eşiği çalışır | Ağ kesintisi görünür |
| 10 | Takvim | Etkinlik kaydı | Ters tarih reddi | Tamamlama korunur | Silme iptali kaydı korur |
| 11 | Finans | Gelir eklenir | Gider düzenlenir | Filtreler özetle eşleşir | Negatif tutar reddi |
| 12 | Sulama | Tarla değişimi | Eşik hesabı | Soğukta plan yok | Plan kapanır |
| 13 | Besin | Birimler görünür | Sınır değerleri doğru | Genel ve bahçe ayrılır | Eski sonuç okunur |
| 14 | Danışmanlık | Talep açılır | Sadece atanan okur | Mühendis yanıtlar | Çiftçi sonucu görür |
| 15 | Admin | Onay verir | Gerekçeli ret verir | Hesabı kapatır | Kendi hesabını kapatamaz |
| 16 | Katalog | Kayısı eklenir | Fotoğraf yeniden açılır | Kod değişmez | Model filtresi çalışır |
| 17 | Uyarı | İlçe eşleşir | Süresi dolan gizlenir | Okuma kişiseldir | Yeni sürüm tekrar görünür |
| 18 | Paneller | Çiftçi menüsü | Mühendis talepleri | Admin özetleri | Yetkisiz istatistik reddi |
| 19 | Bildirim | Tercih korunur | Okuma kaydı | Detay açılır | Kısmi hata diğerlerini silmez |
| 20 | Teslim | Android cihazda açılır | Küçük ekranda taşmaz | Uzak HTTPS kaydı | Yeniden girişte kayıt okunur |

Kayıt biçimi her deney için numara, beklenen, gözlenen, cihaz, sürüm, kanıt ve sonuçtur. Örnek kayıt numarası 14.3. Henüz bağımsız üretim ve karşılaştırma yapılmadı. Başlangıç puanı atanmadı.


# PostgreSQL 15 • Kurulum sözleşmesi

Bu ek sadece boş veritabanı içindir. İlk 19 tablodan sonra bölgesel uyarı ve okuma tablolarını oluştur. Anahtarları, kimlik sütunlarını, indeksleri, CHECK ve silme kurallarını koru. Üç rol ve 22 model mahsulü başlangıç verisidir. Hesap veya parola ekleme. Kurulu veritabanına bu bloğu ikinci kez uygulama.

```sql
SET search_path TO public;
CREATE TABLE besin_degerlendirmeleri (
    degerlendirme_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    mahsul_id integer NOT NULL,
    azot double precision NOT NULL,
    fosfor double precision NOT NULL,
    potasyum double precision NOT NULL,
    azot_durumu character varying(10) NOT NULL,
    fosfor_durumu character varying(10) NOT NULL,
    potasyum_durumu character varying(10) NOT NULL,
    oneri_metni text NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT besin_degerlendirmeleri_azot_check CHECK (((azot >= (0)::double precision) AND (azot < 'Infinity'::double precision))),
    CONSTRAINT besin_degerlendirmeleri_azot_durumu_check CHECK (((azot_durumu)::text = ANY ((ARRAY['dusuk'::character varying, 'yeterli'::character varying, 'yuksek'::character varying])::text[]))),
    CONSTRAINT besin_degerlendirmeleri_fosfor_check CHECK (((fosfor >= (0)::double precision) AND (fosfor < 'Infinity'::double precision))),
    CONSTRAINT besin_degerlendirmeleri_fosfor_durumu_check CHECK (((fosfor_durumu)::text = ANY ((ARRAY['dusuk'::character varying, 'yeterli'::character varying, 'yuksek'::character varying])::text[]))),
    CONSTRAINT besin_degerlendirmeleri_potasyum_check CHECK (((potasyum >= (0)::double precision) AND (potasyum < 'Infinity'::double precision))),
    CONSTRAINT besin_degerlendirmeleri_potasyum_durumu_check CHECK (((potasyum_durumu)::text = ANY ((ARRAY['dusuk'::character varying, 'yeterli'::character varying, 'yuksek'::character varying])::text[])))
);
ALTER TABLE besin_degerlendirmeleri ALTER COLUMN degerlendirme_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME besin_degerlendirmeleri_degerlendirme_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE bildirimler (
    bildirim_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    baslik character varying(150) NOT NULL,
    mesaj text NOT NULL,
    bildirim_turu character varying(30) NOT NULL,
    okundu boolean DEFAULT false NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    okunma_tarihi timestamp with time zone,
    CONSTRAINT bildirimler_bildirim_turu_check CHECK (((bildirim_turu)::text = ANY ((ARRAY['sistem'::character varying, 'danismanlik'::character varying, 'uzman_tavsiyesi'::character varying, 'muhendis_onayi'::character varying, 'mahsul_rehberi'::character varying, 'tarim_takvimi'::character varying, 'tarimsal_uyari'::character varying, 'sulama'::character varying])::text[]))),
    CONSTRAINT bildirimler_check CHECK ((((okundu = true) AND (okunma_tarihi IS NOT NULL)) OR ((okundu = false) AND (okunma_tarihi IS NULL))))
);
ALTER TABLE bildirimler ALTER COLUMN bildirim_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME bildirimler_bildirim_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE ciftciler (
    kullanici_id integer NOT NULL,
    il character varying(50) NOT NULL,
    ilce character varying(50) NOT NULL
);
CREATE TABLE danismanlik_talepleri (
    talep_id integer NOT NULL,
    ciftci_id integer NOT NULL,
    muhendis_id integer NOT NULL,
    analiz_id integer,
    baslik character varying(150) NOT NULL,
    aciklama text NOT NULL,
    durum character varying(20) DEFAULT 'bekliyor'::character varying NOT NULL,
    red_nedeni text,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT danismanlik_talepleri_check CHECK ((((durum)::text <> 'reddedildi'::text) OR ((red_nedeni IS NOT NULL) AND (length(TRIM(BOTH FROM red_nedeni)) > 0)))),
    CONSTRAINT danismanlik_talepleri_durum_check CHECK (((durum)::text = ANY ((ARRAY['bekliyor'::character varying, 'kabul_edildi'::character varying, 'reddedildi'::character varying, 'tamamlandi'::character varying, 'iptal_edildi'::character varying])::text[])))
);
ALTER TABLE danismanlik_talepleri ALTER COLUMN talep_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME danismanlik_talepleri_talep_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE gelir_gider (
    kayit_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    islem_turu character varying(10) NOT NULL,
    kategori character varying(30) NOT NULL,
    tutar numeric(14,2) NOT NULL,
    aciklama text,
    islem_tarihi date NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT gelir_gider_check CHECK (((((islem_turu)::text = 'gelir'::text) AND ((kategori)::text = ANY ((ARRAY['mahsul_satisi'::character varying, 'devlet_destegi'::character varying, 'diger_gelir'::character varying])::text[]))) OR (((islem_turu)::text = 'gider'::text) AND ((kategori)::text = ANY ((ARRAY['tohum'::character varying, 'gubre'::character varying, 'ilac'::character varying, 'sulama'::character varying, 'yakit'::character varying, 'iscilik'::character varying, 'ekipman'::character varying, 'diger_gider'::character varying])::text[]))))),
    CONSTRAINT gelir_gider_islem_turu_check CHECK (((islem_turu)::text = ANY ((ARRAY['gelir'::character varying, 'gider'::character varying])::text[]))),
    CONSTRAINT gelir_gider_tutar_check CHECK (((tutar > (0)::numeric) AND (tutar <> 'NaN'::numeric)))
);
ALTER TABLE gelir_gider ALTER COLUMN kayit_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME gelir_gider_kayit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE iptal_edilen_tokenlar (
    iptal_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    jti character varying(36) NOT NULL,
    iptal_nedeni character varying(30) NOT NULL,
    iptal_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sona_erme_tarihi timestamp with time zone NOT NULL,
    CONSTRAINT iptal_edilen_tokenlar_iptal_nedeni_check CHECK (((iptal_nedeni)::text = ANY ((ARRAY['cikis'::character varying, 'guvenlik'::character varying, 'sifre_degisikligi'::character varying])::text[])))
);
ALTER TABLE iptal_edilen_tokenlar ALTER COLUMN iptal_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME iptal_edilen_tokenlar_iptal_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE kullanicilar (
    kullanici_id integer NOT NULL,
    ad character varying(50) NOT NULL,
    soyad character varying(50) NOT NULL,
    eposta character varying(150) NOT NULL,
    sifre_hash text NOT NULL,
    telefon character varying(20) NOT NULL,
    aktif boolean DEFAULT true NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    rol_id integer NOT NULL,
    bildirim_izni boolean DEFAULT true NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    token_surumu integer DEFAULT 1 NOT NULL,
    CONSTRAINT kullanicilar_token_surumu_check CHECK ((token_surumu > 0))
);
ALTER TABLE kullanicilar ALTER COLUMN kullanici_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME kullanicilar_kullanici_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE mahsul_degerlendirmeleri (
    degerlendirme_id integer NOT NULL,
    analiz_id integer NOT NULL,
    secilen_mahsul_id integer NOT NULL,
    model_skoru numeric(5,2) NOT NULL,
    durum character varying(20) NOT NULL,
    uyari boolean DEFAULT false NOT NULL,
    mesaj text NOT NULL,
    CONSTRAINT mahsul_degerlendirmeleri_durum_check CHECK (((durum)::text = ANY ((ARRAY['yuksek'::character varying, 'orta'::character varying, 'dusuk'::character varying])::text[]))),
    CONSTRAINT mahsul_degerlendirmeleri_model_skoru_check CHECK (((model_skoru >= (0)::numeric) AND (model_skoru <= (100)::numeric)))
);
ALTER TABLE mahsul_degerlendirmeleri ALTER COLUMN degerlendirme_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME mahsul_degerlendirmeleri_degerlendirme_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE mahsul_onerileri (
    oneri_id integer NOT NULL,
    analiz_id integer NOT NULL,
    mahsul_id integer NOT NULL,
    skor numeric(5,2) NOT NULL,
    sira integer NOT NULL,
    CONSTRAINT mahsul_onerileri_sira_check CHECK ((sira > 0)),
    CONSTRAINT mahsul_onerileri_skor_check CHECK (((skor >= (0)::numeric) AND (skor <= (100)::numeric)))
);
ALTER TABLE mahsul_onerileri ALTER COLUMN oneri_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME mahsul_onerileri_oneri_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE mahsul_rehberleri (
    rehber_id integer NOT NULL,
    mahsul_id integer NOT NULL,
    muhendis_id integer NOT NULL,
    baslik character varying(150) NOT NULL,
    ekim_bilgisi text NOT NULL,
    hasat_bilgisi text NOT NULL,
    sulama_bilgisi text NOT NULL,
    toprak_gereksinimi text NOT NULL,
    gubreleme_bilgisi text,
    hastalik_ve_zararlilar text,
    genel_aciklama text,
    kaynaklar text NOT NULL,
    onay_durumu character varying(20) DEFAULT 'taslak'::character varying NOT NULL,
    onaylayan_id integer,
    onay_tarihi timestamp with time zone,
    red_nedeni text,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT mahsul_rehberleri_check CHECK ((((onay_durumu)::text <> 'reddedildi'::text) OR ((red_nedeni IS NOT NULL) AND (length(TRIM(BOTH FROM red_nedeni)) > 0)))),
    CONSTRAINT mahsul_rehberleri_check1 CHECK ((((onay_durumu)::text <> ALL ((ARRAY['onaylandi'::character varying, 'reddedildi'::character varying])::text[])) OR ((onaylayan_id IS NOT NULL) AND (onay_tarihi IS NOT NULL)))),
    CONSTRAINT mahsul_rehberleri_onay_durumu_check CHECK (((onay_durumu)::text = ANY ((ARRAY['taslak'::character varying, 'bekliyor'::character varying, 'onaylandi'::character varying, 'reddedildi'::character varying])::text[])))
);
ALTER TABLE mahsul_rehberleri ALTER COLUMN rehber_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME mahsul_rehberleri_rehber_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE mahsuller (
    mahsul_id integer NOT NULL,
    mahsul_kodu character varying(50) NOT NULL,
    mahsul_adi character varying(100) NOT NULL,
    aciklama text,
    gorsel_yolu character varying(255) NOT NULL,
    aktif boolean DEFAULT true NOT NULL
);
ALTER TABLE mahsuller ALTER COLUMN mahsul_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME mahsuller_mahsul_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE roller (
    rol_id integer NOT NULL,
    rol_kodu character varying(20) NOT NULL,
    rol_adi character varying(50) NOT NULL,
    aciklama text,
    CONSTRAINT roller_rol_kodu_check CHECK (((rol_kodu)::text = ANY ((ARRAY['CIFTCI'::character varying, 'MUHENDIS'::character varying, 'ADMIN'::character varying])::text[])))
);
ALTER TABLE roller ALTER COLUMN rol_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME roller_rol_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE sulama_planlari (
    plan_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer NOT NULL,
    mahsul_id integer NOT NULL,
    toprak_nemi double precision NOT NULL,
    sicaklik double precision NOT NULL,
    beklenen_yagis double precision NOT NULL,
    sulama_gerekli boolean NOT NULL,
    onerilen_su_litre numeric(14,2) NOT NULL,
    planlanan_tarih date NOT NULL,
    oneri_metni text NOT NULL,
    durum character varying(20) DEFAULT 'planlandi'::character varying NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT sulama_planlari_beklenen_yagis_check CHECK (((beklenen_yagis >= (0)::double precision) AND (beklenen_yagis < 'Infinity'::double precision))),
    CONSTRAINT sulama_planlari_check CHECK (((sulama_gerekli = true) OR (onerilen_su_litre = (0)::numeric))),
    CONSTRAINT sulama_planlari_durum_check CHECK (((durum)::text = ANY ((ARRAY['planlandi'::character varying, 'tamamlandi'::character varying, 'iptal_edildi'::character varying])::text[]))),
    CONSTRAINT sulama_planlari_onerilen_su_litre_check CHECK (((onerilen_su_litre >= (0)::numeric) AND (onerilen_su_litre <> 'NaN'::numeric))),
    CONSTRAINT sulama_planlari_sicaklik_check CHECK (((sicaklik > '-Infinity'::double precision) AND (sicaklik < 'Infinity'::double precision))),
    CONSTRAINT sulama_planlari_toprak_nemi_check CHECK (((toprak_nemi >= (0)::double precision) AND (toprak_nemi <= (100)::double precision)))
);
ALTER TABLE sulama_planlari ALTER COLUMN plan_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME sulama_planlari_plan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE tarim_takvimi (
    etkinlik_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    baslik character varying(150) NOT NULL,
    etkinlik_turu character varying(30) NOT NULL,
    aciklama text,
    baslangic_tarihi date NOT NULL,
    bitis_tarihi date,
    tamamlandi boolean DEFAULT false NOT NULL,
    hatirlatma_aktif boolean DEFAULT false NOT NULL,
    hatirlatma_zamani timestamp with time zone,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT tarim_takvimi_check CHECK (((bitis_tarihi IS NULL) OR (bitis_tarihi >= baslangic_tarihi))),
    CONSTRAINT tarim_takvimi_check1 CHECK ((((hatirlatma_aktif = true) AND (hatirlatma_zamani IS NOT NULL)) OR ((hatirlatma_aktif = false) AND (hatirlatma_zamani IS NULL)))),
    CONSTRAINT tarim_takvimi_etkinlik_turu_check CHECK (((etkinlik_turu)::text = ANY ((ARRAY['ekim'::character varying, 'hasat'::character varying, 'sulama'::character varying, 'gubreleme'::character varying, 'ilaclama'::character varying, 'bakim'::character varying, 'diger'::character varying])::text[])))
);
ALTER TABLE tarim_takvimi ALTER COLUMN etkinlik_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME tarim_takvimi_etkinlik_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE tarimsal_uyarilar (
    uyari_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    uyari_turu character varying(30) NOT NULL,
    risk_seviyesi character varying(10) NOT NULL,
    il character varying(50) NOT NULL,
    ilce character varying(50),
    olculen_deger double precision NOT NULL,
    esik_deger double precision NOT NULL,
    birim character varying(20) NOT NULL,
    veri_kaynagi character varying(100) NOT NULL,
    baslik character varying(150) NOT NULL,
    mesaj text NOT NULL,
    baslangic_zamani timestamp with time zone NOT NULL,
    bitis_zamani timestamp with time zone NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT tarimsal_uyarilar_check CHECK ((bitis_zamani > baslangic_zamani)),
    CONSTRAINT tarimsal_uyarilar_esik_deger_check CHECK (((esik_deger > '-Infinity'::double precision) AND (esik_deger < 'Infinity'::double precision))),
    CONSTRAINT tarimsal_uyarilar_olculen_deger_check CHECK (((olculen_deger > '-Infinity'::double precision) AND (olculen_deger < 'Infinity'::double precision))),
    CONSTRAINT tarimsal_uyarilar_risk_seviyesi_check CHECK (((risk_seviyesi)::text = ANY ((ARRAY['dusuk'::character varying, 'orta'::character varying, 'yuksek'::character varying])::text[]))),
    CONSTRAINT tarimsal_uyarilar_uyari_turu_check CHECK (((uyari_turu)::text = ANY ((ARRAY['don'::character varying, 'yuksek_sicaklik'::character varying, 'yogun_yagis'::character varying])::text[])))
);
ALTER TABLE tarimsal_uyarilar ALTER COLUMN uyari_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME tarimsal_uyarilar_uyari_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE tarlalar (
    tarla_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    mahsul_id integer,
    tarla_adi character varying(100) NOT NULL,
    il character varying(50) NOT NULL,
    ilce character varying(50),
    alan_dekar numeric(12,2) NOT NULL,
    aciklama text,
    aktif boolean DEFAULT true NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT tarlalar_alan_dekar_check CHECK ((alan_dekar > (0)::numeric))
);
ALTER TABLE tarlalar ALTER COLUMN tarla_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME tarlalar_tarla_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE toprak_analizleri (
    analiz_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    azot double precision NOT NULL,
    fosfor double precision NOT NULL,
    potasyum double precision NOT NULL,
    sicaklik double precision NOT NULL,
    nem double precision NOT NULL,
    ph double precision NOT NULL,
    yagis double precision NOT NULL,
    algoritma character varying(100) NOT NULL,
    analiz_turu character varying(30) NOT NULL,
    analiz_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT toprak_analizleri_analiz_turu_check CHECK (((analiz_turu)::text = ANY ((ARRAY['toprak_analizi'::character varying, 'mahsul_kontrolu'::character varying])::text[]))),
    CONSTRAINT toprak_analizleri_azot_check CHECK (((azot >= (0)::double precision) AND (azot < 'Infinity'::double precision))),
    CONSTRAINT toprak_analizleri_fosfor_check CHECK (((fosfor >= (0)::double precision) AND (fosfor < 'Infinity'::double precision))),
    CONSTRAINT toprak_analizleri_nem_check CHECK (((nem >= (0)::double precision) AND (nem <= (100)::double precision))),
    CONSTRAINT toprak_analizleri_ph_check CHECK (((ph >= (0)::double precision) AND (ph <= (14)::double precision))),
    CONSTRAINT toprak_analizleri_potasyum_check CHECK (((potasyum >= (0)::double precision) AND (potasyum < 'Infinity'::double precision))),
    CONSTRAINT toprak_analizleri_sicaklik_check CHECK (((sicaklik > '-Infinity'::double precision) AND (sicaklik < 'Infinity'::double precision))),
    CONSTRAINT toprak_analizleri_yagis_check CHECK (((yagis >= (0)::double precision) AND (yagis < 'Infinity'::double precision)))
);
ALTER TABLE toprak_analizleri ALTER COLUMN analiz_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME toprak_analizleri_analiz_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE uzman_tavsiyeleri (
    tavsiye_id integer NOT NULL,
    talep_id integer NOT NULL,
    muhendis_id integer NOT NULL,
    baslik character varying(150) NOT NULL,
    tavsiye_metni text NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT uzman_tavsiyeleri_baslik_check CHECK ((length(TRIM(BOTH FROM baslik)) > 0)),
    CONSTRAINT uzman_tavsiyeleri_tavsiye_metni_check CHECK ((length(TRIM(BOTH FROM tavsiye_metni)) > 0))
);
ALTER TABLE uzman_tavsiyeleri ALTER COLUMN tavsiye_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME uzman_tavsiyeleri_tavsiye_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE ziraat_muhendisleri (
    kullanici_id integer NOT NULL,
    uzmanlik_alani character varying(150) NOT NULL,
    diploma_numarasi character varying(50) NOT NULL,
    onay_durumu character varying(20) DEFAULT 'bekliyor'::character varying NOT NULL,
    onaylayan_id integer,
    onay_tarihi timestamp with time zone,
    red_nedeni text,
    CONSTRAINT ziraat_muhendisleri_check CHECK ((((onay_durumu)::text <> 'reddedildi'::text) OR ((red_nedeni IS NOT NULL) AND (length(TRIM(BOTH FROM red_nedeni)) > 0)))),
    CONSTRAINT ziraat_muhendisleri_check1 CHECK ((((onay_durumu)::text = 'bekliyor'::text) OR ((onaylayan_id IS NOT NULL) AND (onay_tarihi IS NOT NULL)))),
    CONSTRAINT ziraat_muhendisleri_onay_durumu_check CHECK (((onay_durumu)::text = ANY ((ARRAY['bekliyor'::character varying, 'onaylandi'::character varying, 'reddedildi'::character varying])::text[])))
);
ALTER TABLE ONLY besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_pkey PRIMARY KEY (degerlendirme_id);
ALTER TABLE ONLY bildirimler
    ADD CONSTRAINT bildirimler_pkey PRIMARY KEY (bildirim_id);
ALTER TABLE ONLY ciftciler
    ADD CONSTRAINT ciftciler_pkey PRIMARY KEY (kullanici_id);
ALTER TABLE ONLY danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_pkey PRIMARY KEY (talep_id);
ALTER TABLE ONLY gelir_gider
    ADD CONSTRAINT gelir_gider_pkey PRIMARY KEY (kayit_id);
ALTER TABLE ONLY iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_jti_key UNIQUE (jti);
ALTER TABLE ONLY iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_pkey PRIMARY KEY (iptal_id);
ALTER TABLE ONLY kullanicilar
    ADD CONSTRAINT kullanicilar_eposta_key UNIQUE (eposta);
ALTER TABLE ONLY kullanicilar
    ADD CONSTRAINT kullanicilar_pkey PRIMARY KEY (kullanici_id);
ALTER TABLE ONLY mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_analiz_id_key UNIQUE (analiz_id);
ALTER TABLE ONLY mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_pkey PRIMARY KEY (degerlendirme_id);
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_mahsul_id_key UNIQUE (analiz_id, mahsul_id);
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_sira_key UNIQUE (analiz_id, sira);
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_pkey PRIMARY KEY (oneri_id);
ALTER TABLE ONLY mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_pkey PRIMARY KEY (rehber_id);
ALTER TABLE ONLY mahsuller
    ADD CONSTRAINT mahsuller_mahsul_kodu_key UNIQUE (mahsul_kodu);
ALTER TABLE ONLY mahsuller
    ADD CONSTRAINT mahsuller_pkey PRIMARY KEY (mahsul_id);
ALTER TABLE ONLY roller
    ADD CONSTRAINT roller_pkey PRIMARY KEY (rol_id);
ALTER TABLE ONLY roller
    ADD CONSTRAINT roller_rol_kodu_key UNIQUE (rol_kodu);
ALTER TABLE ONLY sulama_planlari
    ADD CONSTRAINT sulama_planlari_pkey PRIMARY KEY (plan_id);
ALTER TABLE ONLY tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_pkey PRIMARY KEY (etkinlik_id);
ALTER TABLE ONLY tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_kullanici_id_tarla_id_uyari_turu_baslangi_key UNIQUE NULLS NOT DISTINCT (kullanici_id, tarla_id, uyari_turu, baslangic_zamani);
ALTER TABLE ONLY tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_pkey PRIMARY KEY (uyari_id);
ALTER TABLE ONLY tarlalar
    ADD CONSTRAINT tarlalar_pkey PRIMARY KEY (tarla_id);
ALTER TABLE ONLY toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_pkey PRIMARY KEY (analiz_id);
ALTER TABLE ONLY uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_pkey PRIMARY KEY (tavsiye_id);
ALTER TABLE ONLY ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_diploma_numarasi_key UNIQUE (diploma_numarasi);
ALTER TABLE ONLY ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_pkey PRIMARY KEY (kullanici_id);
CREATE INDEX idx_analizler_kullanici_tarih ON toprak_analizleri USING btree (kullanici_id, analiz_tarihi DESC);
CREATE INDEX idx_analizler_tarla ON toprak_analizleri USING btree (tarla_id);
CREATE INDEX idx_besin_kullanici_tarih ON besin_degerlendirmeleri USING btree (kullanici_id, olusturma_tarihi DESC);
CREATE INDEX idx_bildirim_kullanici_okundu ON bildirimler USING btree (kullanici_id, okundu);
CREATE INDEX idx_bildirim_kullanici_tarih ON bildirimler USING btree (kullanici_id, olusturma_tarihi DESC);
CREATE INDEX idx_gelir_gider_kullanici_tarih ON gelir_gider USING btree (kullanici_id, islem_tarihi);
CREATE INDEX idx_iptal_token_kullanici ON iptal_edilen_tokenlar USING btree (kullanici_id);
CREATE INDEX idx_iptal_token_sona_erme ON iptal_edilen_tokenlar USING btree (sona_erme_tarihi);
CREATE UNIQUE INDEX idx_kullanicilar_eposta ON kullanicilar USING btree (lower((eposta)::text));
CREATE INDEX idx_kullanicilar_rol ON kullanicilar USING btree (rol_id);
CREATE INDEX idx_rehber_mahsul_durum ON mahsul_rehberleri USING btree (mahsul_id, onay_durumu);
CREATE INDEX idx_rehber_muhendis ON mahsul_rehberleri USING btree (muhendis_id);
CREATE INDEX idx_sulama_kullanici_tarih ON sulama_planlari USING btree (kullanici_id, planlanan_tarih);
CREATE INDEX idx_takvim_kullanici_tarih ON tarim_takvimi USING btree (kullanici_id, baslangic_tarihi);
CREATE INDEX idx_talepler_ciftci ON danismanlik_talepleri USING btree (ciftci_id, durum);
CREATE INDEX idx_talepler_muhendis ON danismanlik_talepleri USING btree (muhendis_id, durum);
CREATE INDEX idx_tarlalar_kullanici ON tarlalar USING btree (kullanici_id);
CREATE INDEX idx_tavsiyeler_talep ON uzman_tavsiyeleri USING btree (talep_id);
CREATE INDEX idx_uyarilar_kullanici_zaman ON tarimsal_uyarilar USING btree (kullanici_id, bitis_zamani);
ALTER TABLE ONLY besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY bildirimler
    ADD CONSTRAINT bildirimler_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY ciftciler
    ADD CONSTRAINT ciftciler_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE;
ALTER TABLE ONLY danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES toprak_analizleri(analiz_id) ON DELETE RESTRICT;
ALTER TABLE ONLY danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_ciftci_id_fkey FOREIGN KEY (ciftci_id) REFERENCES ciftciler(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY gelir_gider
    ADD CONSTRAINT gelir_gider_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY gelir_gider
    ADD CONSTRAINT gelir_gider_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE;
ALTER TABLE ONLY kullanicilar
    ADD CONSTRAINT kullanicilar_rol_id_fkey FOREIGN KEY (rol_id) REFERENCES roller(rol_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES toprak_analizleri(analiz_id) ON DELETE CASCADE;
ALTER TABLE ONLY mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_secilen_mahsul_id_fkey FOREIGN KEY (secilen_mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES toprak_analizleri(analiz_id) ON DELETE CASCADE;
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_onaylayan_id_fkey FOREIGN KEY (onaylayan_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY sulama_planlari
    ADD CONSTRAINT sulama_planlari_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY sulama_planlari
    ADD CONSTRAINT sulama_planlari_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY sulama_planlari
    ADD CONSTRAINT sulama_planlari_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE RESTRICT;
ALTER TABLE ONLY tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY tarlalar
    ADD CONSTRAINT tarlalar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY tarlalar
    ADD CONSTRAINT tarlalar_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE SET NULL;
ALTER TABLE ONLY toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_talep_id_fkey FOREIGN KEY (talep_id) REFERENCES danismanlik_talepleri(talep_id) ON DELETE RESTRICT;
ALTER TABLE ONLY ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE;
ALTER TABLE ONLY ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_onaylayan_id_fkey FOREIGN KEY (onaylayan_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
CREATE TABLE bolge_uyarilari (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    admin_id integer REFERENCES kullanicilar(kullanici_id) ON DELETE SET NULL,
    il varchar(50) NOT NULL,
    ilce varchar(50),
    seviye varchar(10) NOT NULL CHECK (seviye IN ('dusuk','orta','yuksek')),
    baslik varchar(150) NOT NULL,
    mesaj varchar(1500) NOT NULL,
    bitis date NOT NULL,
    surum integer NOT NULL DEFAULT 1,
    guncelleme timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE bolge_okumalari (
    uyari_id integer REFERENCES bolge_uyarilari(id) ON DELETE CASCADE,
    kullanici_id integer REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE,
    surum integer NOT NULL,
    PRIMARY KEY (uyari_id,kullanici_id)
);

SET client_encoding = 'UTF8';

BEGIN;

-- ============================================
-- 1. KULLANICI ROLLERI
-- ============================================

INSERT INTO roller (
    rol_kodu,
    rol_adi,
    aciklama
)
VALUES
    ('CIFTCI', 'Çiftçi', 'Tarımsal faaliyetlerini yönetir.'),
    ('MUHENDIS', 'Ziraat Mühendisi', 'Tarımsal danışmanlık sağlar.'),
    ('ADMIN', 'Sistem Yöneticisi', 'Sistemi ve kullanıcıları yönetir.')

ON CONFLICT (rol_kodu) DO UPDATE SET
    rol_adi = EXCLUDED.rol_adi,
    aciklama = EXCLUDED.aciklama;


-- ============================================
-- 2. MAHSULLER
-- ============================================

INSERT INTO mahsuller (
    mahsul_kodu,
    mahsul_adi,
    gorsel_yolu
)
VALUES
    ('rice', 'Pirinç', 'assets/images/mahsuller/rice.jpg'),
    ('maize', 'Mısır', 'assets/images/mahsuller/maize.jpg'),
    ('chickpea', 'Nohut', 'assets/images/mahsuller/chickpea.jpg'),
    ('kidneybeans', 'Barbunya', 'assets/images/mahsuller/kidneybeans.jpg'),
    ('pigeonpeas', 'Güvercin Bezelyesi', 'assets/images/mahsuller/pigeonpeas.jpg'),
    ('mothbeans', 'Moth Fasulyesi', 'assets/images/mahsuller/mothbeans.jpg'),
    ('mungbean', 'Maş Fasulyesi', 'assets/images/mahsuller/mungbean.jpg'),
    ('blackgram', 'Siyah Maş Fasulyesi', 'assets/images/mahsuller/blackgram.jpg'),
    ('lentil', 'Mercimek', 'assets/images/mahsuller/lentil.jpg'),
    ('pomegranate', 'Nar', 'assets/images/mahsuller/pomegranate.jpg'),
    ('banana', 'Muz', 'assets/images/mahsuller/banana.jpg'),
    ('mango', 'Mango', 'assets/images/mahsuller/mango.jpg'),
    ('grapes', 'Üzüm', 'assets/images/mahsuller/grapes.jpg'),
    ('watermelon', 'Karpuz', 'assets/images/mahsuller/watermelon.jpg'),
    ('muskmelon', 'Kavun', 'assets/images/mahsuller/muskmelon.jpg'),
    ('apple', 'Elma', 'assets/images/mahsuller/apple.jpg'),
    ('orange', 'Portakal', 'assets/images/mahsuller/orange.jpg'),
    ('papaya', 'Papaya', 'assets/images/mahsuller/papaya.jpg'),
    ('coconut', 'Hindistan Cevizi', 'assets/images/mahsuller/coconut.jpg'),
    ('cotton', 'Pamuk', 'assets/images/mahsuller/cotton.jpg'),
    ('jute', 'Jüt', 'assets/images/mahsuller/jute.jpg'),
    ('coffee', 'Kahve', 'assets/images/mahsuller/coffee.jpg')

ON CONFLICT (mahsul_kodu) DO UPDATE SET
    mahsul_adi = EXCLUDED.mahsul_adi,
    gorsel_yolu = EXCLUDED.gorsel_yolu;

COMMIT;
```
