# PDD Prompt 05 - Analiz Yönetimi

## Görev

Akıllı Tarım uygulamasındaki mevcut makine öğrenmesi servislerini
kullanıcı hesabı, tarla yönetimi ve analiz geçmişiyle bütünleştir.

## Referans Dokümanlar

- docs/02-fonksiyonel-gereksinimler.md
- docs/03-teknik-mimari.md
- docs/04-veritabani-tasarimi.md
- docs/05-arayuz-tasarimi.md
- docs/06-kimlik-dogrulama-yetkilendirme.md
- docs/moduller/tarla-yonetimi.md
- docs/moduller/analiz-yonetimi.md

## Teknik Gereksinimler

- Mevcut makine öğrenmesi servislerini kullan.
- Eğitilmiş model dosyasını değiştirme.
- Flask REST API ve PostgreSQL kullan.
- Repository, Service ve Route katmanlarını koru.
- Analiz sonuçlarını transaction kullanarak kaydet.
- Mevcut Flutter analiz ekranlarına tarla seçimi ekle.
- Analiz geçmişi ve detay ekranlarını oluştur.
- Tarla detayından ilgili analizlere erişim sağla.
- JWT ve kullanıcı bazlı veri izolasyonunu uygula.
- Mevcut uygulama temasını koru.

## Kısıtlamalar

- Yeni veritabanı tablosu oluşturma.
- Makine öğrenmesi modelini yeniden eğitme.
- Statik analiz sonuçları kullanma.
- Başka kullanıcıların verilerine erişim sağlama.
- Başarısız analizleri kaydetme.
- Model skorlarını kesin tarımsal başarı olarak sunma.

## Doğrulama

- Backend API testleri
- Veritabanı kayıt bütünlüğü testleri
- Kullanıcılar arası yetkilendirme testleri
- Flutter model ve widget testleri
- Emülatör üzerinde analiz senaryoları