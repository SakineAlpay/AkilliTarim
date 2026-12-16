import 'package:flutter/material.dart';

import '../../models/toprak_analizi/mahsul_degerlendirme_sonucu.dart';
import '../../models/toprak_analizi/mahsul_onerisi.dart';
import '../../utils/renkler.dart';
import '../../utils/mahsul_bilgileri.dart';

class MahsulKontrolSonucEkrani extends StatelessWidget {
  final MahsulDegerlendirmeSonucu sonuc;

  const MahsulKontrolSonucEkrani({
    super.key,
    required this.sonuc,
  });

  // Skorun yazim bicimi
  String skorMetni(double skor) {
    return '%${skor.toStringAsFixed(2).replaceAll('.', ',')}';
  }

  // Skora gore renk belirleme
  Color skorRengi(double skor) {
    if (skor >= 70) {
      return UygulamaRenkleri.anaRenk;
    }

    if (skor >= 40) {
      return Colors.orange.shade800;
    }

    return Colors.red.shade700;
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

  // Mahsul fotografi
  Widget mahsulGorseli(String mahsulAdi) {
    return Image.asset(
      'assets/images/mahsuller/$mahsulAdi.jpg',
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,

      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: const Color(0xFFE5EFDE),
          alignment: Alignment.center,

          child: const Icon(
            Icons.eco_outlined,
            size: 40,
            color: UygulamaRenkleri.anaRenk,
          ),
        );
      },
    );
  }

  // Skor cubugu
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

  // Akilli uyari karti
  Widget uyariKarti() {
    final renk = sonuc.durum == 'orta'
        ? Colors.orange.shade800
        : sonuc.uyari
            ? Colors.red.shade700
            : UygulamaRenkleri.anaRenk;

    final baslik = sonuc.uyari
        ? 'Mahsul Uyarısı'
        : 'Olumlu Değerlendirme';

    final String aciklama;

    if (sonuc.durum == 'yuksek') {
      aciklama =
          'Seçilen mahsul yüksek model skoruna sahiptir.';
    } else if (sonuc.durum == 'orta') {
      aciklama =
          'Seçilen mahsul orta düzey model skoruna sahiptir. '
          'Alternatif mahsulleri inceleyiniz.';
    } else {
      aciklama =
          'Seçilen mahsulün model skoru düşüktür. '
          'Alternatif mahsulleri değerlendiriniz.';
    }

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: renk.withValues(alpha: 0.20),
        ),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            sonuc.uyari
                ? Icons.warning_amber_rounded
                : Icons.check_circle_outline,

            size: 32,
            color: renk,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  baslik,
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: renk,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  aciklama,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    color: renk,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Kullanicinin sectigi mahsul
  Widget secilenMahsulKarti() {
    final skor = sonuc.secilenMahsulSkoru;
    final renk = skorRengi(skor);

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
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          SizedBox(
            height: 200,
            width: double.infinity,
            child: mahsulGorseli(
              sonuc.secilenMahsul,
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                const Text(
                  'SEÇİLEN MAHSUL',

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
                          sonuc.secilenMahsul,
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
                      skorMetni(skor),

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
                    borderRadius:
                        BorderRadius.circular(20),
                  ),

                  child: Text(
                    skorDurumu(skor),

                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: renk,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                skorCubugu(skor),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Mahsul oneri karti
  Widget oneriKarti(
    MahsulOnerisi oneri, {
    bool enIyi = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),

      decoration: BoxDecoration(
        color: enIyi
            ? const Color(0xFFE5EFDE)
            : Colors.white,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(
          color: const Color(0xFFDCE5D9),
        ),
      ),

      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: SizedBox(
              width: 80,
              height: 80,

              child: mahsulGorseli(
                oneri.mahsulAdi,
              ),
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  MahsulBilgileri.turkceIsim(
                    oneri.mahsulAdi,
                  ),

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: UygulamaRenkleri.anaRenk,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  enIyi
                      ? 'Modelin ilk önerisi'
                      : 'Alternatif mahsul',

                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF68766A),
                  ),
                ),

                const SizedBox(height: 10),

                skorCubugu(oneri.skor),
              ],
            ),
          ),

          const SizedBox(width: 10),

          Text(
            skorMetni(oneri.skor),

            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: skorRengi(oneri.skor),
            ),
          ),
        ],
      ),
    );
  }

  // Kullaniciya model hakkinda bilgi
  Widget bilgilendirmeKarti() {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFFFFF0D9),
        borderRadius: BorderRadius.circular(14),
      ),

      child: const Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,

        children: [
          Icon(
            Icons.info_outline,
            color: Color(0xFF99753B),
          ),

          SizedBox(width: 10),

          Expanded(
            child: Text(
              'Bu değerlendirme makine öğrenmesi '
              'modelinin veri setine dayalı tahminidir. '
              'Model skorları gerçek tarımsal uygunluk '
              'veya yetişme garantisi değildir.',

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
    final enIyiMahsul = sonuc.enIyiMahsul;

    // Ayni mahsulun tekrar gosterilmesini onle.
    final alternatifler = sonuc.alternatifler
        .where(
          (oneri) =>
              oneri.mahsulAdi != enIyiMahsul.mahsulAdi &&
              oneri.mahsulAdi != sonuc.secilenMahsul,
        )
        .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),

      appBar: AppBar(
        title: const Text('Mahsul Değerlendirmesi'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),

          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [
              uyariKarti(),

              const SizedBox(height: 20),

              secilenMahsulKarti(),

              if (enIyiMahsul.mahsulAdi !=
                  sonuc.secilenMahsul) ...[

                const SizedBox(height: 26),

                bolumBasligi(
                  'En Yüksek Skorlu Mahsul',
                ),

                const SizedBox(height: 14),

                oneriKarti(
                  enIyiMahsul,
                  enIyi: true,
                ),
              ],

              if (alternatifler.isNotEmpty) ...[
                const SizedBox(height: 18),

                bolumBasligi(
                  'Alternatif Mahsuller',
                ),

                const SizedBox(height: 14),

                for (final oneri in alternatifler)
                  oneriKarti(oneri),
              ],

              const SizedBox(height: 20),

              bilgilendirmeKarti(),

              const SizedBox(height: 18),

              Center(
                child: Text(
                  'Analiz yöntemi: ${sonuc.algoritma}',

                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF68766A),
                  ),
                ),
              ),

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
                    'Yeni Değerlendirme Yap',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        UygulamaRenkleri.anaRenk,

                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(14),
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