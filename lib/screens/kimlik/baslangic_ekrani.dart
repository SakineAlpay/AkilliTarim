import 'package:material_ui/material_ui.dart';

import '../../models/kimlik/kullanici.dart';
import '../../services/kimlik/kimlik_api_servisi.dart';
import '../../services/kimlik/oturum_servisi.dart';

import '../ana_ekran.dart';
import '../admin/admin_ana_ekrani.dart';
import '../muhendis/muhendis_ana_ekrani.dart';

import 'giris_ekrani.dart';
import 'kayit_ekrani.dart';

class BaslangicEkrani extends StatefulWidget {
  final String baseUrl;

  const BaslangicEkrani({super.key, required this.baseUrl});

  @override
  State<BaslangicEkrani> createState() => _BaslangicEkraniState();
}

class _BaslangicEkraniState extends State<BaslangicEkrani> {
  late final KimlikApiServisi _apiServisi;

  final OturumServisi _oturumServisi = OturumServisi();

  Kullanici? _kullanici;

  bool _yukleniyor = true;
  bool _kayitEkraniAcik = false;

  String? _hataMesaji;

  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  @override
  void initState() {
    super.initState();

    _apiServisi = KimlikApiServisi(baseUrl: widget.baseUrl);

    _oturumuKontrolEt();
  }

  Future<void> _oturumuKontrolEt() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final token = await _oturumServisi.tokenGetir();

      if (token == null || token.isEmpty) {
        if (!mounted) return;

        setState(() {
          _kullanici = null;
        });

        return;
      }

      final kullanici = await _apiServisi.oturumuKontrolEt(token);

      if (!mounted) return;

      setState(() {
        _kullanici = kullanici;
      });
    } on KimlikApiHatasi catch (hata) {
      if (hata.durumKodu == 401 || hata.durumKodu == 403) {
        await _oturumServisi.oturumuTemizle();

        if (!mounted) return;

        setState(() {
          _kullanici = null;
        });
      } else {
        if (!mounted) return;

        setState(() {
          _hataMesaji = hata.mesaj;
        });
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _hataMesaji = 'Oturum kontrolü yapılamadı.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  void _girisBasarili(Kullanici kullanici) {
    setState(() {
      _kullanici = kullanici;
      _kayitEkraniAcik = false;
      _hataMesaji = null;
    });
  }

  void _kayitEkraniniAc() {
    setState(() {
      _kayitEkraniAcik = true;
    });
  }

  void _girisEkraniniAc() {
    setState(() {
      _kayitEkraniAcik = false;
    });
  }

  Future<void> _profilYenile() async {
    final token = await _oturumServisi.tokenGetir();

    if (token == null || token.isEmpty) return;

    final kullanici = await _apiServisi.oturumuKontrolEt(token);

    if (!mounted) return;

    setState(() {
      _kullanici = kullanici;
    });
  }

  Future<void> _yenidenGiris() async {
    try {
      await _oturumServisi.oturumuTemizle();

      if (!mounted) return;

      setState(() {
        _kullanici = null;
        _kayitEkraniAcik = false;
        _yukleniyor = false;
        _hataMesaji = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _kullanici = null;
        _yukleniyor = false;
        _hataMesaji = 'Yerel oturum temizlenemedi.';
      });
    }
  }

  Future<void> _cikisYap() async {
    if (_yukleniyor) return;

    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final token = await _oturumServisi.tokenGetir();

      if (token != null && token.isNotEmpty) {
        await _apiServisi.cikisYap(token);
      }
    } on KimlikApiHatasi catch (hata) {
      if (hata.durumKodu != 401 && hata.durumKodu != 403) {
        if (!mounted) return;

        setState(() {
          _yukleniyor = false;
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(hata.mesaj)));

        return;
      }
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _yukleniyor = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Çıkış işlemi tamamlanamadı.')),
      );

      return;
    }

    try {
      await _oturumServisi.oturumuTemizle();

      if (!mounted) return;

      setState(() {
        _kullanici = null;
        _kayitEkraniAcik = false;
        _yukleniyor = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _yukleniyor = false;
        _hataMesaji = 'Yerel oturum temizlenemedi.';
      });
    }
  }

  // ============================================
  // ROL BAZLI YONLENDIRME
  // ============================================

  Widget _rolEkraniniGetir() {
    final kullanici = _kullanici!;

    if (kullanici.ciftciMi) {
      return AnaEkran(
        kullanici: kullanici,
        cikisYap: _cikisYap,
        profilYenile: _profilYenile,
        yenidenGiris: _yenidenGiris,
      );
    }

    if (kullanici.muhendisMi) {
      return MuhendisAnaEkrani(
        kullanici: kullanici,
        cikisYap: _cikisYap,
        profilYenile: _profilYenile,
        yenidenGiris: _yenidenGiris,
      );
    }

    if (kullanici.adminMi) {
      return AdminAnaEkrani(
        kullanici: kullanici,
        cikisYap: _cikisYap,
        profilYenile: _profilYenile,
        yenidenGiris: _yenidenGiris,
      );
    }

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Geçersiz kullanıcı rolü.'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _cikisYap,
              child: const Text('Çıkış Yap'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _yukleniyorEkrani() {
    return const Scaffold(
      backgroundColor: _arkaPlan,

      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Icon(Icons.eco_rounded, size: 90, color: _anaRenk),

            SizedBox(height: 20),

            Text(
              'Akıllı Tarım',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: _anaRenk,
              ),
            ),

            SizedBox(height: 30),

            CircularProgressIndicator(color: _anaRenk),

            SizedBox(height: 16),

            Text('İşleminiz gerçekleştiriliyor...'),
          ],
        ),
      ),
    );
  }

  Widget _hataEkrani() {
    return Scaffold(
      backgroundColor: _arkaPlan,

      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [
                const Icon(
                  Icons.error_outline_rounded,
                  size: 72,
                  color: _anaRenk,
                ),

                const SizedBox(height: 20),

                const Text(
                  'İşlem Tamamlanamadı',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: _anaRenk,
                  ),
                ),

                const SizedBox(height: 12),

                Text(_hataMesaji!, textAlign: TextAlign.center),

                const SizedBox(height: 24),

                ElevatedButton.icon(
                  onPressed: _oturumuKontrolEt,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tekrar Dene'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_yukleniyor) {
      return _yukleniyorEkrani();
    }

    if (_hataMesaji != null) {
      return _hataEkrani();
    }

    if (_kullanici != null) {
      return _rolEkraniniGetir();
    }

    if (_kayitEkraniAcik) {
      return KayitEkrani(
        apiServisi: _apiServisi,
        girisEkraniniAc: _girisEkraniniAc,
      );
    }

    return GirisEkrani(
      apiServisi: _apiServisi,
      girisBasarili: _girisBasarili,
      kayitEkraniniAc: _kayitEkraniniAc,
    );
  }
}
