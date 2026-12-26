import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akilli_tarim/main.dart';
import 'package:akilli_tarim/screens/kimlik/baslangic_ekrani.dart';

void main() {
  testWidgets(
    'Akıllı Tarım uygulaması başarıyla başlatılmalı',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.byType(MaterialApp), findsOneWidget);
      expect(find.byType(BaslangicEkrani), findsOneWidget);
    },
  );

  testWidgets(
    'Oturum kontrolünde yükleniyor ekranı gösterilmeli',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.text('Akıllı Tarım'), findsOneWidget);

      expect(
        find.byType(CircularProgressIndicator),
        findsOneWidget,
      );

      expect(
        find.text('İşleminiz gerçekleştiriliyor...'),
        findsOneWidget,
      );
    },
  );
}