const simgeler = ['N', 'P', 'K'];
const adlar = ['Toplam azot', 'Olsen fosforu', 'Değişebilir potasyum'];
const birimler = ['%', 'mg/kg', 'mg/kg'];
const araliklar = ['0,09–0,17', '8–25', '140–370'];
const anahtarlar = [
  'toplam_azot_yuzde',
  'olsen_p_mg_kg',
  'degisebilir_k_mg_kg',
];
const etiket = {'dusuk': 'Düşük', 'yeterli': 'Yeterli', 'yuksek': 'Yüksek'};
double? olcum(String s, int i) {
  final v = s.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(v)) return null;
  final n = double.tryParse(v);
  return n != null && n.isFinite && n <= (i == 0 ? 100 : 1000000) ? n : null;
}

String yerel(num x) =>
    x.toString().replaceFirst(RegExp(r'\.0$'), '').replaceAll('.', ',');

class Besin {
  final int id;
  final String tarla, mahsul, metin;
  final List<num> deger;
  final List<String> durum;
  final DateTime zaman;
  Besin(Map<String, dynamic> j)
    : id = j['degerlendirme_id'],
      tarla = j['tarla_adi'] ?? 'Tarla kaydı yok',
      mahsul = j['mahsul_adi'],
      metin = j['oneri_metni'],
      deger = [j['azot'], j['fosfor'], j['potasyum']],
      durum = [j['azot_durumu'], j['fosfor_durumu'], j['potasyum_durumu']],
      zaman = DateTime.parse(j['olusturma_tarihi'])
          .toUtc()
          .add(const Duration(hours: 3));
  String get tarih =>
      zaman.toIso8601String().split('T').first.split('-').reversed.join('.');
}
