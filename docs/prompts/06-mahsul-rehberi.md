# Mahsul Rehberi Geliştirme Promptu

## Görev

Akıllı Tarım uygulaması için rol bazlı mahsul rehberi
yönetim modülünü geliştir.

## Referans

docs/moduller/mahsul-rehberi.md

## Teknik Gereksinimler

- Flutter ve Dart kullan.
- Flask REST API geliştir.
- PostgreSQL veritabanını kullan.
- Mevcut veritabanı şemasını koru.
- Repository, Service ve Route katmanlarını kullan.
- Mevcut JWT kimlik doğrulama mekanizmasını kullan.
- Rol ve veri sahipliği kontrollerini backend üzerinde yap.
- Parametreli SQL sorguları kullan.
- Durum geçişlerinde veri bütünlüğünü koru.
- Mevcut uygulama temasını ve klasör yapısını koru.
- Yüklenme, hata ve boş liste durumlarını yönet.
- Rehber içeriklerinin kaynaklarını zorunlu tut.

## Beklenen Çıktılar

- Backend repository sınıfı
- Backend servis sınıfı
- Flask API endpointleri
- Flutter veri modelleri
- Flutter API servisi
- Çiftçi, mühendis ve admin ekranları
- Navigasyon entegrasyonu
- Backend ve Flutter testleri

## Kabul Kriterleri

- Yetkisiz işlemler engellenmelidir.
- Mühendis başka bir mühendisin rehberini değiştirememelidir.
- Onaylanmamış rehberler çiftçilere gösterilmemelidir.
- Onay ve ret bilgileri veritabanına kaydedilmelidir.
- Tüm yeni testler ve mevcut regresyon testleri geçmelidir.