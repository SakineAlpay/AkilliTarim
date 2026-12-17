# Profil Yönetimi Modülü

## 1. Modülün Amacı

Kullanıcıların kişisel bilgilerini görüntülemesini,
güncellemesini ve hesap güvenliğini yönetmesini sağlamak.

## 2. Kullanıcı Rolleri

- Çiftçi (CIFTCI)
- Ziraat Mühendisi (MUHENDIS)
- Sistem Yöneticisi (ADMIN)

Tüm roller ortak profil yönetimi altyapısını kullanacaktır.

## 3. Fonksiyonel Gereksinimler

- Kullanıcı profil bilgilerini görüntüleyebilmelidir.
- Ad, soyad ve telefon bilgilerini güncelleyebilmelidir.
- Kullanıcı şifresini değiştirebilmelidir.
- Kullanıcı kendi rolünü görüntüleyebilmelidir.
- Kullanıcı güvenli şekilde çıkış yapabilmelidir.

## 4. Veritabanı

Kullanılacak temel tablolar:

- kullanicilar
- roller

Mevcut veritabanı yapısı korunacaktır.

## 5. Mobil Ekranlar

- Profil ekranı
- Profil düzenleme ekranı
- Şifre değiştirme ekranı

## 6. İş Kuralları

- Kullanıcı yalnızca kendi profilini düzenleyebilir.
- Kullanıcı kendi rolünü değiştiremez.
- E-posta adresi bu modülde değiştirilemez.
- Şifre değiştirme işleminde mevcut şifre doğrulanmalıdır.
- Yeni şifre en az 8 karakter olmalıdır.
- Yeni şifre ve şifre tekrarı eşleşmelidir.
- Güncelleme işlemleri backend üzerinden yapılmalıdır.

## 7. Güvenlik

- JWT tabanlı kimlik doğrulama kullanılacaktır.
- Yetkilendirme backend tarafında doğrulanacaktır.
- Şifreler açık metin olarak saklanmayacaktır.
- Hassas bilgiler log kayıtlarına yazılmayacaktır.

## 8. Arayüz Gereksinimleri

- Mevcut Akıllı Tarım teması korunacaktır.
- Responsive tasarım uygulanacaktır.
- Yükleniyor, hata ve boş veri durumları yönetilecektir.
- Başarılı ve başarısız işlemlerde kullanıcı bilgilendirilecektir.

## 9. Test Senaryoları

- Profil bilgilerinin görüntülenmesi
- Başarılı profil güncelleme
- Geçersiz telefon numarası kontrolü
- Başarılı şifre değiştirme
- Hatalı mevcut şifre kontrolü
- Yeni şifrelerin eşleşmemesi
- Yetkisiz erişimin engellenmesi
- Rol değiştirme girişiminin engellenmesi
- Güvenli çıkış işlemi

## 10. Modül Bağımlılıkları

- Kimlik doğrulama modülü
- Oturum yönetimi
- Kullanıcı yönetimi
- PostgreSQL veritabanı
- Flask REST API