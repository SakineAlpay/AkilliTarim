import 'bildirimler_ekrani.dart';
import 'package:material_ui/material_ui.dart';

import '../models/kimlik/kullanici.dart';
import '../utils/renkler.dart';
import '../widgets/karsilama_karti.dart';
import '../widgets/hava_durumu_karti.dart';
import '../widgets/tarim_araclari.dart';

class AnaSayfa extends StatelessWidget {
  final Kullanici kullanici;

  final VoidCallback takvimAc, tarlalarAc;
  const AnaSayfa({super.key, required this.tarlalarAc, required this.takvimAc, required this.kullanici});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,

      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.eco, color: UygulamaRenkleri.anaRenk, size: 28),

            SizedBox(width: 8),

            Text('Akıllı Tarım'),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Bildirimler',
            onPressed: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => BildirimlerEkrani(takvimAc: takvimAc),
            )),
            icon: const Icon(Icons.notifications_none, size: 26),
          ),
        ],
      ),

      body: SafeArea(
        top: false,

        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),

          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                'Bereketli hasatlar, ${kullanici.ad}! 🌿',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: UygulamaRenkleri.yaziRengi,
                ),
              ),

              const SizedBox(height: 4),

              const Text(
                'Bugün toprağınız için ne yapalım?',
                style: TextStyle(fontSize: 13, color: Color(0xFF68766A)),
              ),

              const SizedBox(height: 14),

              const KarsilamaKarti(),

              const SizedBox(height: 14),

              const HavaDurumuKarti(),

              const SizedBox(height: 14),

              TarimAraclari(tarlalarAc: tarlalarAc, takvimAc: takvimAc),

              const SizedBox(height: 20),

              const SizedBox(height: 14),
            ],
          ),
        ),
      ),
    );
  }
}
