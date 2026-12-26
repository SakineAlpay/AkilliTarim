
import 'package:material_ui/material_ui.dart';
import '../utils/renkler.dart';

class TarimsalUyarilar extends StatelessWidget {
  const TarimsalUyarilar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        // Bölüm başlığı
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children: [
            const Text(
              'Tarımsal Uyarılar',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: UygulamaRenkleri.anaRenk,
              ),
            ),

            TextButton(
              onPressed: () {
                // Uyarılar ekranı daha sonra bağlanacak.
              },

              child: const Text(
                'Tümünü gör',
                style: TextStyle(
                  fontSize: 12,
                  color: UygulamaRenkleri.anaRenk,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        // Uyarı kartlarının bulunduğu alan
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            color: UygulamaRenkleri.beyaz,
            borderRadius: BorderRadius.circular(18),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),

          child: Column(
            children: [

              // Don uyarısı
              uyariKarti(
                'Don riski',
                'Gece sıcaklıklarının düşmesi bekleniyor. '
                'Hassas mahsullerinizi koruyun.',
                Icons.ac_unit,
                const Color(0xFF4B8FB8),
                const Color(0xFFE5F0FC),
              ),

              const Divider(height: 24),

              // Sıcaklık uyarısı
              uyariKarti(
                'Yüksek sıcaklık',
                'Sıcaklık artışına karşı sulama '
                'planınızı gözden geçirin.',
                Icons.wb_sunny_outlined,
                const Color(0xFFB17C32),
                const Color(0xFFFFF0D9),
              ),

              const Divider(height: 24),

              // Yağış uyarısı
              uyariKarti(
                'Yoğun yağış',
                'Yağış öncesinde tarla drenajını '
                'kontrol edin.',
                Icons.water_drop_outlined,
                const Color(0xFF4B8FB8),
                const Color(0xFFE4F1F9),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Gösterilen uyarılar örnek verilerdir.',
          style: TextStyle(
            fontSize: 11,
            color: Color(0xFF68766A),
          ),
        ),
      ],
    );
  }

  // Ortak uyarı kartı metodu
  Widget uyariKarti(
    String baslik,
    String aciklama,
    IconData ikon,
    Color ikonRengi,
    Color ikonArkaPlani,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        // Uyarı ikonu
        Container(
          width: 44,
          height: 44,

          decoration: BoxDecoration(
            color: ikonArkaPlani,
            borderRadius: BorderRadius.circular(12),
          ),

          child: Icon(
            ikon,
            size: 25,
            color: ikonRengi,
          ),
        ),

        const SizedBox(width: 12),

        // Uyarı bilgileri
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [

              Text(
                baslik,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: UygulamaRenkleri.yaziRengi,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                aciklama,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.4,
                  color: Color(0xFF68766A),
                ),
              ),

              const SizedBox(height: 5),

              Text(
                'Örnek uyarı',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: ikonRengi,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 5),

        const Icon(
          Icons.chevron_right,
          size: 20,
          color: Color(0xFF68766A),
        ),
      ],
    );
  }
}
