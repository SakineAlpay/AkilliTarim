import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:akilli_tarim/screens/uygulama_bilgileri.dart';

void main() {
  testWidgets('Türkçe karakter olmadan arama ve yanıt açma', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: const YardimEkrani(),
      ),
    );
    await t.enterText(find.byType(TextField), 'muhendise');
    await t.pumpAndSettle();
    await t.tap(find.text('Mühendise nasıl soru gönderirim?'));
    await t.pumpAndSettle();
    expect(find.textContaining('Yeni talep'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'zzz');
    await t.pumpAndSettle();
    expect(find.textContaining('Sonuç bulunamadı'), findsOneWidget);
    await t.tap(find.byTooltip('Aramayı temizle'));
    await t.pumpAndSettle();
    expect(find.text('Sık sorulan sorular'), findsOneWidget);
  });
  testWidgets('Hakkında üzerinden yardıma git ve geri dön', (t) async {
    await t.pumpWidget(
      MaterialApp(
        theme: ThemeData(splashFactory: InkRipple.splashFactory),
        home: const HakkindaEkrani(),
      ),
    );
    await t.ensureVisible(find.text('Yardım ve Destek'));
    await t.tap(find.text('Yardım ve Destek'));
    await t.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Sürüm $uygulamaSurumu'), findsOneWidget);
  });
}
