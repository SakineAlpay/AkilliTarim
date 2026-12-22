const gelirler = {
  'mahsul_satisi': 'Mahsul satışı',
  'devlet_destegi': 'Devlet desteği',
  'diger_gelir': 'Diğer gelir',
};
const giderler = {
  'tohum': 'Tohum',
  'gubre': 'Gübre',
  'ilac': 'İlaç',
  'sulama': 'Sulama',
  'yakit': 'Yakıt',
  'iscilik': 'İşçilik',
  'ekipman': 'Ekipman',
  'diger_gider': 'Diğer gider',
};
const adlar = {...gelirler, ...giderler};
const aylar = [
  'Tüm yıl',
  'Ocak',
  'Şubat',
  'Mart',
  'Nisan',
  'Mayıs',
  'Haziran',
  'Temmuz',
  'Ağustos',
  'Eylül',
  'Ekim',
  'Kasım',
  'Aralık',
];
String? tutarOku(String s) {
  final t = s.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,12}(\.\d{1,2})?$').hasMatch(t)) return null;
  final p = t.split('.');
  final tam = int.parse(p.first);
  final kesir = p.length == 1 ? '00' : p.last.padRight(2, '0');
  return tam == 0 && kesir == '00' ? null : '$tam.$kesir';
}

String tl(String n) {
  final p = n.replaceFirst('-', '').split('.');
  final s = p.first.replaceAllMapped(
    RegExp(r'\d(?=(\d{3})+$)'),
    (m) => '${m[0]}.',
  );
  return '${n.startsWith("-") ? "−" : ""}$s,${p.last} ₺';
}

String tarih(DateTime d) => d.toIso8601String().split('T').first;
String gun(DateTime d) => tarih(d).split('-').reversed.join('.');

class Kayit {
  final int id;
  final int? tarlaId;
  final String? tarla, aciklama;
  final String kategori, tutar;
  final bool gelir;
  final DateTime zaman;
  Kayit(Map<String, dynamic> j)
    : id = j['kayit_id'],
      tarlaId = j['tarla_id'],
      tarla = j['tarla_adi'],
      aciklama = j['aciklama'],
      kategori = j['kategori'],
      tutar = j['tutar'],
      gelir = j['islem_turu'] == 'gelir',
      zaman = DateTime.parse(j['islem_tarihi']);
}

class Rapor {
  final List<Kayit> kayitlar;
  final String gelir, gider, net;
  final Map<String, String> dagilim;
  Rapor(Map<String, dynamic> j)
    : kayitlar = (j['kayitlar'] as List).map((x) => Kayit(x)).toList(),
      gelir = j['ozet']['gelir'],
      gider = j['ozet']['gider'],
      net = j['ozet']['net'],
      dagilim = Map<String, String>.from(j['ozet']['kategoriler']);
}
