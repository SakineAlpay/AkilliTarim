import '../danismanlik/danismanlik_ekrani.dart';

import 'package:material_ui/material_ui.dart';

import '../profil/profil_navigasyonu.dart';
import '../bildirimler_ekrani.dart';

import '../../models/kimlik/kullanici.dart';

import '../rehber/rehber_liste_ekrani.dart';

class MuhendisAnaEkrani extends StatelessWidget {
  final Kullanici kullanici;
  final Future<void> Function() cikisYap;
  final Future<void> Function() profilYenile;
  final Future<void> Function() yenidenGiris;

  const MuhendisAnaEkrani({
    super.key,
    required this.kullanici,
    required this.cikisYap,
    required this.profilYenile,
    required this.yenidenGiris,
  });

  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);
  static const _metinRengi = Color(0xFF26382B);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,
      appBar: AppBar(
        title: const Text('Mühendis Paneli'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
        actions: [
          IconButton(
            onPressed: cikisYap,
            tooltip: 'Çıkış Yap',
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _karsilamaKarti(),
            const SizedBox(height: 28),
            const Text(
              'Çalışma Alanınız',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _metinRengi,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final sutunSayisi = constraints.maxWidth >= 700 ? 3 : 2;

                return GridView.count(
                  crossAxisCount: sutunSayisi,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.05,
                  children: [
                    _modulKarti(
                      context,
                      'Danışmanlık Talepleri',
                      Icons.question_answer_outlined,
                      const Color(0xFF205B39),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DanismanlikEkrani(
                            muhendis: true,
                            bolum: 'talepler',
                          ),
                        ),
                      ),
                    ),
                    _modulKarti(
                      context,
                      'Toprak Analizleri',
                      Icons.science_outlined,
                      const Color(0xFF4B8FB8),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DanismanlikEkrani(
                            muhendis: true,
                            bolum: 'analizler',
                          ),
                        ),
                      ),
                    ),
                    _modulKarti(
                      context,
                      'Uzman Tavsiyelerim',
                      Icons.assignment_outlined,
                      const Color(0xFFD5A34F),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const DanismanlikEkrani(
                            muhendis: true,
                            bolum: 'tavsiyeler',
                          ),
                        ),
                      ),
                    ),
                    _modulKarti(
                      context,
                      'Mahsul Rehberi',
                      Icons.grass_rounded,
                      const Color(0xFF81AD68),

                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const RehberListeEkrani(rol: 'MUHENDIS'),
                          ),
                        );
                      },
                    ),
                    _modulKarti(
                      context,
                      'Bildirimler',
                      Icons.notifications_outlined,
                      const Color(0xFF8976B5),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const BildirimlerEkrani(muhendis: true),
                        ),
                      ),
                    ),
                    _modulKarti(
                      context,
                      'Profilim',
                      Icons.person_outline,
                      const Color(0xFF205B39),
                      onTap: () => profilNavigasyonu(
                        context,
                        cikisYap: cikisYap,
                        profilYenile: profilYenile,
                        yenidenGiris: yenidenGiris,
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _karsilamaKarti() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF205B39), Color(0xFF4F8758)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.agriculture_rounded, color: Colors.white, size: 46),
          const SizedBox(height: 16),
          Text(
            'Hoş geldiniz, ${kullanici.ad}',
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ziraat Mühendisi',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          const SizedBox(height: 16),
          const Text(
            'Bilginizle çiftçilere rehberlik edin, '
            'daha verimli bir tarıma katkı sağlayın.',
            style: TextStyle(color: Colors.white, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _modulKarti(
    BuildContext context,
    String baslik,
    IconData ikon,
    Color renk, {
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap:
            onTap ??
            () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$baslik modülü henüz hazır değil.')),
              );
            },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: renk.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(ikon, color: renk, size: 30),
              ),
              const SizedBox(height: 12),
              Flexible(
                child: Text(
                  baslik,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _metinRengi,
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
