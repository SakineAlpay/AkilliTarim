import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:akilli_tarim/models/toprak_analizi/toprak_verisi.dart';
import 'package:akilli_tarim/services/toprak_analizi/mahsul_api_servisi.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final mahsulServisi = MahsulApiServisi();

  final toprakVerisi = ToprakVerisi(
    azot: 90,
    fosfor: 42,
    potasyum: 43,
    sicaklik: 20.87,
    nem: 82.0,
    ph: 6.5,
    yagis: 202.93,
  );

  // 1. Python sunucu baglanti testi
  testWidgets(
    'Python sunucu baglanti testi',
    (tester) async {
      final sonuc = await mahsulServisi.sunucuKontrolu();

      expect(sonuc, isTrue);

      debugPrint('Python sunucusuna baglanti basarili.');
    },
  );

  // 2. Gercek mahsul tahmin testi
  testWidgets(
    'Mahsul tahmin testi',
    (tester) async {
      final sonuc = await mahsulServisi.mahsulTahminiYap(
        toprakVerisi,
      );

      expect(sonuc.basarili, isTrue);
      expect(sonuc.algoritma, 'Random Forest');
      expect(sonuc.tahmin, 'rice');
      expect(sonuc.oneriler, isNotEmpty);

      debugPrint('Mahsul tahmini basarili.');
      debugPrint('Algoritma: ${sonuc.algoritma}');
      debugPrint('Tahmin: ${sonuc.tahmin}');

      for (final oneri in sonuc.oneriler) {
        debugPrint(
          '${oneri.mahsulAdi}: %${oneri.skor}',
        );
      }
    },
  );

  // 3. Dusuk skorlu mahsul uyari testi
  testWidgets(
    'Akilli mahsul uyari testi',
    (tester) async {
      final sonuc = await mahsulServisi.mahsulDegerlendir(
        toprakVerisi,
        'apple',
      );

      expect(sonuc.basarili, isTrue);
      expect(sonuc.uyari, isTrue);
      expect(sonuc.durum, 'dusuk');
      expect(sonuc.enIyiMahsul.mahsulAdi, 'rice');

      debugPrint('Akilli mahsul uyari testi basarili.');
      debugPrint('Secilen mahsul: ${sonuc.secilenMahsul}');
      debugPrint('Mahsul skoru: %${sonuc.secilenMahsulSkoru}');
      debugPrint('Uyary durumu: ${sonuc.uyari}');
      debugPrint('Mesaj: ${sonuc.mesaj}');
    },
  );

  // 4. Yuksek skorlu mahsul testi
  testWidgets(
    'Yuksek skorlu mahsul testi',
    (tester) async {
      final sonuc = await mahsulServisi.mahsulDegerlendir(
        toprakVerisi,
        'rice',
      );

      expect(sonuc.basarili, isTrue);
      expect(sonuc.uyari, isFalse);
      expect(sonuc.durum, 'yuksek');
      expect(
        sonuc.secilenMahsulSkoru,
        greaterThanOrEqualTo(70),
      );

      debugPrint('Yuksek skorlu mahsul testi basarili.');
      debugPrint('Secilen mahsul: ${sonuc.secilenMahsul}');
      debugPrint('Mahsul skoru: %${sonuc.secilenMahsulSkoru}');
    },
  );
}