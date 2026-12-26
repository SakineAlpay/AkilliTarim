# P-19 • Test, kalite ve yeniden üretim

FG-001, FG-006, FG-019, FG-021, FG-023, FG-027, FG-029 · Önce P-01–18

## P-19.1 • Veri ve iş kuralları

Her modül için geçerli örnek, sınır, bozuk veri, yanlış rol ve gerekiyorsa ikinci kayıt sahibiyle test yaz. pytest ile gerçek PostgreSQL kullanan testlerde önce current_database() değerinin akilli_tarim_test olduğunu doğrula. Sahte dış servis ile canlı ağ testini ayır. Gerçek kullanıcının verisini değiştirme. Tüm test adlarını ilgili AC ile eşle.



## P-19.2 • Servis sözleşmesi



Yalnız test çıktıları ve gözlenen kanıtları raporla. Bu aşama yeni bir HTTP uç noktası gerektirmez.

**Örnek kullanım.** python -m pytest tests -q komutunu backend içinde, flutter analyze ve flutter test komutlarını proje kökünde çalıştır. Ayrı aşamada gerçek Android cihaz veya emülatörle bağlantıyı doğrula.

## P-19.3 • Mobil davranış

Flutter testlerinde yükleniyor, boş, hata, yeniden deneme ve başarılı durumları kontrol et. 360 ve 800 mantıksal piksel genişlikte, büyütülmüş yazıda ve klavye açıkken kayıt düğmesini sınayarak taşmaları düzelt. Cihazda çiftçi → mühendis → admin geçişlerini ve yeniden başlatmayı kaydet.

## P-19.4 • Kabul ve teslim

**AC-19.Ü** — Her çalıştırma için tarih, commit, ortam, test sayısı, başarısız ve atlanan testler ile kanıtı yaz. Çalışmayan komuta başarı yazma. Sıfırdan üretilen uygulamayı ölçüm formuyla karşılaştır.

Şu hedefleri oluştur veya güncelle. `backend/tests` · `test` · `integration_test/backend_baglanti_test.dart`

`backend/tests/test_veritabani.py` içinde `test_02_tablo_sayisi` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/19-test-ve-kalite.md) · [Üretim sırası](README.md)
