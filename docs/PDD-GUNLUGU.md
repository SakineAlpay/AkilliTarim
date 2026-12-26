# PDD geliştirme günlüğü

## 26 Aralık 2026 • Yeniden üretim denetimi

**Kullanıcının verdiği hedef** — “mesela ben bu promptları alıp yapay zekaya versem senin uygulamanın yüzde 80nini bize vermeli”

Bu ifade kullanıcının aktardığı beklentidir. Önerilen kontrol listesi resmî puan dağılımı değildir.

- Başlangıç noktası 5b217c8 ve çalışma dizinindeki numaralandırma, kapsam ve modül düzenlemeleridir.
- Sorun, doğrulama metinlerinin çalışan bir uygulamaya bağımlı olmasıydı. Yeni sürüm veri alanlarını, rollerle sınırlandırılmış işlemleri, ekranları, hata durumlarını ve kabul örneklerini tanımlar.
- Çıktı P-00–19, altı ana belge, modül kabul bağlantıları, şema eki ve birleşik üretim metnidir. Uygulama kodu aynı kalır.
- Yapısal kontrol ile bağımsız uygulama üretimi ayrı tutulur. Orijinal mesaj bulunmuyorsa geçmiş talebi sonradan üretilmiş bir alıntıyla doldurmayın.

## Bundan sonraki her görevde çoğaltılacak kayıt

| Alan | Doldurulacak bilgi |
|---|---|
| Tarih ve başlangıç sürümü | Gün ve kısa commit |
| Gereksinim ve kabul | FG, P ve AC kodları |
| Gerçekte verilen istem | Metin veya sürümlü dosya bağlantısı |
| Yapay zekâ çıktısı | Önerilen değişiklik ve etkilenen dosyalar |
| İnsan incelemesi | Kabul edilen, düzeltilen ve reddedilen kısım |
| Test | Komut, ortam, sonuç ve kanıt |
| Teslim | Commit, kalan açık ve sonraki adım |
