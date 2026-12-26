# Akıllı Tarım - Proje Tanımı

## 1. Projenin Adı

Akıllı Tarım – Tarımsal Karar Destek ve Yönetim Sistemi

## 2. Problem Tanımı

Çiftçilerin toprak özelliklerine uygun mahsul seçimi,
tarımsal faaliyetlerin planlanması, sulama yönetimi
ve tarımsal risklerin değerlendirilmesi konularında
yaşadığı sorunlar bulunmaktadır.

Ayrıca çiftçilerin tarımsal verilere ve uzman görüşlerine
tek bir platform üzerinden ulaşması her zaman mümkün
olmamaktadır.

## 3. Projenin Amacı

Makine öğrenmesi destekli mahsul önerileri sunan,
çiftçilerin tarımsal faaliyetlerini yönetebildiği ve
ziraat mühendislerinden danışmanlık alabildiği bir
mobil uygulama geliştirmektir.

## 4. Hedef Kullanıcılar

- Çiftçiler
- Ziraat mühendisleri
- Sistem yöneticileri (Admin)

## 5. Projenin Kapsamı

### 5.1. Ortak Özellikler

- Kullanıcı girişi ve güvenli çıkış
- Rol bazlı erişim ve yetkilendirme
- Profil görüntüleme ve düzenleme
- Şifre değiştirme
- Oturum yönetimi

### 5.2. Çiftçi Özellikleri

- Çiftçi kaydı oluşturma
- Toprak analizi gerçekleştirme
- Makine öğrenmesi ile mahsul önerisi alma
- Mahsul uygunluk değerlendirmesi
- Tarla yönetimi
- Analiz geçmişini görüntüleme
- Mahsul rehberini inceleme
- Hava durumu takibi
- Tarımsal risk uyarılarını görüntüleme
- Tarım takvimi yönetimi
- Gelir ve gider yönetimi
- Akıllı sulama planlaması
- Toprak besin değerlendirmesi
- Ziraat mühendisinden danışmanlık talep etme
- Toprak analizini mühendisle paylaşma
- Bildirimleri ve bildirim tercihlerini yönetme

### 5.3. Ziraat Mühendisi Özellikleri

- Ziraat mühendisi kayıt başvurusu oluşturma
- Danışmanlık taleplerini görüntüleme
- Talepleri kabul veya reddetme
- Paylaşılan toprak analizlerini inceleme
- Tarımsal tavsiye oluşturma
- Tamamlanan danışmanlıkları görüntüleme
- Mahsul rehberi oluşturma ve düzenleme
- Rehber içeriklerini yönetici onayına sunma
- Bildirimleri ve bildirim tercihlerini yönetme

### 5.4. Sistem Yöneticisi (Admin) Özellikleri

- Kullanıcıları listeleme, arama ve filtreleme
- Kullanıcı hesaplarını aktifleştirme ve pasifleştirme
- Mühendis başvurularını inceleme
- Başvuruları onaylama veya reddetme
- Mahsul ekleme ve düzenleme
- Mahsul fotoğraflarını yönetme
- Mahsullerin yapay zekâ modeli desteğini görüntüleme
- Mahsul rehberlerini onaylama veya reddetme
- Bölgesel tarımsal uyarı oluşturma, düzenleme ve silme
- Sistem istatistiklerini görüntüleme


## 6. Kullanılacak Teknolojiler

| Bileşen | Teknoloji |
|---|---|
| Mobil uygulama | Flutter |
| Programlama dili | Dart |
| Backend | Python, Flask |
| Veritabanı | PostgreSQL |
| Makine öğrenmesi | Scikit-learn |
| Tahmin algoritması | Random Forest |
| API iletişimi | REST API |
| Kimlik doğrulama | JWT |
| Versiyon kontrolü | Git ve GitHub |
| Geliştirme yaklaşımı | PDD |
| Hedef platform | Android |

## 7. Temel Proje Gereksinimleri

- En az 15 ilişkili veritabanı tablosu
- En az 15 işlevsel mobil ekran
- Uzaktan erişilebilir backend
- Gerçek verilerle CRUD işlemleri
- Kimlik doğrulama ve oturum yönetimi
- Üç farklı kullanıcı rolü
- Backend ve mobil uygulama tarafında yetkilendirme
- Responsive arayüz tasarımı
- Yükleniyor, hata ve boş veri durumlarının yönetimi
- Fonksiyonel ve teknik testler
- PDD dokümantasyonu

## 8. Geliştirme Yaklaşımı

Proje, Prompt Driven Development (PDD) yaklaşımıyla
geliştirilecektir.

Her yeni modül için kodlama öncesinde gereksinimler,
iş kuralları, veri modelleri, ekran davranışları ve
test senaryoları tanımlanacaktır.

Hazırlanan prompt dokümanları doğrultusunda kod
üretilecek, incelenecek ve test edilecektir.

## 9. Mevcut sürüm ve yeniden üretim

Proje kapsamında uygulama öncesinde ve geliştirme sırasında kaydedilen belgeler ile sonradan hazırlanan üretim istemleri birlikte yönetilir. Bu sürümdeki istemler mevcut davranışı yeniden kurmaya yönelik düzenlenmiş şartnamelerdir. Git geçmişindeki özgün geliştirme kayıtlarını ayrı değerlendirin.

- [Başlangıç ve sıralama](prompts/README.md)
- [Tek dosyada üretim metni](YENIDEN-URETIM.md)
- [Ölçüm formu](ekler/02-yeniden-uretim-kontrolu.md)

Çiftçi, mühendis ve admin iş akışları kapsam içindedir. Eğitim modeli 22 sınıflıdır. Kataloğa ürün eklemek modeli eğitmez. Uzak HTTPS kurulumu, rol geçişleri ve farklı cihazlardaki davranış ayrıca kanıtlanmalıdır. Model karar açıklaması bu sürümün teslim koşulu değildir.
