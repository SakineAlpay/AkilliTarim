import '../screens/danismanlik/danismanlik_ekrani.dart';
import '../screens/besin/besin_ekrani.dart';
import '../screens/sulama/sulama_ekrani.dart';
import '../screens/gelir_gider/gelir_gider_ekrani.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/renkler.dart';
import '../screens/toprak_analizi/toprak_analizi_ekrani.dart';
import '../screens/mahsul_kontrolu/mahsul_kontrol_ekrani.dart';
import '../screens/analiz/analiz_gecmisi_ekrani.dart';
import '../screens/rehber/rehber_liste_ekrani.dart';

class TarimAraclari extends StatelessWidget {
  final VoidCallback takvimAc, tarlalarAc;
  const TarimAraclari({super.key, required this.tarlalarAc, required this.takvimAc});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Tarım Araçları',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: UygulamaRenkleri.anaRenk,
          ),
        ),

        const SizedBox(height: 4),

        const Text(
          'Üretiminizi akıllıca yönetin.',
          style: TextStyle(
            fontSize: 13,
            color: Color(0xFF68766A),
          ),
        ),

        const SizedBox(height: 14),

        Material(
          color: const Color(0xFFE5EFDE),
          borderRadius: BorderRadius.circular(16),
          child: ListTile(
            leading: const Icon(Icons.forum_outlined, color: UygulamaRenkleri.anaRenk),
            title: const Text('Mühendise danış', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text('Talep oluştur ve yanıtlarını gör'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => const DanismanlikEkrani(),
            )),
          ),
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: 0.95,

          children: [
            aracKarti(
              'Toprak Analizi',
              Icons.science_outlined,
              const Color(0xFF205B39),
              const Color(0xFFE5EFDE),

              onTap: () {
                Navigator.push(
                  context,

                  MaterialPageRoute(
                    builder: (_) =>
                        const ToprakAnaliziEkrani(),
                  ),
                );
              },
            ),

            aracKarti(
              'Mahsul Kontrolü',
              Icons.gpp_maybe_outlined,
              const Color(0xFFB17C32),
              const Color(0xFFFFF0D9),

              onTap: () {
                Navigator.push(
                  context,

                  MaterialPageRoute(
                    builder: (_) =>
                        const MahsulKontrolEkrani(),
                  ),
                );
              },
            ),

            aracKarti(
              'Tarlalarım',
              Icons.agriculture_outlined,
              const Color(0xFF547B36),
              const Color(0xFFEAF0DA),
              onTap: tarlalarAc,
            ),

            aracKarti(
              'Analiz Geçmişi',
              Icons.history,
              const Color(0xFF527DA8),
              const Color(0xFFE6EFF8),

              onTap: () {
                Navigator.push(
                  context,

                  MaterialPageRoute(
                    builder: (_) =>
                        const AnalizGecmisiEkrani(),
                  ),
                );
              },
            ),

            aracKarti(
              'Mahsul Rehberi',
              Icons.menu_book_outlined,
               const Color(0xFF205B39),
               const Color(0xFFE5EFDE),

              onTap: () {
                  Navigator.push(
                 context,
                MaterialPageRoute(
                 builder: (_) => const RehberListeEkrani(
                   rol: 'CIFTCI',
              ),
             ),
           );
      },
),

            aracKarti(
              'Tarım Takvimi',
              Icons.calendar_month_outlined,
              const Color(0xFF99753B),
              const Color(0xFFF8EFDD),
              onTap: takvimAc,
            ),

            aracKarti(
              'Gelir - Gider',
              Icons.account_balance_wallet_outlined,
              const Color(0xFF527B46),
              const Color(0xFFE8F0E3),
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => const GelirGiderEkrani(),
              )),
            ),

            aracKarti(
              'Akıllı Sulama',
              Icons.water_drop_outlined,
              const Color(0xFF4B8FB8),
              const Color(0xFFE4F1F9),
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => const SulamaEkrani(),
              )),
            ),

            aracKarti(
              'Toprak Besinleri',
              Icons.grass,
              const Color(0xFF806044),
              const Color(0xFFF3EADF),
              onTap: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => const BesinEkrani(),
              )),
            ),
          ],
        ),
      ],
    );
  }

  Widget aracKarti(
    String baslik,
    IconData ikon,
    Color ikonRengi,
    Color ikonArkaPlani, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: UygulamaRenkleri.beyaz,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: onTap,

        child: Padding(
          padding: const EdgeInsets.all(8),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              Container(
                width: 42,
                height: 42,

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

              const SizedBox(height: 8),

              Flexible(
                child: Text(
                  baslik,
                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: UygulamaRenkleri.yaziRengi,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}