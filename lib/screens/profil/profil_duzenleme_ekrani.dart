import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../models/profil/profil.dart';
import '../../services/profil/profil_api_servisi.dart';

class ProfilDuzenlemeEkrani extends StatefulWidget {
  final Profil profil;
  final ProfilApiServisi apiServisi;

  const ProfilDuzenlemeEkrani({
    super.key,
    required this.profil,
    required this.apiServisi,
  });

  @override
  State<ProfilDuzenlemeEkrani> createState() => _ProfilDuzenlemeEkraniState();
}

class _ProfilDuzenlemeEkraniState extends State<ProfilDuzenlemeEkrani> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _adController;
  late final TextEditingController _soyadController;
  late final TextEditingController _telefonController;
  late final TextEditingController _ilController;
  late final TextEditingController _ilceController;
  late final TextEditingController _uzmanlikController;

  late bool _bildirimIzni;

  bool _kaydediliyor = false;

  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  @override
  void initState() {
    super.initState();

    _adController = TextEditingController(text: widget.profil.ad);

    _soyadController = TextEditingController(text: widget.profil.soyad);

    _telefonController = TextEditingController(text: widget.profil.telefon);

    _ilController = TextEditingController(text: widget.profil.il ?? '');

    _ilceController = TextEditingController(text: widget.profil.ilce ?? '');

    _uzmanlikController = TextEditingController(
      text: widget.profil.uzmanlikAlani ?? '',
    );

    _bildirimIzni = widget.profil.bildirimIzni;
  }

  @override
  void dispose() {
    _adController.dispose();
    _soyadController.dispose();
    _telefonController.dispose();
    _ilController.dispose();
    _ilceController.dispose();
    _uzmanlikController.dispose();

    super.dispose();
  }

  String? _metinDogrula(String? deger, String alan, int minimum, int maksimum) {
    final metin = deger?.trim() ?? '';

    if (metin.length < minimum || metin.length > maksimum) {
      return '$alan $minimum-$maksimum karakter olmalıdır.';
    }

    return null;
  }

  Future<void> _kaydet() async {
    if (_kaydediliyor) return;

    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _kaydediliyor = true;
    });

    final veri = <String, dynamic>{
      'ad': _adController.text.trim(),
      'soyad': _soyadController.text.trim(),
      'telefon': _telefonController.text.trim(),
      'bildirim_izni': _bildirimIzni,

      if (widget.profil.ciftciMi) ...{
        'il': _ilController.text.trim(),
        'ilce': _ilceController.text.trim(),
      },

      if (widget.profil.muhendisMi)
        'uzmanlik_alani': _uzmanlikController.text.trim(),
    };

    try {
      await widget.apiServisi.profilGuncelle(veri);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil başarıyla güncellendi.'),
          backgroundColor: _anaRenk,
        ),
      );

      Navigator.pop(context, true);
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

  Widget _formAlani({
    required TextEditingController controller,
    required String baslik,
    required IconData ikon,
    required String? Function(String?) validator,
    TextInputType? klavye,
    List<TextInputFormatter>? formatters,
    int? maxLength,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: klavye,
        inputFormatters: formatters,
        maxLength: maxLength,
        enabled: !_kaydediliyor,

        decoration: InputDecoration(
          labelText: baslik,

          prefixIcon: Icon(ikon, color: _anaRenk),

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
        title: const Text('Profili Düzenle'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formKey,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [
                const Text(
                  'Kişisel Bilgiler',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _anaRenk,
                  ),
                ),

                const SizedBox(height: 8),

                const Text('Hesabınıza ait bilgileri güncelleyebilirsiniz.'),

                const SizedBox(height: 24),

                _formAlani(
                  controller: _adController,
                  baslik: 'Ad',
                  ikon: Icons.person_outline,
                  maxLength: 50,
                  validator: (deger) => _metinDogrula(deger, 'Ad', 2, 50),
                ),

                _formAlani(
                  controller: _soyadController,
                  baslik: 'Soyad',
                  ikon: Icons.person_outline,
                  maxLength: 50,
                  validator: (deger) => _metinDogrula(deger, 'Soyad', 2, 50),
                ),

                _formAlani(
                  controller: _telefonController,
                  baslik: 'Telefon',
                  ikon: Icons.phone_outlined,
                  klavye: TextInputType.phone,
                  maxLength: 15,

                  formatters: [FilteringTextInputFormatter.digitsOnly],

                  validator: (deger) {
                    final telefon = deger?.trim() ?? '';

                    if (telefon.length < 10 || telefon.length > 15) {
                      return 'Telefon 10-15 rakam olmalıdır.';
                    }

                    return null;
                  },
                ),

                if (widget.profil.ciftciMi) ...[
                  _formAlani(
                    controller: _ilController,
                    baslik: 'İl',
                    ikon: Icons.location_city_outlined,
                    maxLength: 50,
                    validator: (deger) => _metinDogrula(deger, 'İl', 1, 50),
                  ),

                  _formAlani(
                    controller: _ilceController,
                    baslik: 'İlçe',
                    ikon: Icons.location_on_outlined,
                    maxLength: 50,
                    validator: (deger) => _metinDogrula(deger, 'İlçe', 1, 50),
                  ),
                ],

                if (widget.profil.muhendisMi)
                  _formAlani(
                    controller: _uzmanlikController,
                    baslik: 'Uzmanlık Alanı',
                    ikon: Icons.school_outlined,
                    maxLength: 150,
                    validator: (deger) =>
                        _metinDogrula(deger, 'Uzmanlık alanı', 1, 150),
                  ),

                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: SwitchListTile(
                    title: const Text('Bildirim İzni'),

                    subtitle: const Text('Tarımsal uyarılar ve bildirimler'),

                    secondary: const Icon(
                      Icons.notifications_outlined,
                      color: _anaRenk,
                    ),

                    value: _bildirimIzni,

                    onChanged: _kaydediliyor
                        ? null
                        : (deger) {
                            setState(() {
                              _bildirimIzni = deger;
                            });
                          },
                  ),
                ),

                const SizedBox(height: 28),

                SizedBox(
                  height: 54,

                  child: ElevatedButton(
                    onPressed: _kaydediliyor ? null : _kaydet,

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
                        : const Text('Değişiklikleri Kaydet'),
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
