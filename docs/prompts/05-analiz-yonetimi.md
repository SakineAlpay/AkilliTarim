# P-05 • Tahmin, uygunluk ve analiz geçmişi

FG-008, FG-009, FG-011 · Önce P-04

## P-05.1 • Veri ve iş kuralları

CSV etiket sütunu label. Özellik sırasını N, P, K, temperature, humidity, ph, rainfall olarak kilitle. Bool, eksik ve sonlu olmayan değerleri reddet. Sıcaklık hariç değerler negatif olamaz, nem en çok 100, pH en çok 14. Eğitim ve test ayrımı %80/%20, stratify=y, random_state=42. RandomForestClassifier ile 200 ağaç, min_samples_split=5 ve random_state=42 kullan. Modeli, model_adi ve oznitelikler ile birlikte sakla. predict_proba skorlarını yüzdeye çevir. Pozitif ilk üçü büyükten küçüğe iki ondalıkla oneriler listesine koy. Uygunlukta secilen_mahsul model sınıfı olmalı. Yuvarlamadan önce ≥70 yuksek, ≥40 orta, kalan dusuk. Son ikisinde uyari=true. Seçilen hariç üç pozitif alternatife kadar göster. Kayıtlı uçlarda kendi tarla_id değerini doğrula. Kayıt ve çocuk satırlarını tek işlemde yaz. Açık tahmin uçları kullanıcı geçmişine erişmesin.

- `toprak_analizleri` — analiz_id, kullanici_id, tarla_id, azot, fosfor, potasyum, sicaklik, nem, ph, yagis, algoritma, analiz_turu, analiz_tarihi
- `mahsul_onerileri` — oneri_id, analiz_id, mahsul_id, skor, sira
- `mahsul_degerlendirmeleri` — degerlendirme_id, analiz_id, secilen_mahsul_id, model_skoru, durum, uyari, mesaj

## P-05.2 • Servis sözleşmesi

| Yöntem | Yol | Erişim |
|---|---|---|
| POST | `/api/analizler/toprak` | CIFTCI |
| POST | `/api/analizler/mahsul-kontrolu` | CIFTCI |
| GET | `/api/analizler` | CIFTCI |
| GET | `/api/analizler/{analiz_id}` | CIFTCI |
| POST | `/api/mahsul/tahmin` | Açık |
| POST | `/api/mahsul/degerlendir` | Açık |

Kayıtlı analiz için 201, geçmişte isteğe bağlı tarla_id filtresi. Kontrol yanıtında secilen_mahsul, secilen_mahsul_skoru, durum, uyari, mesaj, en_iyi_mahsul, alternatifler, girilen_veriler alanlarını destekle.

**Örnek kullanım.** {"N":90,"P":42,"K":43,"temperature":20.88,"humidity":82,"ph":6.5,"rainfall":202.9} • Uygunluk için secilen_mahsul="rice" ekle. Tahmin yanıtında algoritma, tahmin, oneriler[{mahsul,skor}], girilen_veriler ve kayıtlı istekte analiz_id ile tarla_id olsun.

## P-05.3 • Mobil davranış

Analiz formunda isteğe bağlı tarla ve yedi sayısal giriş göster. Uygunluk modunda modeldeki ürünleri seçtir. Sonuçta birinci mahsul, skor, alternatifler ve giriş özeti yer alsın. Skoru tarımsal başarı garantisi olarak sunma. Geçmişi tarla bazında filtrele, detayda kayıt anındaki değerleri göster.

## P-05.4 • Kabul ve teslim

**AC-05.Ü** — pH 14 kabul edilir, 14,1 reddedilir. Katalogdaki model dışı kayısı tahmin seçeneği olamaz. Başka kullanıcı analiz detayını göremez.

Şu hedefleri oluştur veya güncelle. `lib/screens/analiz` · `lib/screens/toprak_analizi` · `lib/screens/mahsul_kontrolu` · `backend/services/mahsul_tahmin_servisi.py` · `backend/routes/analiz_routes.py`

`backend/tests/test_analiz_api.py` içinde `test_tarlaya_bagli_analiz` senaryosunu kapsa. Kabul ölçütündeki diğer durumlar için ayrıca test yaz. İlgili Flutter akışında bir başarılı ve bir başarısız senaryo çalıştır. Gerçek çıktı, değiştirdiğin dosyalar ve doğrulanamayan maddeleri bildir.

[Modül ve ek kabul ölçütleri](../moduller/05-analiz-yonetimi.md) · [Üretim sırası](README.md)
