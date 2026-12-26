import 'package:material_ui/material_ui.dart';

import '../../services/profil/profil_api_servisi.dart';

class BildirimAyarlariEkrani extends StatefulWidget {
  final ProfilApiServisi apiServisi;

  const BildirimAyarlariEkrani({
    super.key,
    required this.apiServisi,
  });

  @override
  State<BildirimAyarlariEkrani> createState() =>
      _BildirimAyarlariEkraniState();
}

class _BildirimAyarlariEkraniState
    extends State<BildirimAyarlariEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  bool _yukleniyor = true;
  bool _kaydediliyor = false;

  bool _izin = false;
  bool _kayitliIzin = false;

  String? _hata;

  @override
  void initState() {
    super.initState();
    _getir();
  }

  Future<void> _getir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final profil = await widget.apiServisi.profilGetir();

      if (!mounted) return;

      setState(() {
        _izin = profil.bildirimIzni;
        _kayitliIzin = _izin;
      });
    } catch (hata) {
      if (!mounted) return;

      setState(() {
        _hata = hata.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  Future<void> _kaydet() async {
    if (_kaydediliyor || _izin == _kayitliIzin) {
      return;
    }

    setState(() {
      _kaydediliyor = true;
    });

    try {
      await widget.apiServisi.profilGuncelle({
        'bildirim_izni': _izin,
      });

      if (!mounted) return;

      setState(() {
        _kayitliIzin = _izin;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bildirim tercihiniz başarıyla kaydedildi.',
          ),
          backgroundColor: _anaRenk,
        ),
      );
    } catch (hata) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hata.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _kaydediliyor = false;
        });
      }
    }
  }

  Widget _icerik() {
    if (_yukleniyor) {
      return const Center(
        child: CircularProgressIndicator(
          color: _anaRenk,
        ),
      );
    }

    if (_hata != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(
                Icons.error_outline,
                size: 60,
                color: _anaRenk,
              ),

              const SizedBox(height: 16),

              Text(
                _hata!,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              OutlinedButton.icon(
                onPressed: _getir,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(24),

      children: [
        const CircleAvatar(
          radius: 48,
          backgroundColor: Color(0xFFE5EFDE),

          child: Icon(
            Icons.notifications_active_outlined,
            size: 48,
            color: _anaRenk,
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Bildirim Tercihleri',
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: _anaRenk,
          ),
        ),

        const SizedBox(height: 10),

        const Text(
          'Tarımsal uyarılar ve uygulama bildirimleri '
          'için tercihlerinizi belirleyebilirsiniz.',
          textAlign: TextAlign.center,

          style: TextStyle(
            fontSize: 15,
            color: Colors.black54,
            height: 1.5,
          ),
        ),

        const SizedBox(height: 32),

        Material(
  color: Colors.white,
  borderRadius: BorderRadius.circular(18),
  clipBehavior: Clip.antiAlias,

  child: SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 10,
            ),

            title: const Text(
              'Bildirim İzni',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            subtitle: Text(
              _izin
                  ? 'Bildirimler açık'
                  : 'Bildirimler kapalı',
            ),

            secondary: const Icon(
              Icons.notifications_outlined,
              color: _anaRenk,
              size: 28,
            ),

            value: _izin,

            onChanged: _kaydediliyor
                ? null
                : (deger) {
                    setState(() {
                      _izin = deger;
                    });
                  },
          ),
        ),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(
            color: const Color(0xFFE5EFDE),
            borderRadius: BorderRadius.circular(14),
          ),

          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Icon(
                Icons.info_outline,
                color: _anaRenk,
              ),

              SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Bildirim tercihlerinizi daha sonra '
                  'bu ekrandan değiştirebilirsiniz.',
                  style: TextStyle(height: 1.5),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),

        SizedBox(
          height: 54,

          child: ElevatedButton(
            onPressed:
                _kaydediliyor || _izin == _kayitliIzin
                    ? null
                    : _kaydet,

            style: ElevatedButton.styleFrom(
              backgroundColor: _anaRenk,
              foregroundColor: Colors.white,

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),

            child: _kaydediliyor
                ? const SizedBox(
                    width: 24,
                    height: 24,

                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Değişiklikleri Kaydet',

                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: const Text('Bildirim Ayarları'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
        centerTitle: true,
      ),

      body: SafeArea(
        child: _icerik(),
      ),
    );
  }
}