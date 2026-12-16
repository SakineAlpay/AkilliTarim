import 'package:flutter/material.dart';

import '../../models/toprak_analizi/mahsul_tahmin_sonucu.dart';
import '../../models/toprak_analizi/mahsul_onerisi.dart';
import '../../utils/renkler.dart';
import '../../utils/mahsul_bilgileri.dart';

class ToprakAnaliziSonucEkrani extends StatelessWidget {
  final MahsulTahminSonucu sonuc;

  const ToprakAnaliziSonucEkrani({
    super.key,
    required this.sonuc,
  });

  String skorMetni(double skor) {
    return '%${skor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  String skorDurumu(double skor) {
    if (skor >= 70) {
      return 'Yüksek model skoru';
    }

    if (skor >= 40) {
      return 'Orta model skoru';
    }

    return 'Düşük model skoru';
  }

  Color skorRengi(double skor) {
    if (skor >= 70) {
      return UygulamaRenkleri.anaRenk;
    }

    if (skor >= 40) {
      return Colors.orange.shade800;
    }

    return Colors.red.shade700;
  }

  // Mahsul fotoğrafını getirir.
  Widget mahsulGorseli(String mahsulAdi) {
    return Image.asset(
      'assets/images/mahsuller/$mahsulAdi.jpg',
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,

      // Görsel yüklenemezse bitki ikonu göster.
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: const Color(0xFFE5EFDE),
          alignment: Alignment.center,
          child: const Icon(
            Icons.eco_outlined,
            size: 45,
            color: UygulamaRenkleri.anaRenk,
          ),
        );
      },
    );
  }

  // Yüzdelik skor çubuğu
  Widget skorCubugu(double skor) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(
        value: (skor / 100).clamp(0.0, 1.0).toDouble(),
        minHeight: 8,
        backgroundColor: const Color(0xFFE5EFDE),
        valueColor: AlwaysStoppedAnimation<Color>(
          skorRengi(skor),
        ),
      ),
    );
  }

  // Analiz tamamlandı kartı
  Widget basariKarti() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFE5EFDE),
        borderRadius: BorderRadius.circular(16),
      ),

      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: UygulamaRenkleri.anaRenk,
            size: 32,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Analiz tamamlandı',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: UygulamaRenkleri.anaRenk,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${sonuc.algoritma} ile değerlendirildi.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF68766A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // En yüksek skorlu mahsul kartı
  Widget anaMahsulKarti(MahsulOnerisi oneri) {
    final renk = skorRengi(oneri.skor);

    return Container(
      width: double.infinity,

      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFDCE5D9),
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          SizedBox(
            height: 200,
            width: double.infinity,
            child: mahsulGorseli(oneri.mahsulAdi),
          ),

          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'EN YÜKSEK SKORLU MAHSUL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: Color(0xFF68766A),
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        MahsulBilgileri.turkceIsim(
                          oneri.mahsulAdi,
                        ),

                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: UygulamaRenkleri.anaRenk,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Text(
                      skorMetni(oneri.skor),
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: renk,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),

                  decoration: BoxDecoration(
                    color: renk.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    skorDurumu(oneri.skor),
                    style: TextStyle(
                      color: renk,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                skorCubugu(oneri.skor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Alternatif mahsul kartları
  Widget alternatifMahsulKarti(
    MahsulOnerisi oneri,
    int sira,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFDCE5D9),
        ),
      ),

      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: SizedBox(
              width: 76,
              height: 76,
              child: mahsulGorseli(oneri.mahsulAdi),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  MahsulBilgileri.turkceIsim(
                    oneri.mahsulAdi,
                  ),

                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: UygulamaRenkleri.yaziRengi,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '$sira. sıradaki tahmin',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF68766A),
                  ),
                ),

                const SizedBox(height: 8),

                skorCubugu(oneri.skor),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Text(
            skorMetni(oneri.skor),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: skorRengi(oneri.skor),
            ),
          ),
        ],
      ),
    );
  }

  // Girilen değerleri biçimlendirir.
  String degerGetir(
    String anahtar, {
    String birim = '',
  }) {
    final deger = sonuc.girilenVeriler[anahtar];

    if (deger is! num) {
      return '-';
    }

    final metin = deger == deger.roundToDouble()
        ? deger.toStringAsFixed(0)
        : deger.toStringAsFixed(2).replaceAll('.', ',');

    return birim.isEmpty ? metin : '$metin $birim';
  }

  Widget degerKarti(
    String baslik,
    String deger,
    IconData ikon,
  ) {
    return Container(
      padding: const EdgeInsets.all(10),

      decoration: BoxDecoration(
        color: const Color(0xFFF5F7F2),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            ikon,
            size: 22,
            color: UygulamaRenkleri.anaRenk,
          ),

          const SizedBox(height: 6),

          Text(
            baslik,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF68766A),
            ),
          ),

          const SizedBox(height: 4),

          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              deger,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: UygulamaRenkleri.yaziRengi,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Kullanıcının analiz ettiği toprak ve iklim değerleri
  Widget analizDegerleriKarti() {
    return Container(
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),

      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.05,

        children: [
          degerKarti(
            'Azot',
            degerGetir('N'),
            Icons.science_outlined,
          ),

          degerKarti(
            'Fosfor',
            degerGetir('P'),
            Icons.science_outlined,
          ),

          degerKarti(
            'Potasyum',
            degerGetir('K'),
            Icons.science_outlined,
          ),

          degerKarti(
            'Toprak pH',
            degerGetir('ph'),
            Icons.biotech_outlined,
          ),

          degerKarti(
            'Sıcaklık',
            degerGetir('temperature', birim: '°C'),
            Icons.thermostat_outlined,
          ),

          degerKarti(
            'Hava nemi',
            degerGetir('humidity', birim: '%'),
            Icons.water_drop_outlined,
          ),

          degerKarti(
            'Yağış',
            degerGetir('rainfall', birim: 'mm'),
            Icons.grain,
          ),
        ],
      ),
    );
  }

  // Bilgilendirme kartı
  Widget bilgilendirmeKarti() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF0D9),
        borderRadius: BorderRadius.circular(14),
      ),

      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            Icons.info_outline,
            color: Color(0xFF99753B),
          ),

          SizedBox(width: 10),

          Expanded(
            child: Text(
              'Bu sonuçlar makine öğrenmesi modelinin '
              'veri setine dayalı tahminleridir. '
              'Gerçek tarımsal uygunluk veya yetişme '
              'garantisi değildir.',

              style: TextStyle(
                fontSize: 12,
                height: 1.5,
                color: Color(0xFF806044),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget bolumBasligi(String baslik) {
    return Text(
      baslik,
      style: const TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.bold,
        color: UygulamaRenkleri.anaRenk,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oneriler = sonuc.oneriler;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),

      appBar: AppBar(
        title: const Text('Analiz Sonucu'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              basariKarti(),

              const SizedBox(height: 20),

              if (oneriler.isNotEmpty)
                anaMahsulKarti(oneriler.first),

              if (oneriler.isEmpty)
                const Text(
                  'Gösterilecek mahsul önerisi bulunamadı.',
                ),

              if (oneriler.length > 1) ...[
                const SizedBox(height: 26),

                bolumBasligi('Alternatif Mahsuller'),

                const SizedBox(height: 14),

                for (int i = 1; i < oneriler.length; i++)
                  alternatifMahsulKarti(
                    oneriler[i],
                    i + 1,
                  ),
              ],

              const SizedBox(height: 24),

              bolumBasligi('Analiz Edilen Değerler'),

              const SizedBox(height: 14),

              analizDegerleriKarti(),

              const SizedBox(height: 20),

              bilgilendirmeKarti(),

              const SizedBox(height: 22),

              SizedBox(
                width: double.infinity,
                height: 55,

                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  icon: const Icon(Icons.refresh),

                  label: const Text(
                    'Yeni Analiz Yap',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: UygulamaRenkleri.anaRenk,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 15),
            ],
          ),
        ),
      ),
    );
  }
}