import 'package:material_ui/material_ui.dart';

import '../../services/profil/profil_api_servisi.dart';

class SifreDegistirmeEkrani extends StatefulWidget {
  final ProfilApiServisi apiServisi;

  const SifreDegistirmeEkrani({super.key, required this.apiServisi});

  @override
  State<SifreDegistirmeEkrani> createState() => _SifreDegistirmeEkraniState();
}

class _SifreDegistirmeEkraniState extends State<SifreDegistirmeEkrani> {
  final _formKey = GlobalKey<FormState>();

  final _mevcutSifreController = TextEditingController();

  final _yeniSifreController = TextEditingController();

  final _sifreTekrarController = TextEditingController();

  bool _mevcutSifreGizli = true;
  bool _yeniSifreGizli = true;
  bool _sifreTekrarGizli = true;

  bool _kaydediliyor = false;

  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  @override
  void dispose() {
    _mevcutSifreController.dispose();
    _yeniSifreController.dispose();
    _sifreTekrarController.dispose();

    super.dispose();
  }

  String? _sifreDogrula(String? deger) {
    if (deger == null || deger.length < 8 || deger.length > 128) {
      return 'Şifre 8-128 karakter olmalıdır.';
    }

    return null;
  }

  Future<void> _sifreDegistir() async {
    if (_kaydediliyor) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _kaydediliyor = true;
    });

    try {
      final yenidenGiris = await widget.apiServisi.sifreDegistir(
        mevcutSifre: _mevcutSifreController.text,
        yeniSifre: _yeniSifreController.text,
        yeniSifreTekrar: _sifreTekrarController.text,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            yenidenGiris
                ? 'Şifreniz değiştirildi. Yeniden giriş yapınız.'
                : 'Şifreniz başarıyla değiştirildi.',
          ),

          backgroundColor: _anaRenk,
        ),
      );

      Navigator.pop(context, yenidenGiris);
    } catch (hata) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(hata.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _kaydediliyor = false;
        });
      }
    }
  }

  Widget _sifreAlani({
    required TextEditingController controller,
    required String baslik,
    required bool gizli,
    required VoidCallback gorunurlukDegistir,
    required String? Function(String?) validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),

      child: TextFormField(
        controller: controller,
        obscureText: gizli,
        validator: validator,
        enabled: !_kaydediliyor,
        enableSuggestions: false,
        autocorrect: false,

        decoration: InputDecoration(
          labelText: baslik,

          prefixIcon: const Icon(Icons.lock_outline, color: _anaRenk),

          suffixIcon: IconButton(
            onPressed: gorunurlukDegistir,

            icon: Icon(
              gizli ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            ),
          ),

          filled: true,
          fillColor: Colors.white,

          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: const Text('Şifre Değiştir'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                const Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: Color(0xFFE2EDD9),

                    child: Icon(
                      Icons.security_outlined,
                      size: 48,
                      color: _anaRenk,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Hesap Güvenliği',
                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: _anaRenk,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Hesabınızın güvenliği için güçlü bir şifre belirleyin.',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 30),

                _sifreAlani(
                  controller: _mevcutSifreController,
                  baslik: 'Mevcut Şifre',
                  gizli: _mevcutSifreGizli,

                  gorunurlukDegistir: () {
                    setState(() {
                      _mevcutSifreGizli = !_mevcutSifreGizli;
                    });
                  },

                  validator: _sifreDogrula,
                ),

                _sifreAlani(
                  controller: _yeniSifreController,
                  baslik: 'Yeni Şifre',
                  gizli: _yeniSifreGizli,

                  gorunurlukDegistir: () {
                    setState(() {
                      _yeniSifreGizli = !_yeniSifreGizli;
                    });
                  },

                  validator: (deger) {
                    final hata = _sifreDogrula(deger);

                    if (hata != null) {
                      return hata;
                    }

                    if (deger == _mevcutSifreController.text) {
                      return 'Yeni şifre eskisinden farklı olmalıdır.';
                    }

                    return null;
                  },
                ),

                _sifreAlani(
                  controller: _sifreTekrarController,
                  baslik: 'Yeni Şifre Tekrar',
                  gizli: _sifreTekrarGizli,

                  gorunurlukDegistir: () {
                    setState(() {
                      _sifreTekrarGizli = !_sifreTekrarGizli;
                    });
                  },

                  validator: (deger) {
                    if (deger != _yeniSifreController.text) {
                      return 'Şifreler eşleşmiyor.';
                    }

                    return _sifreDogrula(deger);
                  },
                ),

                Container(
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: const Color(0xFFE2EDD9),
                    borderRadius: BorderRadius.circular(14),
                  ),

                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, color: _anaRenk),

                      SizedBox(width: 12),

                      Expanded(
                        child: Text(
                          'Şifreniz değiştirildikten sonra güvenliğiniz için yeniden giriş yapmanız gerekecektir.',
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 26),

                SizedBox(
                  height: 54,

                  child: ElevatedButton(
                    onPressed: _kaydediliyor ? null : _sifreDegistir,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: _anaRenk,
                      foregroundColor: Colors.white,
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
                        : const Text('Şifremi Güncelle'),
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
