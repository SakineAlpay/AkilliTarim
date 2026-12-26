import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:akilli_tarim/services/bolge_api.dart';
import 'package:akilli_tarim/screens/admin/bolge_uyari_ekrani.dart';

class Sahte extends BolgeApi {
  final kayitlar = <Uyari>[
    Uyari({
      'id': 1,
      'surum': 1,
      'il': 'Malatya',
      'ilce': 'Hekimhan',
      'seviye': 'orta',
      'bitis': '2035-01-02',
      'baslik': 'Örnek',
      'mesaj': 'Deneme',
    }),
  ];
  @override
  Future<List<Uyari>> liste() async => kayitlar;
  @override
  Future<void> sil(Uyari u) async {
    kayitlar.clear();
  }

  @override
  Future<void> kaydet(Map<String, dynamic> v, Uyari? u) async {
    kayitlar[0] = Uyari({...v, 'id': 1, 'surum': 2});
  }
}

void main() {
  Future<void> ac(WidgetTester t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: BolgeUyariEkrani(api: Sahte()),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tikla(WidgetTester t, String s) async {
    await t.ensureVisible(find.text(s).last);
    await t.pumpAndSettle();
    await t.tap(find.text(s).last);
    await t.pumpAndSettle();
  }

  testWidgets('Silme öncesi onay ve liste yenileme', (t) async {
    await ac(t);
    await tikla(t, 'Sil');
    await tikla(t, 'Vazgeç');
    expect(find.text('Örnek'), findsOneWidget);
    await tikla(t, 'Sil');
    await tikla(t, 'Sil');
    expect(find.textContaining('Henüz uyarı yok'), findsOneWidget);
  });
  testWidgets('Boş form yayımlanmaz', (t) async {
    await ac(t);
    await tikla(t, 'Yeni uyarı');
    await tikla(t, 'Yayını kontrol et');
    expect(find.text('Bu alanı doldurun.'), findsNWidgets(3));
  });
  testWidgets('Düzenleme ve bölge onayı', (t) async {
    await ac(t);
    await tikla(t, 'Düzenle');
    await t.enterText(find.byType(TextFormField).first, 'Güncel');
    await tikla(t, 'Yayını kontrol et');
    expect(
      find.textContaining('Malatya / Hekimhan bölgesinde'),
      findsOneWidget,
    );
    await tikla(t, 'Yayımla');
    expect(find.text('Güncel'), findsOneWidget);
  });
}
