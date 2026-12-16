import 'package:flutter/material.dart';

import '../../models/kimlik/kullanici.dart';
import '../../services/kimlik/kimlik_api_servisi.dart';
import '../../services/kimlik/oturum_servisi.dart';

class GirisEkrani extends StatefulWidget {
  final KimlikApiServisi apiServisi;
  final ValueChanged<Kullanici> girisBasarili;
  final VoidCallback kayitEkraniniAc;

  const GirisEkrani({
    super.key,
    required this.apiServisi,
    required this.girisBasarili,
    required this.kayitEkraniniAc,
  });

  @override
  State<GirisEkrani> createState() => _GirisEkraniState();
}

class _GirisEkraniState extends State<GirisEkrani> {
  final _formKey = GlobalKey<FormState>();

  final _epostaController = TextEditingController();
  final _sifreController = TextEditingController();

  final _oturumServisi = OturumServisi();

  bool _sifreGizli = true;
  bool _yukleniyor = false;

  String? _hataMesaji;

  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);
  static const _ikincilRenk = Color(0xFF81AD68);
  static const _metinRengi = Color(0xFF26382B);
  static const _hataRengi = Color(0xFFC94C4C);

  @override
  void dispose() {
    _epostaController.dispose();
    _sifreController.dispose();
    super.dispose();
  }

  Future<void> _girisYap() async {
    if (_yukleniyor) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final oturum = await widget.apiServisi.girisYap(
        eposta: _epostaController.text,
        sifre: _sifreController.text,
      );

      await _oturumServisi.tokenKaydet(
        oturum.accessToken,
      );

      if (!mounted) return;

      widget.girisBasarili(oturum.kullanici);
    } on KimlikApiHatasi catch (hata) {
      if (!mounted) return;

      setState(() {
        _hataMesaji = hata.mesaj;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _hataMesaji = 'Beklenmeyen bir hata oluştu.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 440,
              ),
              child: Column(
                children: [
                  _logoAlani(),

                  const SizedBox(height: 32),

                  _girisKarti(),

                  const SizedBox(height: 24),

                  const Text(
                    'Sürdürülebilir tarım, verimli gelecek.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _anaRenk,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _logoAlani() {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: _anaRenk,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: _anaRenk.withValues(alpha: 0.20),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.eco_rounded,
            size: 54,
            color: Colors.white,
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'Akıllı Tarım',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: _anaRenk,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Toprağınızı tanıyın, geleceğinizi yetiştirin.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: _metinRengi,
          ),
        ),
      ],
    );
  }

  Widget _girisKarti() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Hoş Geldiniz',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: _metinRengi,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Devam etmek için hesabınıza giriş yapın.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 28),

            _epostaAlani(),

            const SizedBox(height: 18),

            _sifreAlani(),

            if (_hataMesaji != null) ...[
              const SizedBox(height: 16),
              _hataAlani(),
            ],

            const SizedBox(height: 24),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _yukleniyor ? null : _girisYap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _anaRenk,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _yukleniyor
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: _anaRenk,
                        ),
                      )
                    : const Text(
                        'Giriş Yap',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 24),

            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('veya'),
                ),
                Expanded(child: Divider()),
              ],
            ),

            const SizedBox(height: 16),

            const Text(
              'Henüz bir hesabınız yok mu?',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 10),

            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: _yukleniyor
                    ? null
                    : widget.kayitEkraniniAc,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _anaRenk,
                  side: const BorderSide(
                    color: _ikincilRenk,
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  'Hesap Oluştur',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _epostaAlani() {
    return TextFormField(
      controller: _epostaController,
      enabled: !_yukleniyor,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: _inputDecoration(
        'E-posta',
        Icons.email_outlined,
      ),
      validator: (deger) {
        final eposta = deger?.trim() ?? '';

        if (eposta.isEmpty) {
          return 'E-posta adresinizi giriniz.';
        }

        if (eposta.length > 150 ||
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                .hasMatch(eposta)) {
          return 'Geçerli bir e-posta adresi giriniz.';
        }

        return null;
      },
    );
  }

  Widget _sifreAlani() {
    return TextFormField(
      controller: _sifreController,
      enabled: !_yukleniyor,
      obscureText: _sifreGizli,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) {
        _girisYap();
      },
      decoration: _inputDecoration(
        'Şifre',
        Icons.lock_outline,
      ).copyWith(
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _sifreGizli = !_sifreGizli;
            });
          },
          icon: Icon(
            _sifreGizli
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: _anaRenk,
          ),
        ),
      ),
      validator: (deger) {
        if (deger == null || deger.isEmpty) {
          return 'Şifrenizi giriniz.';
        }

        if (deger.length < 8 || deger.length > 128) {
          return 'Şifre 8-128 karakter olmalıdır.';
        }

        return null;
      },
    );
  }

  InputDecoration _inputDecoration(
    String baslik,
    IconData ikon,
  ) {
    return InputDecoration(
      labelText: baslik,
      prefixIcon: Icon(
        ikon,
        color: _anaRenk,
      ),
      filled: true,
      fillColor: _arkaPlan,
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: _ikincilRenk,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: _anaRenk,
          width: 2,
        ),
      ),
    );
  }

  Widget _hataAlani() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _hataRengi.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _hataRengi.withValues(alpha: 0.30),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: _hataRengi,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _hataMesaji!,
              style: const TextStyle(
                color: _hataRengi,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}