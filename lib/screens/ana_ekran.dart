import 'takvim/takvim_ekrani.dart';
import 'package:flutter/material.dart';

import 'profil/profil_navigasyonu.dart';

import '../models/kimlik/kullanici.dart';
import '../utils/renkler.dart';
import '../widgets/navigation/alt_menu.dart';
import 'ana_sayfa.dart';
import 'tarla/tarlalarim_ekrani.dart';

class AnaEkran extends StatefulWidget {
  final Kullanici kullanici;
  final Future<void> Function() cikisYap;
  final Future<void> Function() profilYenile;
  final Future<void> Function() yenidenGiris;

  const AnaEkran({
    super.key,
    required this.kullanici,
    required this.cikisYap,
    required this.profilYenile,
    required this.yenidenGiris,
  });

  @override
  State<AnaEkran> createState() => _AnaEkranState();
}

class _AnaEkranState extends State<AnaEkran> {
  int seciliIndex = 0;

  void ekranDegistir(int index) {
    setState(() {
      seciliIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> ekranlar = [
      AnaSayfa(tarlalarAc: () => ekranDegistir(1), kullanici: widget.kullanici, takvimAc: () => ekranDegistir(2)),

      const TarlalarimEkrani(),

      TakvimEkrani(aktif: seciliIndex == 2),

      _ayarlarEkrani(),
    ];

    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,

      body: IndexedStack(index: seciliIndex, children: ekranlar),

      bottomNavigationBar: AltMenu(
        seciliIndex: seciliIndex,
        secimDegisti: ekranDegistir,
      ),
    );
  }

  // ============================================
  // AYARLAR EKRANI
  // ============================================

  Widget _ayarlarEkrani() {
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,

      appBar: AppBar(title: const Text('Ayarlar')),

      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _profilKarti(),

            const SizedBox(height: 28),

            const Text(
              'Hesap Ayarları',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: UygulamaRenkleri.yaziRengi,
              ),
            ),

            const SizedBox(height: 14),

            _ayarKarti(
              'Profil Bilgilerim',
              'Kişisel bilgilerinizi görüntüleyin.',
              Icons.person_outline,
              onTap: () => _profilAc(ProfilHedefi.profil),
            ),

            _ayarKarti(
              'Şifre Değiştir',
              'Hesabınızın güvenliğini yönetin.',
              Icons.lock_outline,
              onTap: () => _profilAc(ProfilHedefi.sifre),
            ),

            _ayarKarti(
              'Bildirim Ayarları',
              'Bildirim tercihlerinizi düzenleyin.',
              Icons.notifications_outlined,
              onTap: () => _profilAc(ProfilHedefi.bildirim),
            ),

            const SizedBox(height: 24),

            const Text(
              'Uygulama',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: UygulamaRenkleri.yaziRengi,
              ),
            ),

            const SizedBox(height: 14),

            _ayarKarti(
              'Yardım ve Destek',
              'Uygulama hakkında yardım alın.',
              Icons.help_outline,
            ),

            _ayarKarti(
              'Hakkında',
              'Akıllı Tarım uygulama bilgileri.',
              Icons.info_outline,
            ),

            const SizedBox(height: 28),

            _cikisButonu(),

            const SizedBox(height: 20),

            const Text(
              'Akıllı Tarım • Sürüm 1.0.0',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF68766A)),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // PROFIL KARTI
  // ============================================

  Widget _profilKarti() {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF205B39), Color(0xFF4F8758)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),

      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.kullanici.tamAd,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  widget.kullanici.eposta,
                  style: const TextStyle(fontSize: 13, color: Colors.white70),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Çiftçi Hesabı',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  // ============================================
  // AYAR KARTLARI
  // ============================================

  Future<void> _profilAc(ProfilHedefi hedef) => profilNavigasyonu(
    context,
    cikisYap: widget.cikisYap,
    profilYenile: widget.profilYenile,
    yenidenGiris: widget.yenidenGiris,
    hedef: hedef,
  );

  Widget _ayarKarti(
    String baslik,
    String aciklama,
    IconData ikon, {
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),

        child: InkWell(
          borderRadius: BorderRadius.circular(16),

          onTap:
              onTap ??
              () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$baslik ekranı geliştirme aşamasında.'),
                  ),
                );
              },

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,

                  decoration: BoxDecoration(
                    color: const Color(0xFFE5EFDE),
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: Icon(ikon, color: UygulamaRenkleri.anaRenk, size: 25),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        baslik,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: UygulamaRenkleri.yaziRengi,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        aciklama,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF68766A),
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.chevron_right_rounded,
                  color: UygulamaRenkleri.anaRenk,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================
  // CIKIS BUTONU
  // ============================================

  Widget _cikisButonu() {
    return SizedBox(
      height: 54,

      child: OutlinedButton.icon(
        onPressed: _cikisOnayi,

        icon: const Icon(Icons.logout_rounded),

        label: const Text(
          'Çıkış Yap',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),

        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFC94C4C),

          side: const BorderSide(color: Color(0xFFC94C4C)),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  Future<void> _cikisOnayi() async {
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
            'Hesabınızdan çıkış yapmak istediğinizden emin misiniz?',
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

    if (!mounted) return;

    if (onay == true) {
      widget.cikisYap();
    }
  }

  // ============================================
  // GECICI MODUL EKRANLARI
  // ============================================

  Widget geciciEkran(String baslik, String aciklama, IconData ikon) {
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,

      appBar: AppBar(title: Text(baslik)),

      body: SafeArea(
        top: false,

        child: Center(
          child: SingleChildScrollView(
            physics: const ClampingScrollPhysics(),

            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                Container(
                  width: 100,
                  height: 100,

                  decoration: BoxDecoration(
                    color: const Color(0xFFE5EFDE),
                    borderRadius: BorderRadius.circular(28),
                  ),

                  child: Icon(ikon, size: 50, color: UygulamaRenkleri.anaRenk),
                ),

                const SizedBox(height: 24),

                Text(
                  baslik,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: UygulamaRenkleri.anaRenk,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  aciklama,
                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontSize: 15,
                    color: Color(0xFF68766A),
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 24),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),

                  decoration: BoxDecoration(
                    color: const Color(0xFFE5EFDE),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: const Text(
                    'Geliştirme aşamasında',

                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: UygulamaRenkleri.anaRenk,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
