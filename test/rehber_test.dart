import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:akilli_tarim/models/rehber/rehber.dart';
import 'package:akilli_tarim/services/rehber/rehber_api_servisi.dart';
import 'package:akilli_tarim/services/kimlik/kimlik_api_servisi.dart';

import 'package:akilli_tarim/screens/rehber/rehber_liste_ekrani.dart';
import 'package:akilli_tarim/screens/rehber/rehber_detay_ekrani.dart';
import 'package:akilli_tarim/screens/rehber/rehber_form_ekrani.dart';

// ============================================
// TEST VERILERI
// ============================================

Map<String, dynamic> ornekRehberJson({String durum = 'onaylandi'}) {
  return {
    'rehber_id': 1,
    'mahsul_id': 2,
    'muhendis_id': 10,
    'muhendis_adi': 'Test Mühendis',
    'mahsul_adi': 'Kavun',
    'mahsul_kodu': 'muskmelon',
    'gorsel_yolu': 'assets/images/kavun.jpg',
    'baslik': 'Kavun Yetiştirme Rehberi',
    'ekim_bilgisi': 'Test ekim bilgisi.',
    'hasat_bilgisi': 'Test hasat bilgisi.',
    'sulama_bilgisi': 'Test sulama bilgisi.',
    'toprak_gereksinimi': 'Test toprak bilgisi.',
    'gubreleme_bilgisi': 'Test gübreleme bilgisi.',
    'hastalik_ve_zararlilar': 'Test hastalık bilgisi.',
    'genel_aciklama': 'Test açıklaması.',
    'kaynaklar': 'Test kaynak bilgisi.',
    'onay_durumu': durum,
    'onaylayan_id': durum == 'onaylandi' ? 20 : null,
    'onay_tarihi': durum == 'onaylandi' ? '2026-12-17T12:00:00+03:00' : null,
    'red_nedeni': null,
    'olusturma_tarihi': '2026-12-17T10:00:00+03:00',
    'guncelleme_tarihi': '2026-12-17T12:00:00+03:00',
  };
}

// ============================================
// SAHTE API SERVISI
// ============================================

class SahteRehberApiServisi extends RehberApiServisi {
  String durum;
  int onaySayisi = 0;
  int olusturmaSayisi = 0;

  SahteRehberApiServisi({this.durum = 'onaylandi'});

  @override
  Future<List<Rehber>> rehberleriListele({
    String? kapsam,
    String? durum,
    String? arama,
  }) async {
    return [Rehber.fromJson(ornekRehberJson(durum: this.durum))];
  }

  @override
  Future<Rehber> rehberGetir(int rehberId) async {
    return Rehber.fromJson(ornekRehberJson(durum: durum));
  }

  @override
  Future<List<RehberMahsulu>> mahsulleriListele() async {
    return const [
      RehberMahsulu(
        mahsulId: 2,
        mahsulAdi: 'Kavun',
        mahsulKodu: 'muskmelon',
        gorselYolu: 'assets/images/kavun.jpg',
      ),
    ];
  }

  @override
  Future<int> rehberOlustur(RehberIcerigi icerik) async {
    olusturmaSayisi++;

    return 1;
  }

  @override
  Future<void> rehberOnayla(int rehberId) async {
    onaySayisi++;

    durum = 'onaylandi';
  }
}

// ============================================
// TESTLER
// ============================================

void main() {
  group('Rehber model testleri', () {
    // 1. JSON donusturme

    test('Rehber JSON verisinden oluşturulmalı', () {
      final rehber = Rehber.fromJson(ornekRehberJson());

      expect(rehber.rehberId, 1);
      expect(rehber.mahsulAdi, 'Kavun');
      expect(rehber.muhendisId, 10);
      expect(rehber.onaylandiMi, isTrue);
      expect(rehber.durumMetni, 'Onaylandı');
    });

    // 2. Durum kurallari

    test('Rehber durum kuralları doğru çalışmalı', () {
      final taslak = Rehber.fromJson(ornekRehberJson(durum: 'taslak'));

      final bekleyen = Rehber.fromJson(ornekRehberJson(durum: 'bekliyor'));

      final onayli = Rehber.fromJson(ornekRehberJson(durum: 'onaylandi'));

      final reddedilen = Rehber.fromJson(ornekRehberJson(durum: 'reddedildi'));

      expect(taslak.duzenlenebilir, isTrue);
      expect(taslak.silinebilir, isTrue);
      expect(taslak.onayaGonderilebilir, isTrue);

      expect(bekleyen.duzenlenebilir, isFalse);
      expect(bekleyen.silinebilir, isFalse);
      expect(bekleyen.onayaGonderilebilir, isFalse);

      expect(onayli.duzenlenebilir, isTrue);
      expect(onayli.silinebilir, isFalse);

      expect(reddedilen.duzenlenebilir, isTrue);
      expect(reddedilen.onayaGonderilebilir, isTrue);
    });

    // 3. Guvenli form verisi

    test('Form JSON verisinde yönetim alanları olmamalı', () {
      final rehber = Rehber.fromJson(ornekRehberJson());

      final json = rehber.icerik.toJson();

      expect(json['mahsul_id'], 2);
      expect(json.containsKey('kaynaklar'), isTrue);

      expect(json.containsKey('onay_durumu'), isFalse);
      expect(json.containsKey('muhendis_id'), isFalse);
      expect(json.containsKey('onaylayan_id'), isFalse);
    });
  });

  group('Rehber API servis testleri', () {
    // 4. API istegi

    test('Rehberler JWT token ile getirilmeli', () async {
      final istemci = MockClient((istek) async {
        expect(istek.method, 'GET');

        expect(istek.url.path, '/api/rehberler');

        expect(istek.headers['Authorization'], 'Bearer test-token');

        expect(istek.url.queryParameters['kapsam'], 'yayinda');

        return http.Response(
          jsonEncode({
            'basarili': true,
            'veri': [ornekRehberJson()],
          }),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      addTearDown(istemci.close);

      final servis = RehberApiServisi(
        baseUrl: 'http://localhost:5000',
        httpClient: istemci,
        tokenGetir: () async => 'test-token',
      );

      final rehberler = await servis.rehberleriListele(kapsam: 'yayinda');

      expect(rehberler.length, 1);
      expect(rehberler.first.mahsulAdi, 'Kavun');
    });

    // 5. API hata yonetimi

    test('Yetkisiz işlem hatası doğru yönetilmeli', () async {
      final istemci = MockClient((istek) async {
        return http.Response(
          jsonEncode({
            'basarili': false,
            'mesaj': 'Yetkisiz işlem.',
            'hata_kodu': 'YETKISIZ_ISLEM',
          }),
          403,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });

      addTearDown(istemci.close);

      final servis = RehberApiServisi(
        baseUrl: 'http://localhost:5000',
        httpClient: istemci,
        tokenGetir: () async => 'test-token',
      );

      await expectLater(
        servis.rehberOnayla(1),
        throwsA(
          isA<KimlikApiHatasi>().having(
            (hata) => hata.durumKodu,
            'durumKodu',
            403,
          ),
        ),
      );
    });

    // 6. Guvenli oturum kontrolu

    test('Token yoksa HTTP isteği gönderilmemeli', () async {
      final istemci = MockClient((istek) async {
        fail('Tokensız HTTP isteği gönderildi.');
      });

      addTearDown(istemci.close);

      final servis = RehberApiServisi(
        baseUrl: 'http://localhost:5000',
        httpClient: istemci,
        tokenGetir: () async => null,
      );

      await expectLater(
        servis.rehberleriListele(),
        throwsA(isA<KimlikApiHatasi>()),
      );
    });
  });

  group('Rehber ekran testleri', () {
    void ekranBoyutunuAyarla(WidgetTester tester) {
      tester.view.devicePixelRatio = 1;

      tester.view.physicalSize = const Size(1000, 2400);

      addTearDown(tester.view.resetDevicePixelRatio);

      addTearDown(tester.view.resetPhysicalSize);
    }

    // 7. Ciftci rehber listesi

    testWidgets('Çiftçi rehberleri görüntüleyebilmeli', (tester) async {
      ekranBoyutunuAyarla(tester);

      await tester.pumpWidget(
        MaterialApp(
          home: RehberListeEkrani(
            rol: 'CIFTCI',
            apiServisi: SahteRehberApiServisi(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Kavun Yetiştirme Rehberi'), findsOneWidget);

      expect(find.text('Rehber Ekle'), findsNothing);
    });

    // 8. Arama kontrolu

    testWidgets('Rehberler mahsul adına göre aranabilmeli', (tester) async {
      ekranBoyutunuAyarla(tester);

      await tester.pumpWidget(
        MaterialApp(
          home: RehberListeEkrani(
            rol: 'CIFTCI',
            apiServisi: SahteRehberApiServisi(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Elma');

      await tester.pumpAndSettle();

      expect(find.text('Kavun Yetiştirme Rehberi'), findsNothing);

      expect(find.text('Rehber bulunamadı'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Kavun');

      await tester.pumpAndSettle();

      expect(find.text('Kavun Yetiştirme Rehberi'), findsOneWidget);
    });

    // 9. Muhendis yetkileri

    testWidgets('Mühendis rehber oluşturma butonunu görebilmeli', (
      tester,
    ) async {
      ekranBoyutunuAyarla(tester);

      await tester.pumpWidget(
        MaterialApp(
          home: RehberListeEkrani(
            rol: 'MUHENDIS',
            apiServisi: SahteRehberApiServisi(durum: 'taslak'),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Rehber Ekle'), findsOneWidget);

      await tester.tap(find.text('Rehber Ekle'));

      await tester.pumpAndSettle();

      expect(find.text('Yeni Mahsul Rehberi'), findsOneWidget);
    });

    // 10. Form validasyonu

    testWidgets('Boş rehber formu kaydedilememeli', (tester) async {
      ekranBoyutunuAyarla(tester);

      final servis = SahteRehberApiServisi();

      await tester.pumpWidget(
        MaterialApp(home: RehberFormEkrani(apiServisi: servis)),
      );

      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Taslak Olarak Kaydet'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Taslak Olarak Kaydet'));

      await tester.pumpAndSettle();

      expect(servis.olusturmaSayisi, 0);

      expect(find.text('Bir mahsul seçiniz.'), findsOneWidget);
    });

    // 11. Ciftci detay ekrani

    testWidgets('Çiftçi detay ekranında yönetim butonları olmamalı', (
      tester,
    ) async {
      ekranBoyutunuAyarla(tester);

      await tester.pumpWidget(
        MaterialApp(
          home: RehberDetayEkrani(
            rehberId: 1,
            apiServisi: SahteRehberApiServisi(),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Kavun Yetiştirme Rehberi'), findsOneWidget);

      expect(find.text('Ekim Bilgisi'), findsOneWidget);

      expect(find.text('Rehberi Düzenle'), findsNothing);

      expect(find.text('Rehberi Onayla'), findsNothing);

      expect(find.text('Rehberi Sil'), findsNothing);
    });

    // 12. Admin onay islemi

    testWidgets('Admin bekleyen rehberi onaylayabilmeli', (tester) async {
      ekranBoyutunuAyarla(tester);

      final servis = SahteRehberApiServisi(durum: 'bekliyor');

      await tester.pumpWidget(
        MaterialApp(
          home: RehberListeEkrani(rol: 'ADMIN', apiServisi: servis),
        ),
      );

      await tester.pumpAndSettle();

      await tester.tap(find.text('Kavun Yetiştirme Rehberi'));

      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('Rehberi Onayla'),
        300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.text('Rehberi Onayla'));

      await tester.pumpAndSettle();

      await tester.tap(find.text('Onayla'));

      await tester.pumpAndSettle();

      expect(servis.onaySayisi, 1);
      expect(servis.durum, 'onaylandi');
    });
  });
}
