import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/foundation.dart';

import 'package:akilli_tarim/services/toprak_analizi/csv_okuma_servisi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('CSV dosyası başarıyla okunmalı', () async {

    final servis = CsvOkumaServisi();

    final kayitlar = await servis.verileriOku();

    // Toplam kayıt sayısını kontrol et.
    expect(kayitlar.length, 2200);

    // İlk kaydı al.
    final ilkKayit = kayitlar.first;

    // İlk kaydın değerlerini kontrol et.
    expect(ilkKayit.mahsulAdi, 'rice');
    expect(ilkKayit.toprakVerisi.azot, 90);
    expect(ilkKayit.toprakVerisi.fosfor, 42);
    expect(ilkKayit.toprakVerisi.potasyum, 43);

    // Sonuçları terminale yazdır.
    debugPrint('==============================');
    debugPrint('CSV başarıyla okundu!');
    debugPrint('Toplam kayıt: ${kayitlar.length}');
    debugPrint('==============================');

    debugPrint('İlk mahsul: ${ilkKayit.mahsulAdi}');
    debugPrint('Azot: ${ilkKayit.toprakVerisi.azot}');
    debugPrint('Fosfor: ${ilkKayit.toprakVerisi.fosfor}');
    debugPrint('Potasyum: ${ilkKayit.toprakVerisi.potasyum}');
    debugPrint('Sıcaklık: ${ilkKayit.toprakVerisi.sicaklik}');
    debugPrint('Nem: ${ilkKayit.toprakVerisi.nem}');
    debugPrint('pH: ${ilkKayit.toprakVerisi.ph}');
    debugPrint('Yağış: ${ilkKayit.toprakVerisi.yagis}');

    debugPrint('==============================');
  });
}