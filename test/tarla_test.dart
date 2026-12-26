import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akilli_tarim/models/tarla/tarla.dart';
import 'package:akilli_tarim/services/tarla/tarla_api_servisi.dart';
import 'package:akilli_tarim/screens/tarla/tarlalarim_ekrani.dart';

Tarla testTarlasi({required int id, required String ad, required double alan}) {
  return Tarla(
    tarlaId: id,
    kullaniciId: 1,
    tarlaAdi: ad,
    il: 'Malatya',
    ilce: 'Darende',
    alanDekar: alan,
    aktif: true,
    olusturmaTarihi: DateTime(2026, 12, 17),
    guncellemeTarihi: DateTime(2026, 12, 17),
  );
}

// Gerçek sunucudan bağımsız test servisi
class TestTarlaApiServisi extends TarlaApiServisi {
  final List<Tarla> tarlalar;

  TestTarlaApiServisi(this.tarlalar) : super(baseUrl: 'http://localhost:5000');

  @override
  Future<List<Tarla>> tarlalariGetir() async {
    return List<Tarla>.from(tarlalar);
  }

  @override
  Future<List<TarlaMahsulu>> mahsulleriGetir() async {
    return [];
  }

  @override
  Future<int> tarlaEkle(Map<String, dynamic> veri) async {
    final id = tarlalar.length + 1;

    tarlalar.add(
      testTarlasi(
        id: id,
        ad: veri['tarla_adi'] as String,
        alan: (veri['alan_dekar'] as num).toDouble(),
      ),
    );

    return id;
  }
}

Future<void> ekraniAc(WidgetTester tester, TestTarlaApiServisi api) async {
  tester.view.physicalSize = const Size(900, 1000);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(MaterialApp(home: TarlalarimEkrani(apiServisi: api)));

  await tester.pumpAndSettle();
}

List<Tarla> ornekTarlalar() {
  return [
    testTarlasi(id: 1, ad: 'Bahçe Tarlası', alan: 40),
    testTarlasi(id: 2, ad: 'Köy Tarlası', alan: 50),
  ];
}

void main() {
  // ============================================
  // 1. TARLA MODEL TESTI
  // ============================================

  test('Tarla modeli JSON verisinden oluşturulmalı', () {
    final tarla = Tarla.fromJson({
      'tarla_id': 1,
      'kullanici_id': 2,
      'mahsul_id': 3,
      'mahsul_adi': 'Elma',
      'tarla_adi': 'Bahçe Tarlası',
      'il': 'Malatya',
      'ilce': 'Darende',
      'alan_dekar': 25.50,
      'aciklama': 'Test tarlası',
      'aktif': true,
      'olusturma_tarihi': '2026-12-17T10:00:00+03:00',
      'guncelleme_tarihi': '2026-12-17T10:00:00+03:00',
    });

    expect(tarla.tarlaId, 1);
    expect(tarla.kullaniciId, 2);
    expect(tarla.tarlaAdi, 'Bahçe Tarlası');
    expect(tarla.mahsulAdi, 'Elma');
    expect(tarla.alanDekar, 25.50);
    expect(tarla.konum, 'Malatya, Darende');
    expect(tarla.aktif, isTrue);
  });

  // ============================================
  // 2. BOS LISTE TESTI
  // ============================================

  testWidgets('Tarla yoksa boş liste ekranı gösterilmeli', (tester) async {
    final api = TestTarlaApiServisi([]);

    await ekraniAc(tester, api);

    expect(find.text('Henüz tarlanız bulunmuyor.'), findsOneWidget);

    expect(find.text('İlk Tarlanı Ekle'), findsOneWidget);
  });

  // ============================================
  // 3. TARLA LISTELEME TESTI
  // ============================================

  testWidgets('Tarlalar ve toplam alan doğru gösterilmeli', (tester) async {
    final api = TestTarlaApiServisi(ornekTarlalar());

    await ekraniAc(tester, api);

    expect(find.text('Bahçe Tarlası'), findsOneWidget);

    expect(find.text('Köy Tarlası'), findsOneWidget);

    expect(find.text('Kayıtlı Tarlalar (2)'), findsOneWidget);

    expect(find.text('90.00 da'), findsOneWidget);
  });

  // ============================================
  // 4. ARAMA VE TEMIZLEME TESTI
  // ============================================

  testWidgets('Tarla arama ve aramayı temizleme çalışmalı', (tester) async {
    final api = TestTarlaApiServisi(ornekTarlalar());

    await ekraniAc(tester, api);

    await tester.enterText(find.byType(TextField), 'Bahçe');

    await tester.pumpAndSettle();

    expect(find.text('Bahçe Tarlası'), findsOneWidget);

    expect(find.text('Köy Tarlası'), findsNothing);

    expect(find.text('Kayıtlı Tarlalar (1)'), findsOneWidget);

    await tester.tap(find.byTooltip('Aramayı temizle'));

    await tester.pumpAndSettle();

    expect(find.text('Kayıtlı Tarlalar (2)'), findsOneWidget);

    expect(find.text('Köy Tarlası'), findsOneWidget);
  });

  // ============================================
  // 5. YENILEME SONRASI ARAMA TESTI
  // ============================================

  testWidgets('Liste yenilendiğinde arama kutusu ve filtre uyumlu kalmalı', (
    tester,
  ) async {
    final api = TestTarlaApiServisi(ornekTarlalar());

    await ekraniAc(tester, api);

    await tester.enterText(find.byType(TextField), 'Bahçe');

    await tester.pumpAndSettle();

    final yenileme = tester.widget<RefreshIndicator>(
      find.byType(RefreshIndicator),
    );

    await yenileme.onRefresh();

    await tester.pumpAndSettle();

    final aramaKutusu = tester.widget<TextField>(find.byType(TextField));

    expect(aramaKutusu.controller!.text, 'Bahçe');

    expect(find.text('Kayıtlı Tarlalar (1)'), findsOneWidget);

    expect(find.text('Köy Tarlası'), findsNothing);
  });

  // ============================================
  // 6. YENI TARLA SONRASI FILTRE TESTI
  // ============================================

  testWidgets('Yeni tarla eklendiğinde arama temizlenmeli', (tester) async {
    final api = TestTarlaApiServisi(ornekTarlalar());

    await ekraniAc(tester, api);

    // Önce arama yap
    await tester.enterText(find.byType(TextField), 'Bahçe');

    await tester.pumpAndSettle();

    expect(find.text('Kayıtlı Tarlalar (1)'), findsOneWidget);

    // Tarla ekleme ekranını aç
    await tester.tap(find.text('Tarla Ekle'));

    await tester.pumpAndSettle();

    final alanlar = find.byType(TextFormField);

    // Tarla adı
    await tester.enterText(alanlar.at(0), 'Yeni Tarla');

    // İl
    await tester.enterText(alanlar.at(1), 'Malatya');

    // İlçe
    await tester.enterText(alanlar.at(2), 'Darende');

    // Alan
    await tester.enterText(alanlar.at(3), '20');

    final kaydetButonu = find.text('Tarlayı Kaydet');

    await tester.ensureVisible(kaydetButonu);
    await tester.tap(kaydetButonu);
    await tester.pumpAndSettle();

    expect(api.tarlalar.length, 3);

    final aramaKutusu = tester.widget<TextField>(find.byType(TextField));

    expect(aramaKutusu.controller!.text, isEmpty);

    expect(find.text('Kayıtlı Tarlalar (3)'), findsOneWidget);

    expect(find.text('110.00 da'), findsOneWidget);
  });
}
