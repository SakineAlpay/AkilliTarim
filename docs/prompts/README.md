# PDD izleme dizini

İlk altı istem daha önce kaydedildi. Aşağıdaki kayıtlar Git geçmişi ve mevcut kod üzerinden sonradan çıkarılan doğrulama görevleridir. Geçmişte kullanılan komutların birebir dökümü değildir. Commit bağlantıları değişikliklerin kapsamını gösterir. Test dosyaları başlangıç noktasıdır, her kabul ölçütünün geçtiği anlamına gelmez.

| Gereksinim | İstem | Değişiklik | Test dosyası |
|---|---|---|---|
| FG-013/014 | [Hava ve risk](07-hava_durumu.md) | 6776961 | [test_hava_durumu_api.py](../../backend/tests/test_hava_durumu_api.py) |
| FG-015 | [Takvim](08-takvim.md) | 6776961 | [test_takvim_api.py](../../backend/tests/test_takvim_api.py) |
| FG-016 | [Gelir ve gider](09-gelir_gider.md) | 4c9d938 | [test_gelir_gider_api.py](../../backend/tests/test_gelir_gider_api.py) |
| FG-017 | [Sulama](10-sulama.md) | 550f9fa, f218c25 | [test_sulama_hesaplama.py](../../backend/tests/test_sulama_hesaplama.py) |
| FG-018 | [Besin değerlendirmesi](11-besin.md) | 79f70f2, f218c25 | [test_bahce.py](../../backend/tests/test_bahce.py) |
| FG-019–021 | [Danışmanlık](12-danismanlik.md) | 009d6e0 | [test_danismanlik_servisi.py](../../backend/tests/test_danismanlik_servisi.py) |
| FG-024/025 | [Yönetici işlemleri](13-admin.md) | 3c58d47 | [test_admin_api.py](../../backend/tests/test_admin_api.py) |
| FG-026 | [Mahsul kataloğu](14-katalog.md) | 363cca5 | [test_katalog.py](../../backend/tests/test_katalog.py) |
| FG-027/029 | [Bölgesel bildirimler](15-bolge.md) | c284ffc | [test_bolge_api.py](../../backend/tests/test_bolge_api.py) |

## Yeni değişiklikler

Önce ilgili gereksinimi ve kabul ölçütünü yazın. Ardından gerçek istemi, tarihi, değiştirilen dosyaları, test komutunu, sonucu ve commit kimliğini ekleyin. Gerçek oturum kaydı olmayan durumlarda bu eksikliği açıkça belirtin.
