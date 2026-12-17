# PDD Prompt 04 - Tarla Yönetimi

## Görev

Akıllı Tarım uygulamasına tarla yönetimi modülünü ekle.

## Referans Dokümanlar

- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/05-arayuz-tasarimi.md
- docs/06-kimlik-dogrulama-yetkilendirme.md
- docs/moduller/tarla-yonetimi.md

## Teknik Gereksinimler

- Flutter ve Python Flask kullan.
- Mevcut PostgreSQL veritabanı şemasını koru.
- Repository, Service ve Route katmanlarını kullan.
- REST API üzerinden CRUD işlemlerini gerçekleştir.
- Mevcut JWT ve rol bazlı yetkilendirmeyi kullan.
- Tarla sahipliğini bütün veri işlemlerinde doğrula.
- Mahsul seçeneklerini veritabanından getir.
- Mantıksal silme işlemini uygula.
- Flutter tarafında model, servis ve ekran katmanlarını ayır.
- Mevcut yeşil ve krem renk paletini koru.
- Responsive tasarım uygula.
- Yükleniyor, boş liste ve hata durumlarını yönet.
- Kullanıcıya Türkçe geri bildirim göster.

## Kısıtlamalar

- Yeni veritabanı tablosu oluşturma.
- Statik veya sahte tarla verileri kullanma.
- Başka kullanıcıların tarlalarına erişim sağlama.
- Mevcut çalışan modülleri bozma.
- Tarla geçmişini fiziksel silme ile kaybetme.

## Doğrulama

- Backend API testleri
- Flutter model ve widget testleri
- Statik kod analizi
- Emülatör üzerinde CRUD senaryoları
- Kullanıcılar arası veri izolasyonu testleri