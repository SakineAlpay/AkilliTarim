# P-14 • Mahsul ve fotoğraf yönetimi

FG-026 · Önce P-01, 02, 05

## P-14.1 • Veri ve iş kuralları

ADMIN listesinde q ve model=1 veya 0 filtrelerini destekle. Yeni ad 1–100, kod küçük harfle başlar ve a-z, 0-9, alt çizgiden oluşur, en çok 50. Açıklama en çok 2000. Aynı ad veya kodda 409. PUT sırasında kimlik, kod ve doğrudan dosya yolu kabul etme. model_destegi model.classes_ üyeliğidir. Base64 fotograf isteğe bağlıdır. En çok 5 MB ve 16 megapiksel sabit JPEG, PNG, WebP kabul et. Pillow ile doğrula, yönü düzelt, 1200 piksel kutusuna sığdır, metadata olmadan UUID adlı JPEG sakla. Veritabanı hatasında yeni dosyayı kaldır.

- `mahsuller` — mahsul_id, mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu, aktif

## P-14.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| GET | `/api/admin/mahsuller` | ADMIN |
| POST | `/api/admin/mahsuller` | ADMIN |
| PUT | `/api/admin/mahsuller/{kimlik}` | ADMIN |

PUT tam ad ve açıklama taşır. fotograf isteğe bağlı base64 metindir. Form verisini JWT ile JSON olarak gönder. Sadece model filtresi 1 veya 0 kabul edilir.

**Örnek kullanım.** {"mahsul_kodu":"apricot","mahsul_adi":"Kayısı","aciklama":"Örnek kayıt"} → liste anahtarı mahsuller, kayıt anahtarı mahsul, hata anahtarı mesaj.

## P-14.3 • Mobil davranış

Toplam ve desteklenen sayısı, ad/kod arama, Tümü, Modelde ve Model dışında filtreleri, görselli satırlar ve düzenleme kalemi göster. Ekleme formunda galeri, kamera, önizleme ve seçimi geri alma sun. Yeni görsel yoksa ilk kayıtta assets/images/tarim.jpg, güncellemede eski görsel korunur. /static/mahsuller/ yollarını sunucudan aç. Kod açıklaması ve form alanları çakışmasın.

## P-14.4 • Kabul ve teslim

**AC-14.Ü** — Başlangıçta 22/22, ilk kayısı eklemesinde 23/22. Model dışı filtrede kayısı bulunur. JPEG açılıp kaydedilir. Bozuk görsel eski dosyayı değiştirmez.

Şu hedefleri oluştur veya güncelle. `lib/screens/admin/katalog_ekrani.dart` · `lib/services/katalog_api.dart` · `backend/routes/katalog.py`

`backend/tests/test_katalog.py` içinde `test_fotograf` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/14-katalog.md) · [Üretim sırası](README.md)
