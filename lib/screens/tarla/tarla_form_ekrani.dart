import 'package:material_ui/material_ui.dart';

import '../../models/tarla/tarla.dart';
import '../../services/tarla/tarla_api_servisi.dart';

class TarlaFormEkrani extends StatefulWidget {
  final TarlaApiServisi apiServisi;
  final Tarla? tarla;

  const TarlaFormEkrani({super.key, required this.apiServisi, this.tarla});

  @override
  State<TarlaFormEkrani> createState() => _TarlaFormEkraniState();
}

class _TarlaFormEkraniState extends State<TarlaFormEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _adController;
  late final TextEditingController _ilController;
  late final TextEditingController _ilceController;
  late final TextEditingController _alanController;
  late final TextEditingController _aciklamaController;

  List<TarlaMahsulu> _mahsuller = [];

  int? _seciliMahsulId;

  bool _yukleniyor = true;
  bool _kaydediliyor = false;

  String? _hata;

  bool get _duzenlemeMi => widget.tarla != null;

  @override
  void initState() {
    super.initState();

    final tarla = widget.tarla;

    _adController = TextEditingController(text: tarla?.tarlaAdi ?? '');

    _ilController = TextEditingController(text: tarla?.il ?? '');

    _ilceController = TextEditingController(text: tarla?.ilce ?? '');

    _alanController = TextEditingController(
      text: tarla?.alanDekar.toString() ?? '',
    );

    _aciklamaController = TextEditingController(text: tarla?.aciklama ?? '');

    _seciliMahsulId = tarla?.mahsulId;

    _mahsulleriGetir();
  }

  @override
  void dispose() {
    _adController.dispose();
    _ilController.dispose();
    _ilceController.dispose();
    _alanController.dispose();
    _aciklamaController.dispose();

    super.dispose();
  }

  Future<void> _mahsulleriGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final mahsuller = await widget.apiServisi.mahsulleriGetir();

      if (!mounted) return;

      setState(() {
        _mahsuller = mahsuller;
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

  String? _zorunluAlan(String? deger, String alan, int maksimum) {
    final metin = deger?.trim() ?? '';

    if (metin.isEmpty) {
      return '$alan boş bırakılamaz.';
    }

    if (metin.length > maksimum) {
      return '$alan en fazla $maksimum karakter olabilir.';
    }

    return null;
  }

  String? _alanDogrula(String? deger) {
    final metin = deger?.trim() ?? '';

    if (!RegExp(r'^\d+([.,]\d{1,2})?$').hasMatch(metin)) {
      return 'Geçerli bir alan giriniz (örneğin 25,50).';
    }

    final alan = double.tryParse(metin.replaceAll(',', '.'));

    if (alan == null || !alan.isFinite || alan <= 0 || alan > 9999999999.99) {
      return 'Tarla alanı geçerli ve sıfırdan büyük olmalıdır.';
    }

    return null;
  }

  String? _bosIseNull(String metin) {
    final sonuc = metin.trim();

    return sonuc.isEmpty ? null : sonuc;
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
      'tarla_adi': _adController.text.trim(),
      'il': _ilController.text.trim(),
      'ilce': _bosIseNull(_ilceController.text),
      'alan_dekar': double.parse(
        _alanController.text.trim().replaceAll(',', '.'),
      ),
      'mahsul_id': _seciliMahsulId,
      'aciklama': _bosIseNull(_aciklamaController.text),
    };

    try {
      if (_duzenlemeMi) {
        await widget.apiServisi.tarlaGuncelle(widget.tarla!.tarlaId, veri);
      } else {
        await widget.apiServisi.tarlaEkle(veri);
      }

      if (!mounted) return;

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
    String? Function(String?)? validator,
    TextInputType? klavye,
    int? maxLength,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: klavye,
        maxLength: maxLength,
        maxLines: maxLines,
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

  Widget _formIcerigi() {
    final seciliMahsulAktif =
        _seciliMahsulId == null ||
        _mahsuller.any((mahsul) => mahsul.mahsulId == _seciliMahsulId);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: CircleAvatar(
                radius: 45,
                backgroundColor: Color(0xFFE5EFDE),
                child: Icon(
                  Icons.agriculture_outlined,
                  color: _anaRenk,
                  size: 46,
                ),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              _duzenlemeMi
                  ? 'Tarla Bilgilerini Düzenle'
                  : 'Yeni Tarla Bilgileri',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: _anaRenk,
              ),
            ),

            const SizedBox(height: 24),

            _formAlani(
              controller: _adController,
              baslik: 'Tarla Adı',
              ikon: Icons.landscape_outlined,
              maxLength: 100,
              validator: (deger) => _zorunluAlan(deger, 'Tarla adı', 100),
            ),

            _formAlani(
              controller: _ilController,
              baslik: 'İl',
              ikon: Icons.location_city_outlined,
              maxLength: 50,
              validator: (deger) => _zorunluAlan(deger, 'İl', 50),
            ),

            _formAlani(
              controller: _ilceController,
              baslik: 'İlçe (İsteğe bağlı)',
              ikon: Icons.location_on_outlined,
              maxLength: 50,
            ),

            _formAlani(
              controller: _alanController,
              baslik: 'Tarla Alanı (dekar)',
              ikon: Icons.square_foot,
              klavye: const TextInputType.numberWithOptions(decimal: true),
              validator: _alanDogrula,
            ),

            DropdownButtonFormField<int>(
              initialValue: _seciliMahsulId,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Yetiştirilen Mahsul',
                prefixIcon: const Icon(Icons.grass, color: _anaRenk),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),

              items: [
                const DropdownMenuItem<int>(
                  value: null,
                  child: Text('Mahsul seçilmedi'),
                ),

                if (!seciliMahsulAktif)
                  DropdownMenuItem<int>(
                    value: _seciliMahsulId,
                    child: Text(
                      '${widget.tarla?.mahsulAdi ?? 'Mevcut mahsul'} (Pasif)',
                    ),
                  ),

                ..._mahsuller.map(
                  (mahsul) => DropdownMenuItem<int>(
                    value: mahsul.mahsulId,
                    child: Text(mahsul.mahsulAdi),
                  ),
                ),
              ],

              onChanged: _kaydediliyor
                  ? null
                  : (deger) {
                      setState(() {
                        _seciliMahsulId = deger;
                      });
                    },

              validator: (deger) {
                if (deger != null &&
                    !_mahsuller.any((m) => m.mahsulId == deger)) {
                  return 'Geçerli bir mahsul seçiniz.';
                }

                return null;
              },
            ),

            const SizedBox(height: 20),

            _formAlani(
              controller: _aciklamaController,
              baslik: 'Açıklama (İsteğe bağlı)',
              ikon: Icons.notes,
              maxLines: 4,
              maxLength: 1000,
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _kaydediliyor ? null : _kaydet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _anaRenk,
                  foregroundColor: Colors.white,
                ),
                icon: _kaydediliyor
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: Text(
                  _kaydediliyor ? 'Kaydediliyor...' : 'Tarlayı Kaydet',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,
      appBar: AppBar(
        title: Text(_duzenlemeMi ? 'Tarla Düzenle' : 'Tarla Ekle'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
      ),

      body: SafeArea(
        child: _yukleniyor
            ? const Center(child: CircularProgressIndicator(color: _anaRenk))
            : _hata != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_hata!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _mahsulleriGetir,
                        child: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                ),
              )
            : _formIcerigi(),
      ),
    );
  }
}
