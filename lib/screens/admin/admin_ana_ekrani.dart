import 'katalog_ekrani.dart';
import 'package:material_ui/material_ui.dart';

import 'bolge_uyari_ekrani.dart';
import '../profil/profil_navigasyonu.dart';

import '../../models/kimlik/kullanici.dart';

import 'muhendis_basvurulari_ekrani.dart';
import 'kullanici_yonetimi_ekrani.dart';
import 'sistem_istatistikleri_ekrani.dart';
import '../rehber/rehber_liste_ekrani.dart';

class AdminAnaEkrani extends StatelessWidget {
  final Kullanici kullanici;
  final Future<void> Function() cikisYap;
  final Future<void> Function() profilYenile;
  final Future<void> Function() yenidenGiris;

  const AdminAnaEkrani({
    super.key,
    required this.kullanici,
    required this.cikisYap,
    required this.profilYenile,
    required this.yenidenGiris,
  });

  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);
  static const _metinRengi = Color(0xFF26382B);

  // ============================================
  // EKRAN GECISI
  // ============================================

  void _ekranAc(BuildContext context, Widget ekran) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => ekran));
  }

  // ============================================
  // CIKIS ONAYI
  // ============================================

  Future<void> _cikisOnayi(BuildContext context) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.logout_rounded,
            color: Color(0xFFC94C4C),
            size: 42,
          ),

          title: const Text('Çıkış Yap'),

          content: const Text(
            'Yönetici hesabınızdan çıkış yapmak '
            'istediğinizden emin misiniz?',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Vazgeç'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFC94C4C),
                foregroundColor: Colors.white,
              ),

              child: const Text('Çıkış Yap'),
            ),
          ],
        );
      },
    );

    if (!context.mounted) return;

    if (onay == true) {
      cikisYap();
    }
  }

  // ============================================
  // ANA EKRAN
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: const Text('Yönetim Paneli'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,

        actions: [
          IconButton(
            onPressed: () => _cikisOnayi(context),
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
              'Sistem Yönetimi',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: _metinRengi,
              ),
            ),

            const SizedBox(height: 16),

            // MUHENDIS BASVURULARI
            _yonetimKarti(
              context,
              'Mühendis Başvuruları',
              'Başvuruları inceleyin, onaylayın veya reddedin.',
              Icons.fact_check_outlined,
              const Color(0xFFD5A34F),

              hedefEkran: const MuhendisBasvurulariEkrani(),
            ),

            // KULLANICI YONETIMI
            _yonetimKarti(
              context,
              'Kullanıcı Yönetimi',
              'Çiftçi ve mühendis hesaplarını yönetin.',
              Icons.manage_accounts_outlined,
              const Color(0xFF4B8FB8),

              hedefEkran: const KullaniciYonetimiEkrani(),
            ),

            // MAHSUL YONETIMI
            _yonetimKarti(
              context,
              'Mahsul Yönetimi',
              'Mahsul ekleyin, düzenleyin ve model desteğini inceleyin.',
              Icons.eco_outlined,
              const Color(0xFF29745A),
              hedefEkran: const KatalogEkrani(),
            ),
            _yonetimKarti(
  context,
  'Mahsul Rehberi Onayları',
  'Rehberleri inceleyin, onaylayın veya reddedin.',
  Icons.menu_book_outlined,
  const Color(0xFF81AD68),

  hedefEkran: const RehberListeEkrani(
    rol: 'ADMIN',
  ),
),

            // TARIMSAL UYARILAR
            _yonetimKarti(
              context,
              'Tarımsal Uyarılar',
              'Sistem genelindeki tarımsal uyarıları yönetin.',
              Icons.warning_amber_rounded,
              const Color(0xFFC94C4C),
              hedefEkran: const BolgeUyariEkrani(),
            ),

            // SISTEM ISTATISTIKLERI
            _yonetimKarti(
              context,
              'Sistem İstatistikleri',
              'Uygulamanın genel durumunu inceleyin.',
              Icons.bar_chart_rounded,
              const Color(0xFF8976B5),

              hedefEkran: const SistemIstatistikleriEkrani(),
            ),

            // PROFIL
            _yonetimKarti(
              context,
              'Profilim',
              'Hesap bilgilerinizi düzenleyin.',
              Icons.person_outline,
              _anaRenk,
              onTap: () => profilNavigasyonu(
                context,
                cikisYap: cikisYap,
                profilYenile: profilYenile,
                yenidenGiris: yenidenGiris,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // KARSILAMA KARTI
  // ============================================

  Widget _karsilamaKarti() {
    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF163D29), Color(0xFF205B39)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.admin_panel_settings_outlined,
            color: Colors.white,
            size: 48,
          ),

          const SizedBox(height: 16),

          Text(
            'Hoş geldiniz, ${kullanici.ad}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Sistem Yöneticisi',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),

          const SizedBox(height: 16),

          const Text(
            'Akıllı Tarım platformunun kullanıcılarını '
            've içeriklerini tek merkezden yönetin.',
            style: TextStyle(color: Colors.white, height: 1.5),
          ),
        ],
      ),
    );
  }

  // ============================================
  // YONETIM MODULU KARTLARI
  // ============================================

  Widget _yonetimKarti(
    BuildContext context,
    String baslik,
    String aciklama,
    IconData ikon,
    Color renk, {
    Widget? hedefEkran,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),

        child: InkWell(
          borderRadius: BorderRadius.circular(18),

          onTap:
              onTap ??
              () {
                if (hedefEkran != null) {
                  _ekranAc(context, hedefEkran);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$baslik modülü geliştirme aşamasında.'),
                    ),
                  );
                }
              },

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,

                  decoration: BoxDecoration(
                    color: renk.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: Icon(ikon, color: renk, size: 28),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        baslik,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _metinRengi,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        aciklama,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 8),

                const Icon(Icons.chevron_right_rounded, color: _anaRenk),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
