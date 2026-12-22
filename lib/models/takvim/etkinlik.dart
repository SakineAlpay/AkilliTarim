const turler = {
  'ekim': 'Ekim',
  'sulama': 'Sulama',
  'gubreleme': 'Gübreleme',
  'ilaclama': 'İlaçlama',
  'hasat': 'Hasat',
  'bakim': 'Bakım',
  'diger': 'Diğer',
};
String iso(DateTime gun) => gun.toIso8601String().split('T').first;
String tarih(DateTime gun) => iso(gun).split('-').reversed.join('.');

class Etkinlik {
  final int id;
  final int? tarlaId;
  final String? tarla, not;
  final String baslik, tur;
  final DateTime ilk;
  final DateTime? son;
  final bool bitti, gecikti;
  Etkinlik.fromJson(Map<String, dynamic> j)
    : id = j['etkinlik_id'],
      tarlaId = j['tarla_id'],
      tarla = j['tarla_adi'],
      not = j['aciklama'],
      baslik = j['baslik'],
      tur = j['etkinlik_turu'],
      ilk = DateTime.parse(j['baslangic_tarihi']),
      son = DateTime.tryParse(j['bitis_tarihi'] ?? ''),
      bitti = j['tamamlandi'],
      gecikti = j['gecikti'];
  bool kapsar(DateTime gun) => !gun.isBefore(ilk) && !gun.isAfter(son ?? ilk);
}
