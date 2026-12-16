
import 'package:flutter/material.dart';
import '../utils/renkler.dart';

class HavaDurumuKarti extends StatelessWidget {
  const HavaDurumuKarti({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // Kart başlığı
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              const Text(
                'Hava Durumu',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: UygulamaRenkleri.anaRenk,
                ),
              ),

              IconButton(
                onPressed: () {},

                icon: const Icon(
                  Icons.refresh,
                  size: 22,
                  color: UygulamaRenkleri.anaRenk,
                ),
              ),
            ],
          ),

          // Konum bilgisi
          const Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: UygulamaRenkleri.anaRenk,
              ),

              SizedBox(width: 4),

              Text(
                'Malatya, Darende',
                style: TextStyle(
                  color: Color(0xFF68766A),
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Sıcaklık ve hava durumu
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,

            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    '24°C',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: UygulamaRenkleri.yaziRengi,
                    ),
                  ),

                  Text(
                    'Parçalı bulutlu',
                    style: TextStyle(
                      color: Color(0xFF68766A),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),

              Icon(
                Icons.wb_cloudy_outlined,
                size: 55,
                color: UygulamaRenkleri.mavi,
              ),
            ],
          ),

          const SizedBox(height: 6),

          const Divider(),

          const SizedBox(height: 6),

          // Nem, rüzgâr ve yağış bilgileri
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Expanded(
                child: havaBilgisi(
                  Icons.water_drop_outlined,
                  '%65',
                  'Nem',
                  UygulamaRenkleri.mavi,
                ),
              ),

              Expanded(
                child: havaBilgisi(
                  Icons.air,
                  '12 km/sa',
                  'Rüzgâr',
                  UygulamaRenkleri.yardimciRenk,
                ),
              ),

              Expanded(
                child: havaBilgisi(
                  Icons.water_drop,
                  '%20',
                  'Yağış ihtimali',
                  UygulamaRenkleri.mavi,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Haftalık hava tahmini
          SizedBox(
            width: double.infinity,

            child: TextButton(
              onPressed: () {},

              style: TextButton.styleFrom(
                backgroundColor: UygulamaRenkleri.arkaPlan,
                foregroundColor: UygulamaRenkleri.anaRenk,

                padding: const EdgeInsets.all(10),

                minimumSize: const Size(0, 44),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),

              child: const Row(
                children: [
                  Icon(
                    Icons.calendar_month_outlined,
                    size: 20,
                  ),

                  SizedBox(width: 8),

                  Expanded(
                    child: Text(
                      '7 günlük hava tahmini',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),

                  Icon(
                    Icons.chevron_right,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Örnek hava durumu verileri',
            style: TextStyle(
              fontSize: 10,
              color: Color(0xFF68766A),
            ),
          ),
        ],
      ),
    );
  }

  // Tekrarlanan hava bilgileri
  Widget havaBilgisi(
    IconData ikon,
    String deger,
    String baslik,
    Color renk,
  ) {
    return Column(
      children: [
        Icon(
          ikon,
          size: 24,
          color: renk,
        ),

        const SizedBox(height: 5),

        Text(
          deger,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: UygulamaRenkleri.yaziRengi,
          ),
        ),

        const SizedBox(height: 3),

        Text(
          baslik,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF68766A),
          ),
        ),
      ],
    );
  }
}
