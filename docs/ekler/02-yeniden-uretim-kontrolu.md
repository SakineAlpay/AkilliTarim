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
