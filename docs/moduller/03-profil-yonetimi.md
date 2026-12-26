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

## 11. Rol Bazlı Profil Alanları

Ortak alanlar:

- Ad
- Soyad
- Telefon
- Bildirim izni

Çiftçiye özel alanlar:

- İl
- İlçe

Ziraat mühendisine özel alanlar:

- Uzmanlık alanı

## 12. API Entegrasyonu

- GET /api/profil
- PATCH /api/profil
- PATCH /api/profil/sifre

Tüm isteklerde JWT Bearer token kullanılacaktır.

## 13. Ek Güvenlik Kuralları

- Telefon numarası 10-15 rakam olmalıdır.
- Ad ve soyad 2-50 karakter olmalıdır.
- İl ve ilçe 1-50 karakter olmalıdır.
- Uzmanlık alanı 1-150 karakter olmalıdır.
- Şifre değiştirme işlemi dakikada 3 istekle sınırlandırılır.
- Şifre değiştirildikten sonra yerel oturum temizlenmeli
  ve kullanıcı giriş ekranına yönlendirilmelidir.

## Üretim bağlantısı

FG-028, FG-029 · [P-03](../prompts/03-profil-yonetimi.md) · [test_kimlik_api.py](../../backend/tests/test_kimlik_api.py)

### AC-03.Ü • Yeniden üretim deneyi

Bir hesap kendi yetkisini yükseltemez. Yanlış mevcut parola veriyi değiştirmez. Tercih tekrar girişte korunur.

**Girdi veya işlem.** PATCH /api/profil gövdesi {"bildirim_izni":false}. Ayrı bir istekte {"rol":"ADMIN"} reddedilmeli.
