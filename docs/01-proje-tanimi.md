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

- Kullanıcı kayıt, giriş ve çıkış işlemleri
- Rol bazlı erişim ve yetkilendirme
- Toprak analizi
- Makine öğrenmesi ile mahsul önerisi
- Mahsul uygunluk değerlendirmesi
- Tarla yönetimi
- Analiz geçmişi
- Mahsul rehberi
- Hava durumu takibi
- Tarımsal risk uyarıları
- Tarım takvimi
- Gelir ve gider yönetimi
- Akıllı sulama planlaması
- Toprak besin değerlendirmesi
- Ziraat mühendisi danışmanlığı
- Bildirim yönetimi
- Kullanıcı ve sistem yönetimi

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

## 9. Mevcut Projenin Durumu

PDD gereksinimleri açıklanmadan önce projenin mobil
arayüzü, makine öğrenmesi modelleri, Flask API
altyapısı ve PostgreSQL bağlantısı üzerinde
geliştirmeler yapılmıştır.

Mevcut çalışmalar korunacak ve dokümante edilecektir.
Yeni modüller PDD yaklaşımına uygun geliştirilecektir.