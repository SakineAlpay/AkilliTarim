import 'package:material_ui/material_ui.dart';

import '../../config/api_config.dart';
import '../../models/profil/profil.dart';
import '../../services/profil/profil_api_servisi.dart';

import 'profil_duzenleme_ekrani.dart';
import 'sifre_degistirme_ekrani.dart';

class ProfilEkrani extends StatefulWidget {
  final Future<void> Function() cikisYap;
  final Future<void> Function() yenidenGiris;

  const ProfilEkrani({
    super.key,
    required this.cikisYap,
    required this.yenidenGiris,
  });

  @override
  State<ProfilEkrani> createState() => _ProfilEkraniState();
}

class _ProfilEkraniState extends State<ProfilEkrani> {
  final ProfilApiServisi _apiServisi = ProfilApiServisi(
    baseUrl: ApiConfig.temelAdres,
  );

  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  Profil? _profil;

  bool _yukleniyor = true;

  String? _hataMesaji;

  @override
  void initState() {
    super.initState();
    _profiliGetir();
  }

  Future<void> _profiliGetir() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final profil = await _apiServisi.profilGetir();

      if (!mounted) return;

      setState(() {
        _profil = profil;
      });
    } catch (hata) {
      if (!mounted) return;

      setState(() {
        _hataMesaji = hata.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  Future<void> _profilDuzenle() async {
    final sonuc = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProfilDuzenlemeEkrani(profil: _profil!, apiServisi: _apiServisi),
      ),
    );

    if (sonuc == true && mounted) {
      await _profiliGetir();
    }
  }

  Future<void> _sifreDegistir() async {
    final sonuc = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SifreDegistirmeEkrani(apiServisi: _apiServisi),
      ),
    );

    if (sonuc == true && mounted) {
      await widget.yenidenGiris();
    }
  }

  Future<void> _cikisOnayi() async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Çıkış Yap'),
          content: const Text(
            'Hesabınızdan çıkış yapmak istediğinizden emin misiniz?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Vazgeç'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Çıkış Yap',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );

    if (onay == true && mounted) {
      await widget.cikisYap();
    }
  }

  Widget _bilgiSatiri(IconData ikon, String baslik, String deger) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(ikon, color: _anaRenk, size: 24),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),

                const SizedBox(height: 4),

                Text(
                  deger,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kart({required String baslik, required List<Widget> cocuklar}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            baslik,
            style: const TextStyle(
              fontSize: 17,
              color: _anaRenk,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          ...cocuklar,
        ],
      ),
    );
  }

  Widget _profilBasligi(Profil profil) {
    final harfler =
        '${profil.ad.isNotEmpty ? profil.ad[0] : ''}'
        '${profil.soyad.isNotEmpty ? profil.soyad[0] : ''}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF205B39), Color(0xFF478A55)],
        ),

        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: Colors.white,

            child: Text(
              harfler.toUpperCase(),
              style: const TextStyle(
                color: _anaRenk,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            profil.tamAd,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),

            decoration: BoxDecoration(
              color: const Color(0xFFE7F2D8),
              borderRadius: BorderRadius.circular(20),
            ),

            child: Text(
              profil.rolAdi,
              style: const TextStyle(
                color: _anaRenk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _profilIcerigi() {
    final profil = _profil!;

    return RefreshIndicator(
      onRefresh: _profiliGetir,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),

        children: [
          _profilBasligi(profil),

          const SizedBox(height: 20),

          _kart(
            baslik: 'Kişisel Bilgiler',
            cocuklar: [
              _bilgiSatiri(Icons.person_outline, 'Ad Soyad', profil.tamAd),

              const Divider(),

              _bilgiSatiri(Icons.email_outlined, 'E-posta', profil.eposta),

              const Divider(),

              _bilgiSatiri(Icons.phone_outlined, 'Telefon', profil.telefon),
            ],
          ),

          if (profil.ciftciMi) ...[
            const SizedBox(height: 16),

            _kart(
              baslik: 'Çiftçi Bilgileri',
              cocuklar: [
                _bilgiSatiri(
                  Icons.location_city_outlined,
                  'İl',
                  profil.il ?? 'Belirtilmemiş',
                ),

                const Divider(),

                _bilgiSatiri(
                  Icons.location_on_outlined,
                  'İlçe',
                  profil.ilce ?? 'Belirtilmemiş',
                ),
              ],
            ),
          ],

          if (profil.muhendisMi) ...[
            const SizedBox(height: 16),

            _kart(
              baslik: 'Mesleki Bilgiler',
              cocuklar: [
                _bilgiSatiri(
                  Icons.school_outlined,
                  'Uzmanlık Alanı',
                  profil.uzmanlikAlani ?? 'Belirtilmemiş',
                ),

                const Divider(),

                _bilgiSatiri(
                  Icons.badge_outlined,
                  'Diploma Numarası',
                  profil.diplomaNumarasi ?? 'Belirtilmemiş',
                ),

                const Divider(),

                _bilgiSatiri(
                  Icons.verified_outlined,
                  'Onay Durumu',
                  profil.onayDurumu ?? 'Belirtilmemiş',
                ),
              ],
            ),
          ],

          const SizedBox(height: 16),

          _kart(
            baslik: 'Hesap Bilgileri',
            cocuklar: [
              _bilgiSatiri(
                Icons.notifications_outlined,
                'Bildirim İzni',
                profil.bildirimIzni ? 'Açık' : 'Kapalı',
              ),

              const Divider(),

              _bilgiSatiri(
                Icons.verified_user_outlined,
                'Hesap Durumu',
                profil.aktif ? 'Aktif' : 'Pasif',
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 54,
            child: ElevatedButton.icon(
              onPressed: _profilDuzenle,

              icon: const Icon(Icons.edit_outlined),

              label: const Text('Profili Düzenle'),

              style: ElevatedButton.styleFrom(
                backgroundColor: _anaRenk,
                foregroundColor: Colors.white,
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: _sifreDegistir,
              icon: const Icon(Icons.lock_outline),
              label: const Text('Şifre Değiştir'),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: _cikisOnayi,

              icon: const Icon(Icons.logout),

              label: const Text('Çıkış Yap'),

              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _icerikGetir() {
    if (_yukleniyor) {
      return const Center(child: CircularProgressIndicator(color: _anaRenk));
    }

    if (_hataMesaji != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: _anaRenk, size: 60),

              const SizedBox(height: 16),

              Text(_hataMesaji!, textAlign: TextAlign.center),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: _profiliGetir,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    if (_profil == null) {
      return const Center(child: Text('Profil bilgileri bulunamadı.'));
    }

    return _profilIcerigi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: const Text('Profilim'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
        centerTitle: true,
      ),

      body: _icerikGetir(),
    );
  }
}
