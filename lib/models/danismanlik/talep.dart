const durumlar = {
  'bekliyor': 'Bekliyor',
  'kabul_edildi': 'Kabul edildi',
  'reddedildi': 'Reddedildi',
  'tamamlandi': 'Yanıtlandı',
  'iptal_edildi': 'İptal edildi',
};

class Muhendis {
  final int id;
  final String ad, uzmanlik;
  Muhendis(Map<String, dynamic> j)
    : id = j['muhendis_id'],
      ad = '${j["ad"]} ${j["soyad"]}',
      uzmanlik = j['uzmanlik_alani'];
}

class Talep {
  final int id;
  final int? analiz;
  final String ciftci, muhendis, baslik, soru, durum, tarih;
  final String? neden, yanit, yanitBaslik;
  Talep(Map<String, dynamic> j)
    : id = j['talep_id'],
      analiz = j['analiz_id'],
      ciftci = j['ciftci_adi'],
      muhendis = j['muhendis_adi'],
      baslik = j['baslik'],
      soru = j['aciklama'],
      durum = j['durum'],
      neden = j['red_nedeni'],
      yanit = j['tavsiye_metni'],
      yanitBaslik = j['tavsiye_basligi'],
      tarih = (j['olusturma_tarihi'] as String)
          .split('T')
          .first
          .split('-')
          .reversed
          .join('.');
  bool get paylasildi =>
      analiz != null && (durum == 'kabul_edildi' || durum == 'tamamlandi');
  bool goster(String bolum) => switch (bolum) {
    'analizler' => paylasildi,
    'tavsiyeler' => yanit != null,
    _ => true,
  };
}
