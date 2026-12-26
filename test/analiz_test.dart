import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akilli_tarim/models/analiz/analiz.dart';
import 'package:akilli_tarim/services/analiz/analiz_api_servisi.dart';
import 'package:akilli_tarim/screens/analiz/analiz_gecmisi_ekrani.dart';
import 'package:akilli_tarim/models/tarla/tarla.dart';
import 'package:akilli_tarim/services/tarla/tarla_api_servisi.dart';
import 'package:akilli_tarim/widgets/analiz/tarla_secim_alani.dart';

Map<String, dynamic> analizVerisi({
  int id = 1,
  String tur = 'toprak_analizi',
  int tarlaId = 1,
  String tarlaAdi = 'Bahçe Tarlası',
}) {
  return {
    'analiz_id': id,
    'tarla_id': tarlaId,
    'tarla_adi': tarlaAdi,
    'analiz_turu': tur,
    'algoritma': 'Random Forest',
    'analiz_tarihi': '2026-12-17T22:00:00+03:00',
    'onerilen_mahsul': 'Pirinç',
    'oneri_skoru': 95.0,
    'secilen_mahsul': tur == 'mahsul_kontrolu' ? 'Elma' : null,
    'secilen_mahsul_skoru': tur == 'mahsul_kontrolu' ? 5.0 : null,
    'durum': tur == 'mahsul_kontrolu' ? 'dusuk' : null,
    'uyari': tur == 'mahsul_kontrolu' ? true : null,

    'azot': 90,
    'fosfor': 42,
    'potasyum': 43,
    'sicaklik': 20.87,
    'nem': 82,
    'ph': 6.5,
    'yagis': 202.93,

    'oneriler': [
      {
        'mahsul_id': 1,
        'mahsul_kodu': 'rice',
        'mahsul_adi': 'Pirinç',
        'skor': 95.0,
        'sira': 1,
      },
    ],

    'degerlendirme': tur == 'mahsul_kontrolu'
        ? {
            'mahsul_id': 2,
            'mahsul_kodu': 'apple',
            'mahsul_adi': 'Elma',
            'model_skoru': 5.0,
            'durum': 'dusuk',
            'uyari': true,
            'mesaj': 'Model skoru düşük.',
          }
        : null,
  };
}

// ============================================
// TEST ANALIZ SERVISI
// ============================================

class TestAnalizApiServisi extends AnalizApiServisi {
  final List<AnalizOzeti> analizler;

  int? istenenTarlaId;

  TestAnalizApiServisi(this.analizler)
    : super(baseUrl: 'http://localhost:5000');

  @override
  Future<List<AnalizOzeti>> analizleriGetir({int? tarlaId}) async {
    istenenTarlaId = tarlaId;

    return analizler.where((analiz) {
      return tarlaId == null || analiz.tarlaId == tarlaId;
    }).toList();
  }

  @override
  Future<AnalizDetayi> analizGetir(int analizId) async {
    final ozet = analizler.firstWhere((analiz) => analiz.analizId == analizId);

    return AnalizDetayi.fromJson(
      analizVerisi(
        id: ozet.analizId,
        tur: ozet.analizTuru,
        tarlaId: ozet.tarlaId!,
        tarlaAdi: ozet.tarlaAdi!,
      ),
    );
  }
}

// ============================================
// TEST TARLA SERVISI
// ============================================

class TestAnalizTarlaServisi extends TarlaApiServisi {
  TestAnalizTarlaServisi() : super(baseUrl: 'http://localhost:5000');

  @override
  Future<List<Tarla>> tarlalariGetir() async {
    return [
      Tarla(
        tarlaId: 1,
        kullaniciId: 1,
        tarlaAdi: 'Bahçe Tarlası',
        il: 'Malatya',
        ilce: 'Darende',
        alanDekar: 40,
        aktif: true,
        olusturmaTarihi: DateTime(2026, 12, 17),
        guncellemeTarihi: DateTime(2026, 12, 17),
      ),
    ];
  }
}

List<AnalizOzeti> ornekAnalizler() {
  return [
    AnalizOzeti.fromJson(analizVerisi()),
    AnalizOzeti.fromJson(
      analizVerisi(
        id: 2,
        tur: 'mahsul_kontrolu',
        tarlaId: 2,
        tarlaAdi: 'Köy Tarlası',
      ),
    ),
  ];
}

Future<void> ekraniAc(
  WidgetTester tester,
  TestAnalizApiServisi api, {
  int? tarlaId,
}) async {
  tester.view.physicalSize = const Size(900, 1000);
  tester.view.devicePixelRatio = 1;

  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      home: AnalizGecmisiEkrani(apiServisi: api, tarlaId: tarlaId),
    ),
  );

  await tester.pumpAndSettle();
}

void main() {
  // ============================================
  // 1. ANALIZ OZETI MODEL TESTI
  // ============================================

  test('Analiz özeti doğru oluşturulmalı', () {
    final analiz = AnalizOzeti.fromJson(analizVerisi());

    expect(analiz.analizId, 1);
    expect(analiz.tarlaId, 1);
    expect(analiz.tarlaAdi, 'Bahçe Tarlası');
    expect(analiz.algoritma, 'Random Forest');
    expect(analiz.oneriSkoru, 95);
    expect(analiz.toprakAnaliziMi, isTrue);
    expect(analiz.turAdi, 'Toprak Analizi');
  });

  // ============================================
  // 2. ANALIZ DETAY MODEL TESTI
  // ============================================

  test('Analiz detayları doğru okunmalı', () {
    final analiz = AnalizDetayi.fromJson(analizVerisi(tur: 'mahsul_kontrolu'));

    expect(analiz.toprakVerisi.azot, 90);
    expect(analiz.toprakVerisi.ph, 6.5);
    expect(analiz.oneriler.length, 1);
    expect(analiz.oneriler.first.mahsulAdi, 'Pirinç');

    expect(analiz.degerlendirme!.mahsulAdi, 'Elma');

    expect(analiz.degerlendirme!.modelSkoru, 5);

    expect(analiz.degerlendirme!.durumAdi, 'Düşük');
  });

  // ============================================
  // 3. BOS ANALIZ GECMISI
  // ============================================

  testWidgets('Analiz yoksa boş geçmiş ekranı gösterilmeli', (tester) async {
    final api = TestAnalizApiServisi([]);

    await ekraniAc(tester, api);

    expect(find.text('Henüz bir analiz bulunmuyor.'), findsOneWidget);
  });

  // ============================================
  // 4. ANALIZ LISTELEME VE FILTRELEME
  // ============================================

  testWidgets('Analizler türlerine göre filtrelenmeli', (tester) async {
    final api = TestAnalizApiServisi(ornekAnalizler());

    await ekraniAc(tester, api);

    expect(find.text('Kayıtlı Analizler (2)'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Mahsul Kontrolü'));

    await tester.pumpAndSettle();

    expect(find.text('Kayıtlı Analizler (1)'), findsOneWidget);

    expect(find.text('Elma • %5.00'), findsOneWidget);

    expect(find.text('Pirinç • %95.00'), findsNothing);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Tümü'));

    await tester.pumpAndSettle();

    expect(find.text('Kayıtlı Analizler (2)'), findsOneWidget);
  });

  // ============================================
  // 5. TARLAYA OZEL ANALIZLER
  // ============================================

  testWidgets('Yalnızca seçilen tarlanın analizleri gösterilmeli', (
    tester,
  ) async {
    final api = TestAnalizApiServisi(ornekAnalizler());

    await ekraniAc(tester, api, tarlaId: 1);

    expect(api.istenenTarlaId, 1);

    expect(find.text('Kayıtlı Analizler (1)'), findsOneWidget);

    expect(find.text('Bahçe Tarlası'), findsOneWidget);

    expect(find.text('Köy Tarlası'), findsNothing);
  });

  // ============================================
  // 6. ANALIZ DETAY EKRANINA GECIS
  // ============================================

  testWidgets('Analiz detay ekranı açılmalı', (tester) async {
    final api = TestAnalizApiServisi(ornekAnalizler());

    await ekraniAc(tester, api);

    await tester.tap(find.text('Pirinç • %95.00'));

    await tester.pumpAndSettle();

    expect(find.text('Analiz Detayı'), findsOneWidget);

    expect(find.text('Mahsul Önerileri'), findsOneWidget);

    expect(find.text('Toprak ve İklim Bilgileri'), findsOneWidget);
  });

  // ============================================
  // 7. ANALIZ ICIN TARLA SECIMI
  // ============================================

  testWidgets('Tarla seçilebilmeli ve seçim kaldırılabilmeli', (tester) async {
    int? secilenTarlaId;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              return TarlaSecimAlani(
                apiServisi: TestAnalizTarlaServisi(),

                seciliTarlaId: secilenTarlaId,

                onChanged: (deger) {
                  setState(() {
                    secilenTarlaId = deger;
                  });
                },
              );
            },
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButton<int>));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Bahçe Tarlası').last);

    await tester.pumpAndSettle();

    expect(secilenTarlaId, 1);

    await tester.tap(find.byType(DropdownButton<int>));

    await tester.pumpAndSettle();

    await tester.tap(find.text('Tarla seçmeden analiz et').last);

    await tester.pumpAndSettle();

    expect(secilenTarlaId, isNull);
  });
}
