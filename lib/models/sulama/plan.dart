class Plan {
  final int? id;
  final String tarih, metin, durum, litre, konum;
  final num isi, yagis, nem;
  Plan(Map<String, dynamic> v)
    : id = v['plan_id'],
      tarih = (v['planlanan_tarih'] as String).split('-').reversed.join('.'),
      metin = v['oneri_metni'],
      durum = v['durum'] ?? 'gerekmiyor',
      litre = litreYaz(v['onerilen_su_litre'].toString()),
      konum = [v['tarla_adi'], v['mahsul_adi']].whereType<String>().join(' · '),
      isi = v['sicaklik'],
      yagis = v['beklenen_yagis'],
      nem = v['toprak_nemi'];
}

const alanlar = [
  'toprak_nemi',
  'tarla_kapasitesi',
  'solma_noktasi',
  'kok_derinligi_cm',
  'izinli_tuketim_orani',
];
double? oku(String s) => double.tryParse(s.trim().replaceAll(',', '.'));
String? kontrol(int i, String s) {
  final x = oku(s);
  if (x == null || !x.isFinite) return 'Sayısal değer girin.';
  if (i == 3) {
    return x > 0 && x <= 10000 ? null : 'Geçerli bir kök derinliği girin.';
  }
  if (i == 4) return x > 0 && x <= 1 ? null : '0’dan büyük, en fazla 1 olmalı.';
  return x >= 0 && x <= 100 ? null : '0 ile 100 arasında olmalı.';
}

String litreYaz(String deger) {
  final parca = deger.split('.');
  final tam = parca.first.replaceAllMapped(
    RegExp(r'\d(?=(\d{3})+$)'),
    (m) => '${m[0]}.',
  );
  final kesir = parca.length == 1 ? '00' : parca.last.padRight(2, '0');
  return '$tam,$kesir';
}
