# Mahsul Rehberi Modülü

## Amaç

Çiftçilerin ziraat mühendisleri tarafından hazırlanan ve
sistem yöneticisi tarafından onaylanan mahsul yetiştirme
bilgilerine ulaşmasını sağlamak.

## Kullanıcı Rolleri

- Çiftçi
- Ziraat mühendisi
- Sistem yöneticisi

## Fonksiyonel Gereksinimler

- Çiftçi onaylanmış mahsul rehberlerini listeleyebilmelidir.
- Çiftçi mahsul adına göre arama yapabilmelidir.
- Çiftçi rehber detaylarını görüntüleyebilmelidir.
- Mühendis mahsul rehberi oluşturabilmelidir.
- Mühendis kendi rehberlerini düzenleyebilmelidir.
- Mühendis rehberini onaya gönderebilmelidir.
- Mühendis taslak ve reddedilmiş rehberlerini silebilmelidir.
- Admin inceleme bekleyen rehberleri görüntüleyebilmelidir.
- Admin rehberi onaylayabilmeli veya reddedebilmelidir.
- Reddetme işleminde ret nedeni zorunlu olmalıdır.

## Veritabanı Tabloları

- mahsul_rehberleri
- mahsuller
- ziraat_muhendisleri
- kullanicilar

## Rehber İçeriği

- Mahsul
- Başlık
- Ekim bilgisi
- Hasat bilgisi
- Sulama bilgisi
- Toprak gereksinimi
- Gübreleme bilgisi
- Hastalık ve zararlılar
- Genel açıklama
- Kaynaklar

## İş Kuralları

- Yeni rehberler taslak durumunda oluşturulur.
- Yalnızca yetkili mühendis kendi rehberini değiştirebilir.
- Onay bekleyen rehber düzenlenemez ve silinemez.
- Yalnızca admin onay veya ret işlemi yapabilir.
- Çiftçiler yalnızca onaylanmış rehberleri görüntüleyebilir.
- Onaylanan rehber değiştirilirse taslak durumuna döner.
- Rehberlerde kaynak bilgisi zorunludur.
- Onaylayan kullanıcı ve onay tarihi kaydedilir.

## Ekranlar

- Mahsul rehberleri listeleme ekranı
- Mahsul rehberi detay ekranı
- Mühendis rehber yönetim ekranı
- Rehber oluşturma ve düzenleme ekranı
- Admin rehber onay ekranı

## Test Gereksinimleri

- Rehber oluşturma, listeleme, düzenleme ve silme
- Rol bazlı erişim kontrolü
- Veri sahipliği kontrolü
- Zorunlu alanların doğrulanması
- Onay ve ret işlemleri
- Geçersiz durum geçişlerinin engellenmesi
- Onaysız rehberlerin çiftçilere gösterilmemesi
- Flutter ekran ve form testleri

## Üretim bağlantısı

FG-012, FG-022, FG-026 · [P-06](../prompts/06-mahsul-rehberi.md) · [test_rehber_api.py](../../backend/tests/test_rehber_api.py)

### AC-06.Ü • Yeniden üretim deneyi

Çiftçi taslağı göremez. Onay sonrası görür. Bekleyen kaydı mühendis değiştiremez. Onaylı içerik değiştiğinde tekrar onay beklenir.

**Girdi veya işlem.** {"mahsul_id":1,"baslik":"Deneme rehberi","ekim_bilgisi":"Ekim","hasat_bilgisi":"Hasat","sulama_bilgisi":"Sulama","toprak_gereksinimi":"Toprak","kaynaklar":"Test kaynağı"}
