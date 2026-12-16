# Akıllı Tarım - Fonksiyonel Gereksinimler

## 1. Kullanıcı Rolleri

Sistem üç farklı kullanıcı rolünü desteklemelidir:

- Çiftçi (CIFTCI)
- Ziraat mühendisi (MUHENDIS)
- Sistem yöneticisi (ADMIN)

Her kullanıcı yalnızca kendi rolüne tanımlanan
ekranlara ve işlemlere erişebilmelidir.

## 2. Kimlik Doğrulama

### FG-001 - Uygulama Başlangıcı
- Uygulama açıldığında oturum kontrolü yapılmalıdır.
- Aktif oturumu olmayan kullanıcı giriş ekranına yönlendirilmelidir.
- Geçerli oturumu olan kullanıcı kendi rolüne ait ana ekrana
  yönlendirilmelidir.

### FG-002 - Kullanıcı Kayıt Ekranı
- Çiftçi ve ziraat mühendisi için ortak kayıt ekranı kullanılmalıdır.
- Formda aşağıdaki alanlar bulunmalıdır:
  - Ad
  - Soyad
  - E-posta
  - Telefon numarası
  - Kullanıcı rolü (DropdownButtonFormField)
  - Şifre
  - Şifre tekrarı
- Rol seçiminde iki seçenek bulunmalıdır:
  - Çiftçi (CIFTCI)
  - Ziraat Mühendisi (MUHENDIS)
- Varsayılan olarak herhangi bir rol seçili olmamalıdır.
- Rol seçimi zorunlu olmalıdır.
- Seçilen role göre ek form alanları dinamik olarak gösterilmelidir.
- E-posta benzersiz olmalıdır.
- Şifre en az 8 karakter olmalıdır.
- Şifre ve şifre tekrarı eşleşmelidir.
- Şifre gösterme ve gizleme özelliği bulunmalıdır.
- Kayıt sırasında yükleniyor göstergesi gösterilmelidir.
- İşlem devam ederken kayıt butonu pasif olmalıdır.
- Başarılı kayıt sonrasında giriş ekranına yönlendirilmelidir.
- Hatalı işlemlerde açıklayıcı hata mesajı gösterilmelidir.

### FG-003 - Role Özel Kayıt İşlemleri

#### Çiftçi
- İl ve ilçe bilgileri alınmalıdır.
- Kullanıcıya CIFTCI rolü atanmalıdır.
- Hesap aktif olarak oluşturulmalıdır.

#### Ziraat Mühendisi
- Uzmanlık alanı alınmalıdır.
- Diploma numarası alınmalıdır.
- Kullanıcıya MUHENDIS rolü atanmalıdır.
- Hesap onay bekliyor durumunda oluşturulmalıdır.
- Admin onayı olmadan korumalı ekranlara erişilememelidir.
- Kayıt tamamlandığında onay beklendiği bildirilmelidir.

### FG-004 - Ortak Giriş Ekranı
- Tüm kullanıcı rolleri aynı giriş ekranını kullanmalıdır.
- E-posta ve şifre alanları bulunmalıdır.
- Giriş Yap butonu bulunmalıdır.
- Hesap Oluştur bağlantısı bulunmalıdır.
- Şifre gösterme ve gizleme özelliği bulunmalıdır.
- Kullanıcı giriş sırasında rol seçmemelidir.
- Kimlik bilgileri backend tarafından doğrulanmalıdır.
- Kullanıcının rolü veritabanından belirlenmelidir.
- Pasif veya onaylanmamış hesapların girişi engellenmelidir.
- Başarılı giriş sonrasında rol bazlı yönlendirme yapılmalıdır:
  - CIFTCI: Çiftçi ana sayfası
  - MUHENDIS: Ziraat mühendisi ana sayfası
  - ADMIN: Admin ana sayfası
- Hatalı girişte açıklayıcı hata mesajı gösterilmelidir.

### FG-005 - Admin Hesabı ve Güvenlik
- Herkese açık admin kayıt ekranı bulunmamalıdır.
- Kayıt ekranındaki rol listesinde ADMIN bulunmamalıdır.
- Admin hesabı güvenli bir yönetim işlemiyle oluşturulmalıdır.
- Admin ortak giriş ekranından giriş yapabilmelidir.
- Backend yalnızca CIFTCI ve MUHENDIS rollerinin
  herkese açık kayıt işlemlerine izin vermelidir.
- İstek içeriği değiştirilerek ADMIN hesabı oluşturulması
  engellenmelidir.
- Kullanıcı kendi rolünü değiştirememelidir.

### FG-006 - Oturum Yönetimi
- Kullanıcı oturumu JWT ile yönetilmelidir.
- Token flutter_secure_storage kullanılarak saklanmalıdır.
- Korumalı API isteklerinde token gönderilmelidir.
- Token doğrulaması backend tarafında yapılmalıdır.
- Kullanıcının rolü ve hesap durumu backend tarafında
  kontrol edilmelidir.
- Geçersiz veya süresi dolmuş oturumlar sonlandırılmalıdır.
- Çıkış işleminde yerel oturum bilgileri temizlenmelidir.
- Çıkış sonrasında giriş ekranına yönlendirilmelidir.
- Oturum kapatıldıktan sonra geri tuşuyla korumalı
  ekranlara erişilememelidir.

## 3. Çiftçi Modülleri

### FG-007 - Çiftçi Ana Sayfası
- Kullanıcı adı gösterilmelidir.
- Hava durumu bilgileri görüntülenmelidir.
- Tarımsal uyarılar gösterilmelidir.
- Tarım araçlarına erişim sağlanmalıdır.
- Alt navigasyon menüsü bulunmalıdır.

### FG-008 - Toprak Analizi
- Azot (N), fosfor (P), potasyum (K), sıcaklık,
  nem, pH ve yağış değerleri alınmalıdır.
- Girilen değerlerin geçerliliği kontrol edilmelidir.
- Veriler REST API üzerinden backend'e gönderilmelidir.
- Random Forest modeli ile mahsul tahmini yapılmalıdır.
- Önerilen mahsul ve model güven skoru gösterilmelidir.
- Analiz sonucu kullanıcı hesabına kaydedilmelidir.

### FG-009 - Mahsul Uygunluk Kontrolü
- Kullanıcı yetiştirmek istediği mahsulü seçebilmelidir.
- Toprak ve iklim değerlerini girebilmelidir.
- Seçilen mahsulün uygunluğu değerlendirilmelidir.
- Uygun alternatif mahsuller gösterilmelidir.
- Sonuç analiz geçmişine kaydedilmelidir.

### FG-010 - Tarla Yönetimi
- Kullanıcı tarla ekleyebilmelidir.
- Tarla adı, konum, büyüklük ve mahsul bilgileri alınmalıdır.
- Tarlalar listelenebilmelidir.
- Tarla detayları görüntülenebilmelidir.
- Tarla bilgileri güncellenebilmelidir.
- Silme işleminden önce onay alınmalıdır.
- Kullanıcı yalnızca kendi tarlalarına erişebilmelidir.

### FG-011 - Analiz Geçmişi
- Önceki toprak analizleri listelenmelidir.
- Mahsul değerlendirme sonuçları görüntülenebilmelidir.
- Kayıtlar tarihe göre filtrelenebilmelidir.
- Analiz detaylarına erişilebilmelidir.

### FG-012 - Mahsul Rehberi
- Mahsuller listelenmelidir.
- Mahsul adına göre arama yapılabilmelidir.
- Mahsul detayları görüntülenebilmelidir.
- Ekim, hasat, sulama ve toprak gereksinimleri gösterilmelidir.

### FG-013 - Hava Durumu
- Kullanıcının seçtiği konuma ait hava durumu gösterilmelidir.
- Sıcaklık, nem ve yağış bilgileri görüntülenmelidir.
- Veriler gerçek bir hava durumu servisinden alınmalıdır.
- Servis hataları kullanıcıya bildirilmelidir.

### FG-014 - Tarımsal Risk Uyarıları
- Don riski değerlendirilmelidir.
- Yüksek sıcaklık riski değerlendirilmelidir.
- Yoğun yağış riski değerlendirilmelidir.
- Tanımlanan eşiklere göre uyarı oluşturulmalıdır.

### FG-015 - Tarım Takvimi
- Tarımsal faaliyetler oluşturulabilmelidir.
- Faaliyetler tarih bazlı görüntülenebilmelidir.
- Ekim, hasat, sulama ve gübreleme planlanabilmelidir.
- Kayıtlar düzenlenebilmeli ve silinebilmelidir.
- Faaliyetler tamamlandı olarak işaretlenebilmelidir.

### FG-016 - Gelir ve Gider Yönetimi
- Gelir ve gider kayıtları oluşturulabilmelidir.
- Tutar, kategori, tarih ve açıklama alınmalıdır.
- Kayıtlar güncellenebilmeli ve silinebilmelidir.
- Toplam gelir, gider ve net kazanç hesaplanmalıdır.
- Tarih ve kategori bazlı filtreleme yapılabilmelidir.

### FG-017 - Akıllı Sulama
- Tarla ve mahsul bilgileri kullanılmalıdır.
- Nem, sıcaklık ve yağış verileri değerlendirilmelidir.
- Kurallara dayalı sulama önerisi oluşturulmalıdır.
- Sulama planları kaydedilebilmelidir.

### FG-018 - Toprak Besin Değerlendirmesi
- Azot, fosfor ve potasyum değerleri alınmalıdır.
- Değerler mahsule özgü tanımlanmış referanslarla
  karşılaştırılmalıdır.
- Düşük, yeterli veya yüksek seviyeler gösterilmelidir.
- Bilgilendirici öneriler sunulmalıdır.

### FG-019 - Danışmanlık Talebi
- Çiftçi onaylanmış mühendisleri görüntüleyebilmelidir.
- Bir mühendise danışmanlık talebi gönderebilmelidir.
- Talebe açıklama ve mevcut toprak analizi ekleyebilmelidir.
- Talep durumu takip edilebilmelidir.
- Mühendis tarafından verilen tavsiyeler görüntülenebilmelidir.

## 4. Ziraat Mühendisi Modülleri

### FG-020 - Mühendis Ana Sayfası
- Bekleyen danışmanlık talepleri gösterilmelidir.
- Tamamlanan talepler görüntülenebilmelidir.
- Danışmanlık işlemlerine erişim sağlanmalıdır.

### FG-021 - Danışmanlık Yönetimi
- Mühendis yalnızca kendisine gönderilen talepleri görmelidir.
- Talepleri kabul edebilmeli veya reddedebilmelidir.
- Çiftçinin paylaştığı analizleri inceleyebilmelidir.
- Tarımsal tavsiye oluşturabilmelidir.
- Talebi tamamlandı olarak işaretleyebilmelidir.

### FG-022 - Mahsul Rehberi Yönetimi
- Mühendis yeni mahsul rehberi içeriği ekleyebilmelidir.
- Kendi oluşturduğu içerikleri düzenleyebilmelidir.
- İçerikler admin onayından sonra yayımlanmalıdır.

## 5. Admin Modülleri

### FG-023 - Admin Ana Sayfası
- Toplam kullanıcı sayısı gösterilmelidir.
- Çiftçi ve mühendis sayıları gösterilmelidir.
- Bekleyen mühendis başvuruları gösterilmelidir.
- Sistem istatistikleri görüntülenebilmelidir.

### FG-024 - Kullanıcı Yönetimi
- Kullanıcılar listelenebilmelidir.
- Kullanıcılar aranabilmeli ve role göre filtrelenebilmelidir.
- Hesaplar aktifleştirilebilmeli ve pasifleştirilebilmelidir.
- Kullanıcı şifreleri admin tarafından görüntülenememelidir.

### FG-025 - Mühendis Onay Yönetimi
- Bekleyen mühendis başvuruları listelenmelidir.
- Başvuru detayları görüntülenebilmelidir.
- Başvurular onaylanabilmeli veya reddedilebilmelidir.
- Başvuru sonucu ilgili kullanıcıya bildirilmelidir.

### FG-026 - Mahsul Yönetimi
- Mahsul bilgileri eklenebilmeli ve düzenlenebilmelidir.
- İlişkili kayıtların bütünlüğü korunmalıdır.
- Mühendislerin hazırladığı rehber içerikleri
  onaylanabilmeli veya reddedilebilmelidir.

## 6. Ortak Modüller

### FG-027 - Bildirimler
- Kullanıcıya ait bildirimler listelenmelidir.
- Okunan ve okunmayan bildirimler ayrılmalıdır.
- Bildirimler okundu olarak işaretlenebilmelidir.
- Kullanıcı başka kullanıcıların bildirimlerine erişememelidir.

### FG-028 - Profil Yönetimi
- Kullanıcı kendi profilini görüntüleyebilmelidir.
- Kişisel bilgilerini güncelleyebilmelidir.
- Mevcut şifresini doğrulayarak şifresini değiştirebilmelidir.
- Kullanıcı kendi rolünü değiştirememelidir.

### FG-029 - Ayarlar
- Bildirim tercihleri yönetilebilmelidir.
- Kullanıcı güvenli çıkış yapabilmelidir.

## 7. Genel İş Kuralları

- Tüm yetkilendirme kontrolleri backend tarafında uygulanmalıdır.
- Şifreler açık metin olarak saklanmamalıdır.
- Kullanıcılar yalnızca yetkili oldukları verilere erişebilmelidir.
- Silme işlemlerinde kullanıcı onayı alınmalıdır.
- Form alanları mobil ve backend tarafında doğrulanmalıdır.
- API hataları anlaşılır mesajlarla gösterilmelidir.
- Yükleniyor, hata ve boş veri durumları yönetilmelidir.
- Veritabanında ilişkisel bütünlük korunmalıdır.
- Mobil ekranlar farklı ekran boyutlarına uyum sağlamalıdır.
- Uygulama Türkçe olmalıdır.
- Tarımsal öneriler kesin sonuç garantisi olarak sunulmamalıdır.

## 8. Geliştirme ve Kabul Kuralları

- Her gereksinim benzersiz FG koduyla takip edilmelidir.
- Her modül kodlanmadan önce prompt dokümanı hazırlanmalıdır.
- Gereksinimler ilgili ekran, API ve testlerle eşleştirilmelidir.
- Mevcut çalışan özellikler korunmalıdır.
- Yeni geliştirmeler mevcut mimariyle uyumlu olmalıdır.
- Test edilmemiş özellikler tamamlandı kabul edilmemelidir.