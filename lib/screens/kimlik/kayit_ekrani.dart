import 'package:flutter/material.dart';

import '../../services/kimlik/kimlik_api_servisi.dart';

class KayitEkrani extends StatefulWidget {
  final KimlikApiServisi apiServisi;
  final VoidCallback girisEkraniniAc;

  const KayitEkrani({
    super.key,
    required this.apiServisi,
    required this.girisEkraniniAc,
  });

  @override
  State<KayitEkrani> createState() => _KayitEkraniState();
}

class _KayitEkraniState extends State<KayitEkrani> {
  final _formKey = GlobalKey<FormState>();

  final _adController = TextEditingController();
  final _soyadController = TextEditingController();
  final _epostaController = TextEditingController();
  final _telefonController = TextEditingController();
  final _sifreController = TextEditingController();
  final _sifreTekrarController = TextEditingController();

  final _ilController = TextEditingController();
  final _ilceController = TextEditingController();

  final _uzmanlikController = TextEditingController();
  final _diplomaController = TextEditingController();

  String _secilenRol = 'CIFTCI';

  bool _sifreGizli = true;
  bool _sifreTekrarGizli = true;
  bool _yukleniyor = false;

  String? _hataMesaji;

  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);
  static const _ikincilRenk = Color(0xFF81AD68);
  static const _metinRengi = Color(0xFF26382B);
  static const _hataRengi = Color(0xFFC94C4C);
  static const _uyariRengi = Color(0xFFD5A34F);

  @override
  void dispose() {
    _adController.dispose();
    _soyadController.dispose();
    _epostaController.dispose();
    _telefonController.dispose();
    _sifreController.dispose();
    _sifreTekrarController.dispose();
    _ilController.dispose();
    _ilceController.dispose();
    _uzmanlikController.dispose();
    _diplomaController.dispose();

    super.dispose();
  }

  // ============================================
  // KAYIT ISLEMI
  // ============================================

  Future<void> _kayitOl() async {
    if (_yukleniyor) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    final Map<String, dynamic> veri = {
      'ad': _adController.text.trim(),
      'soyad': _soyadController.text.trim(),
      'eposta': _epostaController.text.trim().toLowerCase(),
      'telefon': _telefonController.text.trim(),
      'rol': _secilenRol,
      'sifre': _sifreController.text,
      'sifre_tekrar': _sifreTekrarController.text,
    };

    if (_secilenRol == 'CIFTCI') {
      veri['il'] = _ilController.text.trim();
      veri['ilce'] = _ilceController.text.trim();
    } else {
      veri['uzmanlik_alani'] = _uzmanlikController.text.trim();
      veri['diploma_numarasi'] = _diplomaController.text.trim();
    }

    try {
      await widget.apiServisi.kayitOl(veri);

      if (!mounted) return;

      await _basariliKayitPenceresi();

      if (!mounted) return;

      widget.girisEkraniniAc();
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

  // ============================================
  // BASARILI KAYIT PENCERESI
  // ============================================

  Future<void> _basariliKayitPenceresi() async {
    final muhendisMi = _secilenRol == 'MUHENDIS';

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          icon: Icon(
            muhendisMi
                ? Icons.hourglass_top_rounded
                : Icons.check_circle_rounded,
            color: muhendisMi ? _uyariRengi : _anaRenk,
            size: 64,
          ),
          title: Text(
            muhendisMi
                ? 'Başvurunuz Alındı'
                : 'Kayıt Başarılı',
            textAlign: TextAlign.center,
          ),
          content: Text(
            muhendisMi
                ? 'Hesabınız oluşturuldu. Giriş yapabilmek için yönetici onayını beklemelisiniz.'
                : 'Hesabınız başarıyla oluşturuldu. Artık giriş yapabilirsiniz.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _anaRenk,
                foregroundColor: Colors.white,
              ),
              child: const Text('Giriş Ekranına Dön'),
            ),
          ],
        );
      },
    );
  }

  // ============================================
  // ANA EKRAN TASARIMI
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,
      appBar: AppBar(
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
        elevation: 0,
        leading: IconButton(
          onPressed: _yukleniyor
              ? null
              : widget.girisEkraniniAc,
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        title: const Text('Hesap Oluştur'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 500,
              ),
              child: Column(
                children: [
                  _baslikAlani(),

                  const SizedBox(height: 28),

                  _kayitKarti(),

                  const SizedBox(height: 20),

                  _girisBaglantisi(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _baslikAlani() {
    return Column(
      children: [
        Container(
          width: 82,
          height: 82,
          decoration: BoxDecoration(
            color: _anaRenk,
            borderRadius: BorderRadius.circular(25),
          ),
          child: const Icon(
            Icons.eco_rounded,
            color: Colors.white,
            size: 48,
          ),
        ),

        const SizedBox(height: 18),

        const Text(
          'Akıllı Tarım Ailesine Katılın',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: _anaRenk,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Daha bilinçli ve verimli tarım için ilk adımı atın.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: _metinRengi,
          ),
        ),
      ],
    );
  }

  // ============================================
  // KAYIT FORMU
  // ============================================

  Widget _kayitKarti() {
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
            _bolumBasligi(
              'Hesap Türü',
              Icons.manage_accounts_outlined,
            ),

            const SizedBox(height: 16),

            _rolSecimi(),

            const SizedBox(height: 24),

            _bolumBasligi(
              'Kişisel Bilgiler',
              Icons.person_outline,
            ),

            const SizedBox(height: 16),

            _metinAlani(
              controller: _adController,
              baslik: 'Ad',
              ikon: Icons.person_outline,
              minimum: 2,
              maksimum: 50,
            ),

            const SizedBox(height: 16),

            _metinAlani(
              controller: _soyadController,
              baslik: 'Soyad',
              ikon: Icons.person_outline,
              minimum: 2,
              maksimum: 50,
            ),

            const SizedBox(height: 16),

            _epostaAlani(),

            const SizedBox(height: 16),

            _telefonAlani(),

            const SizedBox(height: 28),

            if (_secilenRol == 'CIFTCI')
              ..._ciftciAlanlari()
            else
              ..._muhendisAlanlari(),

            const SizedBox(height: 28),

            _bolumBasligi(
              'Hesap Güvenliği',
              Icons.security_outlined,
            ),

            const SizedBox(height: 16),

            _sifreAlani(),

            const SizedBox(height: 16),

            _sifreTekrarAlani(),

            if (_hataMesaji != null) ...[
              const SizedBox(height: 20),
              _hataAlani(),
            ],

            const SizedBox(height: 28),

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _yukleniyor ? null : _kayitOl,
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
                        'Hesap Oluştur',
                        style: TextStyle(
                          fontSize: 16,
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

  // ============================================
  // ROL SECIMI
  // ============================================

  Widget _rolSecimi() {
    return DropdownButtonFormField<String>(
      initialValue: _secilenRol,
      isExpanded: true,
      decoration: _inputDecoration(
        'Kullanıcı Rolü',
        Icons.badge_outlined,
      ),
      dropdownColor: Colors.white,
      items: const [
        DropdownMenuItem(
          value: 'CIFTCI',
          child: Text('Çiftçi'),
        ),
        DropdownMenuItem(
          value: 'MUHENDIS',
          child: Text('Ziraat Mühendisi'),
        ),
      ],
      onChanged: _yukleniyor
          ? null
          : (deger) {
              if (deger == null) return;

              setState(() {
                _secilenRol = deger;
                _hataMesaji = null;
              });
            },
    );
  }

  // ============================================
  // CIFTCIYE OZEL ALANLAR
  // ============================================

  List<Widget> _ciftciAlanlari() {
    return [
      _bolumBasligi(
        'Konum Bilgileri',
        Icons.location_on_outlined,
      ),

      const SizedBox(height: 16),

      _metinAlani(
        controller: _ilController,
        baslik: 'İl',
        ikon: Icons.location_city_outlined,
        minimum: 1,
        maksimum: 50,
      ),

      const SizedBox(height: 16),

      _metinAlani(
        controller: _ilceController,
        baslik: 'İlçe',
        ikon: Icons.place_outlined,
        minimum: 1,
        maksimum: 50,
      ),
    ];
  }

  // ============================================
  // MUHENDISE OZEL ALANLAR
  // ============================================

  List<Widget> _muhendisAlanlari() {
    return [
      _bolumBasligi(
        'Mesleki Bilgiler',
        Icons.school_outlined,
      ),

      const SizedBox(height: 16),

      _metinAlani(
        controller: _uzmanlikController,
        baslik: 'Uzmanlık Alanı',
        ikon: Icons.agriculture_outlined,
        minimum: 1,
        maksimum: 150,
      ),

      const SizedBox(height: 16),

      _metinAlani(
        controller: _diplomaController,
        baslik: 'Diploma Numarası',
        ikon: Icons.description_outlined,
        minimum: 1,
        maksimum: 50,
      ),

      const SizedBox(height: 16),

      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: _uyariRengi.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _uyariRengi.withValues(alpha: 0.40),
          ),
        ),
        child: const Row(
          children: [
            Icon(
              Icons.info_outline,
              color: _uyariRengi,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Mühendis hesapları yönetici onayından sonra aktif olarak kullanılabilir.',
                style: TextStyle(
                  fontSize: 13,
                  color: _metinRengi,
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }

  // ============================================
  // GENEL METIN ALANI
  // ============================================

  Widget _metinAlani({
    required TextEditingController controller,
    required String baslik,
    required IconData ikon,
    required int minimum,
    required int maksimum,
  }) {
    return TextFormField(
      controller: controller,
      enabled: !_yukleniyor,
      textInputAction: TextInputAction.next,
      decoration: _inputDecoration(baslik, ikon),
      validator: (deger) {
        final metin = deger?.trim() ?? '';

        if (metin.length < minimum ||
            metin.length > maksimum) {
          return '$baslik $minimum-$maksimum karakter olmalıdır.';
        }

        return null;
      },
    );
  }

  // ============================================
  // E-POSTA
  // ============================================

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

        if (eposta.length > 150 ||
            !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                .hasMatch(eposta)) {
          return 'Geçerli bir e-posta adresi giriniz.';
        }

        return null;
      },
    );
  }

  // ============================================
  // TELEFON
  // ============================================

  Widget _telefonAlani() {
    return TextFormField(
      controller: _telefonController,
      enabled: !_yukleniyor,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      decoration: _inputDecoration(
        'Telefon',
        Icons.phone_outlined,
      ),
      validator: (deger) {
        if (!RegExp(r'^[0-9]{10,15}$')
            .hasMatch(deger?.trim() ?? '')) {
          return 'Telefon 10-15 rakam olmalıdır.';
        }

        return null;
      },
    );
  }

  // ============================================
  // SIFRE
  // ============================================

  Widget _sifreAlani() {
    return TextFormField(
      controller: _sifreController,
      enabled: !_yukleniyor,
      obscureText: _sifreGizli,
      textInputAction: TextInputAction.next,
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
        if (deger == null ||
            deger.length < 8 ||
            deger.length > 128) {
          return 'Şifre 8-128 karakter olmalıdır.';
        }

        return null;
      },
    );
  }

  // ============================================
  // SIFRE TEKRAR
  // ============================================

  Widget _sifreTekrarAlani() {
    return TextFormField(
      controller: _sifreTekrarController,
      enabled: !_yukleniyor,
      obscureText: _sifreTekrarGizli,
      textInputAction: TextInputAction.done,
      onFieldSubmitted: (_) => _kayitOl(),
      decoration: _inputDecoration(
        'Şifre Tekrar',
        Icons.lock_outline,
      ).copyWith(
        suffixIcon: IconButton(
          onPressed: () {
            setState(() {
              _sifreTekrarGizli = !_sifreTekrarGizli;
            });
          },
          icon: Icon(
            _sifreTekrarGizli
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: _anaRenk,
          ),
        ),
      ),
      validator: (deger) {
        if (deger != _sifreController.text) {
          return 'Şifreler eşleşmiyor.';
        }

        return null;
      },
    );
  }

  // ============================================
  // BOLUM BASLIGI
  // ============================================

  Widget _bolumBasligi(
    String baslik,
    IconData ikon,
  ) {
    return Row(
      children: [
        Icon(
          ikon,
          color: _anaRenk,
          size: 23,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            baslik,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _anaRenk,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================
  // ORTAK INPUT TASARIMI
  // ============================================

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

  // ============================================
  // HATA MESAJI
  // ============================================

  Widget _hataAlani() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _hataRengi.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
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
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // GIRIS EKRANINA DON
  // ============================================

  Widget _girisBaglantisi() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        const Text('Zaten hesabınız var mı?'),
        TextButton(
          onPressed: _yukleniyor
              ? null
              : widget.girisEkraniniAc,
          child: const Text(
            'Giriş Yap',
            style: TextStyle(
              color: _anaRenk,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}