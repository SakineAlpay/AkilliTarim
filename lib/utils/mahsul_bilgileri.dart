class MahsulBilgileri {
  MahsulBilgileri._();

  static const Map<String, String> mahsulIsimleri = {
    'rice': 'Pirinç',
    'maize': 'Mısır',
    'chickpea': 'Nohut',
    'kidneybeans': 'Barbunya Fasulyesi',
    'pigeonpeas': 'Güvercin Bezelyesi',
    'mothbeans': 'Moth Fasulyesi',
    'mungbean': 'Maş Fasulyesi',
    'blackgram': 'Siyah Maş Fasulyesi',
    'lentil': 'Mercimek',
    'pomegranate': 'Nar',
    'banana': 'Muz',
    'mango': 'Mango',
    'grapes': 'Üzüm',
    'watermelon': 'Karpuz',
    'muskmelon': 'Kavun',
    'apple': 'Elma',
    'orange': 'Portakal',
    'papaya': 'Papaya',
    'coconut': 'Hindistan Cevizi',
    'cotton': 'Pamuk',
    'jute': 'Jüt',
    'coffee': 'Kahve',
  };

  static String turkceIsim(String mahsulAdi) {
    return mahsulIsimleri[
          mahsulAdi.trim().toLowerCase()
        ] ??
        mahsulAdi;
  }
}