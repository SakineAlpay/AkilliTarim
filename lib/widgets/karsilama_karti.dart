import '../screens/toprak_analizi/toprak_analizi_ekrani.dart';

import 'package:material_ui/material_ui.dart';
import '../utils/renkler.dart';

class KarsilamaKarti extends StatelessWidget {
  const KarsilamaKarti({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,

      decoration: BoxDecoration(
        color: UygulamaRenkleri.anaRenk,
        borderRadius: BorderRadius.circular(18),
      ),

      clipBehavior: Clip.antiAlias,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // Tarım görseli
          Image.asset(
            'assets/images/tarim.jpg',
            width: double.infinity,
            height: 110,
            fit: BoxFit.cover,
          ),

          Padding(
            padding: const EdgeInsets.all(14),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // Slogan
                const Text(
                  'Toprağını tanı, geleceğini yetiştir.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    height: 1.2,
                  ),
                ),

                const SizedBox(height: 6),

                // Açıklama
                const Text(
                  'Toprağınıza uygun mahsulleri keşfedin '
                  've üretiminizi planlayın.',
                  style: TextStyle(
                    color: Color(0xFFDCEBD5),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 12),

                // Yeni analiz butonu
                SizedBox(
                  width: double.infinity,

                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => const ToprakAnaliziEkrani(),
                    )),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: UygulamaRenkleri.anaRenk,

                      minimumSize: const Size(0, 44),

                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),

                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,

                      children: [
                        Icon(
                          Icons.science_outlined,
                          size: 20,
                        ),

                        SizedBox(width: 8),

                        Text('Yeni analiz yap'),

                        SizedBox(width: 8),

                        Icon(
                          Icons.arrow_forward,
                          size: 17,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
