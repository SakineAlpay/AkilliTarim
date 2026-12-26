import 'package:material_ui/material_ui.dart';

import '../../models/rehber/rehber.dart';
import '../../services/rehber/rehber_api_servisi.dart';

class RehberFormEkrani extends StatefulWidget {
  final RehberApiServisi apiServisi;
  final Rehber? rehber;

  const RehberFormEkrani({super.key, required this.apiServisi, this.rehber});

  @override
  State<RehberFormEkrani> createState() => _RehberFormEkraniState();
}

class _RehberFormEkraniState extends State<RehberFormEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  final _formAnahtari = GlobalKey<FormState>();

  final _baslikController = TextEditingController();
  final _ekimController = TextEditingController();
  final _hasatController = TextEditingController();
  final _sulamaController = TextEditingController();
  final _toprakController = TextEditingController();
  final _gubreController = TextEditingController();
  final _hastalikController = TextEditingController();
  final _aciklamaController = TextEditingController();
  final _kaynakController = TextEditingController();

  List<RehberMahsulu> _mahsuller = [];

  int? _secilenMahsulId;

  bool _yukleniyor = true;
  bool _kaydediliyor = false;

  String? _hataMesaji;

  bool get _duzenlemeModu => widget.rehber != null;

  @override
  void initState() {
    super.initState();

    final icerik = widget.rehber?.icerik;

    if (icerik != null) {
      _secilenMahsulId = icerik.mahsulId;

      _baslikController.text = icerik.baslik;
      _ekimController.text = icerik.ekimBilgisi;
      _hasatController.text = icerik.hasatBilgisi;
      _sulamaController.text = icerik.sulamaBilgisi;
      _toprakController.text = icerik.toprakGereksinimi;

      _gubreController.text = icerik.gubrelemeBilgisi ?? '';

      _hastalikController.text = icerik.hastalikVeZararlilar ?? '';

      _aciklamaController.text = icerik.genelAciklama ?? '';

      _kaynakController.text = icerik.kaynaklar;
    }

    _mahsulleriGetir();
  }

  @override
  void dispose() {
    _baslikController.dispose();
    _ekimController.dispose();
    _hasatController.dispose();
    _sulamaController.dispose();
    _toprakController.dispose();
    _gubreController.dispose();
    _hastalikController.dispose();
    _aciklamaController.dispose();
    _kaynakController.dispose();

    super.dispose();
  }

  Future<void> _mahsulleriGetir() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final mahsuller = await widget.apiServisi.mahsulleriListele();

      if (!mounted) return;

      setState(() {
        _mahsuller = mahsuller;

        if (!_mahsuller.any((mahsul) => mahsul.mahsulId == _secilenMahsulId)) {
          _secilenMahsulId = null;
        }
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

  String? _opsiyonelMetin(String metin) {
    final temiz = metin.trim();

    return temiz.isEmpty ? null : temiz;
  }

  Future<void> _kaydet() async {
    if (_kaydediliyor) return;

    if (!_formAnahtari.currentState!.validate()) {
      return;
    }

    if (_secilenMahsulId == null) return;

    FocusScope.of(context).unfocus();

    final icerik = RehberIcerigi(
      mahsulId: _secilenMahsulId!,
      baslik: _baslikController.text.trim(),
      ekimBilgisi: _ekimController.text.trim(),
      hasatBilgisi: _hasatController.text.trim(),
      sulamaBilgisi: _sulamaController.text.trim(),
      toprakGereksinimi: _toprakController.text.trim(),
      gubrelemeBilgisi: _opsiyonelMetin(_gubreController.text),
      hastalikVeZararlilar: _opsiyonelMetin(_hastalikController.text),
      genelAciklama: _opsiyonelMetin(_aciklamaController.text),
      kaynaklar: _kaynakController.text.trim(),
    );

    setState(() {
      _kaydediliyor = true;
    });

    try {
      if (_duzenlemeModu) {
        await widget.apiServisi.rehberGuncelle(widget.rehber!.rehberId, icerik);
      } else {
        await widget.apiServisi.rehberOlustur(icerik);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _duzenlemeModu
                ? 'Rehber güncellendi.'
                : 'Rehber taslak olarak oluşturuldu.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (hata) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(hata.toString())));
    } finally {
      if (mounted) {
        setState(() {
          _kaydediliyor = false;
        });
      }
    }
  }

  Widget _metinAlani({
    required String baslik,
    required TextEditingController controller,
    bool zorunlu = true,
    int satir = 4,
    int maksimum = 10000,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        enabled: !_kaydediliyor,
        minLines: satir,
        maxLines: satir,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: zorunlu ? '$baslik *' : baslik,
          alignLabelWithHint: true,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        validator: (deger) {
          final metin = deger?.trim() ?? '';

          if (zorunlu && metin.isEmpty) {
            return '$baslik zorunludur.';
          }

          if (metin.length > maksimum) {
            return 'En fazla $maksimum karakter giriniz.';
          }

          return null;
        },
      ),
    );
  }

  Widget _mahsulSecimi() {
    return DropdownButtonFormField<int>(
      initialValue: _secilenMahsulId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: 'Mahsul Seçiniz *',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      items: _mahsuller.map((mahsul) {
        return DropdownMenuItem<int>(
          value: mahsul.mahsulId,
          child: Text(mahsul.mahsulAdi, overflow: TextOverflow.ellipsis),
        );
      }).toList(),
      onChanged: _kaydediliyor
          ? null
          : (deger) {
              setState(() {
                _secilenMahsulId = deger;
              });
            },
      validator: (deger) {
        if (deger == null) {
          return 'Bir mahsul seçiniz.';
        }

        return null;
      },
    );
  }

  Widget _form() {
    return Form(
      key: _formAnahtari,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          if (widget.rehber?.onaylandiMi == true)
            Container(
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEFD6),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Text(
                'Onaylanmış rehberi güncellediğinizde '
                'rehber yeniden taslak durumuna geçecektir. '
                'Tekrar onaylanana kadar çiftçilere gösterilmez.',
              ),
            ),
          _mahsulSecimi(),
          const SizedBox(height: 18),
          _metinAlani(
            baslik: 'Rehber Başlığı',
            controller: _baslikController,
            satir: 1,
            maksimum: 150,
          ),
          _metinAlani(
            baslik: 'Genel Açıklama',
            controller: _aciklamaController,
            zorunlu: false,
          ),
          _metinAlani(baslik: 'Ekim Bilgisi', controller: _ekimController),
          _metinAlani(
            baslik: 'Toprak Gereksinimi',
            controller: _toprakController,
          ),
          _metinAlani(baslik: 'Sulama Bilgisi', controller: _sulamaController),
          _metinAlani(
            baslik: 'Gübreleme Bilgisi',
            controller: _gubreController,
            zorunlu: false,
          ),
          _metinAlani(
            baslik: 'Hastalık ve Zararlılar',
            controller: _hastalikController,
            zorunlu: false,
          ),
          _metinAlani(baslik: 'Hasat Bilgisi', controller: _hasatController),
          _metinAlani(baslik: 'Kaynaklar', controller: _kaynakController),
          const Text(
            '* işaretli alanların doldurulması zorunludur.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _kaydediliyor ? null : _kaydet,
              style: FilledButton.styleFrom(backgroundColor: _anaRenk),
              icon: _kaydediliyor
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                _kaydediliyor ? 'Kaydediliyor...' : 'Taslak Olarak Kaydet',
              ),
            ),
          ),
          const SizedBox(height: 22),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,
      appBar: AppBar(
        title: Text(_duzenlemeModu ? 'Rehberi Düzenle' : 'Yeni Mahsul Rehberi'),
      ),
      body: SafeArea(
        child: _yukleniyor
            ? const Center(child: CircularProgressIndicator(color: _anaRenk))
            : _hataMesaji != null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(_hataMesaji!, textAlign: TextAlign.center),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _mahsulleriGetir,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                ),
              )
            : _form(),
      ),
    );
  }
}
