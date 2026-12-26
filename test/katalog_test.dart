import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:akilli_tarim/screens/admin/katalog_ekrani.dart';
import 'package:akilli_tarim/services/katalog_api.dart';

class SahteKatalog extends KatalogApi {
  final satirlar = <MahsulSatiri>[
    {
      'mahsul_id': 1,
      'mahsul_adi': 'Pirinç',
      'mahsul_kodu': 'rice',
      'model_destegi': true,
      'gorsel_yolu': 'assets/images/mahsuller/rice.jpg',
    },
  ];
  @override
  Future<List<MahsulSatiri>> liste() async => satirlar;
  @override
  Future<MahsulSatiri> kaydet(int? id, MahsulSatiri veri) async {
    if (id != null) {
      expect(veri.containsKey('mahsul_kodu'), false);
      satirlar.first.addAll(veri);
      return satirlar.first;
    }
    satirlar.add({
      ...veri,
      'mahsul_id': 2,
      'model_destegi': false,
      'gorsel_yolu': 'assets/images/tarim.jpg',
    });
    return satirlar.last;
  }
}

void main() {
  Future<void> ac(WidgetTester t) async {
    await t.pumpWidget(MaterialApp(home: KatalogEkrani(api: SahteKatalog())));
    await t.pumpAndSettle();
  }

  Future<void> bas(WidgetTester t, String ad) async {
    await t.ensureVisible(find.text(ad));
    await t.pumpAndSettle();
    await t.tap(find.text(ad));
    await t.pumpAndSettle();
  }

  testWidgets('Model filtresi ve kod arama', (t) async {
    await ac(t);
    await bas(t, 'Model dışında');
    expect(find.text('Pirinç'), findsNothing);
    await bas(t, 'Tümü');
    await t.enterText(find.byType(TextField), 'rice');
    await t.pumpAndSettle();
    expect(find.text('Pirinç'), findsOneWidget);
  });
  testWidgets('Boş form kaydedilmez', (t) async {
    await ac(t);
    await bas(t, 'Mahsul ekle');
    expect(find.text('Galeri'), findsOneWidget);
    expect(find.text('Kamera'), findsOneWidget);
    await bas(t, 'Kaydet');
    expect(find.text('Mahsul adı gerekli'), findsOneWidget);
  });
  testWidgets('Eklenen mahsul listede görünür', (t) async {
    await ac(t);
    await bas(t, 'Mahsul ekle');
    await t.enterText(find.byType(TextFormField).first, 'Kayısı');
    await t.enterText(find.byType(TextFormField).at(1), 'apricot');
    await bas(t, 'Kaydet');
    expect(find.text('Kayısı'), findsOneWidget);
  });
  testWidgets('Düzenleme kodu değiştirmez', (t) async {
    await ac(t);
    await bas(t, 'Pirinç');
    await t.enterText(find.byType(TextFormField).first, 'Çeltik');
    await bas(t, 'Kaydet');
    expect(find.text('Çeltik'), findsOneWidget);
  });
}
