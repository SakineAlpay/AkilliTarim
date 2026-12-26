import 'package:flutter_test/flutter_test.dart';
import 'package:akilli_tarim/screens/sulama/sulama_ekrani.dart';
import 'package:akilli_tarim/models/sulama/plan.dart';

void main() {
  test('Sulama oranı mahsul koduna göre seçilir', () {
    expect(sulamaOranlari['apricot'], 0.5);
    expect(sulamaOranlari['cotton'], 0.65);
    expect(sulamaOranlari['coffee'], 0.4);
    expect(oku('0,50'), 0.5);
  });
  test('Bilinmeyen ürüne veya pirince varsayılan oran verilmez', () {
    expect(sulamaOranlari['yeni'], isNull);
    expect(sulamaOranlari['rice'], isNull);
  });
}
