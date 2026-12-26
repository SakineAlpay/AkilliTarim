import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:akilli_tarim/models/profil/profil.dart';
import 'package:akilli_tarim/services/profil/profil_api_servisi.dart';
import 'package:akilli_tarim/screens/profil/bildirim_ayarlari_ekrani.dart';

Map<String, dynamic> profilVerisi(
  String rol,
  Map<String, dynamic> rolBilgileri,
) {
  return {
    'kullanici_id': 1,
    'ad': 'Test',
    'soyad': 'Kullanıcı',
    'eposta': 'test@example.com',
    'telefon': '5551234567',
    'rol': rol,
    'aktif': true,
    'bildirim_izni': true,
    'rol_bilgileri': rolBilgileri,
  };
}

// Gerçek sunucuya bağlanmadan ekranı test etmek için
class TestProfilApiServisi extends ProfilApiServisi {
  bool bildirimIzni = true;
  int guncellemeSayisi = 0;

  TestProfilApiServisi() : super(baseUrl: 'http://localhost:5000');

  @override
  Future<Profil> profilGetir() async {
    final veri = profilVerisi('CIFTCI', {'il': 'Malatya', 'ilce': 'Darende'});

    veri['bildirim_izni'] = bildirimIzni;

    return Profil.fromJson(veri);
  }

  @override
  Future<void> profilGuncelle(Map<String, dynamic> veri) async {
    bildirimIzni = veri['bildirim_izni'] as bool;
    guncellemeSayisi++;
  }
}

void main() {
  group('Profil model testleri', () {
    test('Çiftçi bilgileri doğru okunmalı', () {
      final profil = Profil.fromJson(
        profilVerisi('CIFTCI', {'il': 'Malatya', 'ilce': 'Darende'}),
      );

      expect(profil.ciftciMi, isTrue);
      expect(profil.muhendisMi, isFalse);
      expect(profil.adminMi, isFalse);
      expect(profil.rolAdi, 'Çiftçi');
      expect(profil.il, 'Malatya');
      expect(profil.ilce, 'Darende');
      expect(profil.tamAd, 'Test Kullanıcı');
    });

    test('Mühendis bilgileri doğru okunmalı', () {
      final profil = Profil.fromJson(
        profilVerisi('MUHENDIS', {
          'uzmanlik_alani': 'Toprak Bilimi',
          'diploma_numarasi': '123456',
          'onay_durumu': 'ONAYLANDI',
        }),
      );

      expect(profil.muhendisMi, isTrue);
      expect(profil.ciftciMi, isFalse);
      expect(profil.adminMi, isFalse);
      expect(profil.rolAdi, 'Ziraat Mühendisi');
      expect(profil.uzmanlikAlani, 'Toprak Bilimi');
      expect(profil.diplomaNumarasi, '123456');
      expect(profil.onayDurumu, 'ONAYLANDI');
    });

    test('Admin bilgileri doğru okunmalı', () {
      final profil = Profil.fromJson(profilVerisi('ADMIN', {}));

      expect(profil.adminMi, isTrue);
      expect(profil.ciftciMi, isFalse);
      expect(profil.muhendisMi, isFalse);
      expect(profil.rolAdi, 'Sistem Yöneticisi');
      expect(profil.il, isNull);
      expect(profil.uzmanlikAlani, isNull);
    });
  });

  group('Bildirim ayarları ekran testleri', () {
    testWidgets('Mevcut bildirim tercihi görüntülenmeli', (tester) async {
      final api = TestProfilApiServisi();

      await tester.pumpWidget(
        MaterialApp(home: BildirimAyarlariEkrani(apiServisi: api)),
      );

      await tester.pumpAndSettle();

      expect(find.text('Bildirim Ayarları'), findsOneWidget);

      final anahtar = tester.widget<SwitchListTile>(
        find.byType(SwitchListTile),
      );

      expect(anahtar.value, isTrue);

      final buton = tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Değişiklikleri Kaydet'),
      );

      expect(buton.onPressed, isNull);
    });

    testWidgets('Bildirim tercihi değiştirilebilmeli', (tester) async {
      final api = TestProfilApiServisi();

      await tester.pumpWidget(
        MaterialApp(home: BildirimAyarlariEkrani(apiServisi: api)),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.byType(SwitchListTile));

      await tester.pumpAndSettle();

      final kaydetButonu = find.widgetWithText(
        ElevatedButton,
        'Değişiklikleri Kaydet',
      );

      await tester.ensureVisible(kaydetButonu);
      await tester.tap(kaydetButonu);
      await tester.pumpAndSettle();

      expect(api.bildirimIzni, isFalse);
      expect(api.guncellemeSayisi, 1);

      expect(
        find.text('Bildirim tercihiniz başarıyla kaydedildi.'),
        findsOneWidget,
      );
    });
  });
}
