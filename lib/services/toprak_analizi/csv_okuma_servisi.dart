import 'package:flutter/services.dart';

import '../../models/toprak_analizi/toprak_verisi.dart';
import '../../models/toprak_analizi/mahsul_kaydi.dart';

class CsvOkumaServisi {

  Future<List<MahsulKaydi>> verileriOku() async {

    // CSV dosyasını assets klasöründen oku.
    final String csvIcerigi = await rootBundle.loadString(
      'assets/Crop_recommendation.csv',
    );

    // Dosyayı satırlara ayır.
    final List<String> satirlar = csvIcerigi.split('\n');

    final List<MahsulKaydi> kayitlar = [];

    // İlk satır sütun başlıkları olduğu için 1'den başla.
    for (int i = 1; i < satirlar.length; i++) {

      final String satir = satirlar[i].trim();

      // Boş satırları atla.
      if (satir.isEmpty) {
        continue;
      }

      final List<String> sutunlar = satir.split(',');

      // Sütun sayısını kontrol et.
      if (sutunlar.length != 8) {
        throw FormatException(
          '${i + 1}. satırda sütun sayısı hatalı.',
        );
      }

      // Toprak ve iklim verilerini oluştur.
      final ToprakVerisi toprakVerisi = ToprakVerisi(
        azot: double.parse(sutunlar[0]),
        fosfor: double.parse(sutunlar[1]),
        potasyum: double.parse(sutunlar[2]),
        sicaklik: double.parse(sutunlar[3]),
        nem: double.parse(sutunlar[4]),
        ph: double.parse(sutunlar[5]),
        yagis: double.parse(sutunlar[6]),
      );

      // Mahsul kaydını oluştur.
      final MahsulKaydi kayit = MahsulKaydi(
        toprakVerisi: toprakVerisi,
        mahsulAdi: sutunlar[7].trim(),
      );

      // Kaydı listeye ekle.
      kayitlar.add(kayit);
    }

    return kayitlar;
  }
}