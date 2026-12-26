import 'package:material_ui/material_ui.dart';

import '../../models/rehber/rehber.dart';
import '../../services/rehber/rehber_api_servisi.dart';

import 'rehber_detay_ekrani.dart';
import 'rehber_form_ekrani.dart';

class RehberListeEkrani extends StatefulWidget {
  final String rol;
  final RehberApiServisi? apiServisi;

  const RehberListeEkrani({super.key, required this.rol, this.apiServisi});

  @override
  State<RehberListeEkrani> createState() => _RehberListeEkraniState();
}

class _RehberListeEkraniState extends State<RehberListeEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  late final RehberApiServisi _apiServisi;
  late Future<List<Rehber>> _rehberler;

  final TextEditingController _aramaController = TextEditingController();

  String _arama = '';
  String _durum = 'tum';
  bool _kendiRehberlerim = true;

  bool get _muhendisMi => widget.rol == 'MUHENDIS';
  bool get _adminMi => widget.rol == 'ADMIN';

  bool get _yonetimModu => _adminMi || (_muhendisMi && _kendiRehberlerim);

  String get _baslik {
    if (_adminMi) return 'Rehber Onay Yönetimi';

    if (_muhendisMi && _kendiRehberlerim) {
      return 'Rehberlerim';
    }

    return 'Mahsul Rehberleri';
  }

  @override
  void initState() {
    super.initState();

    _apiServisi = widget.apiServisi ?? RehberApiServisi();

    if (_adminMi) {
      _durum = 'bekliyor';
    }

    _rehberler = _verileriGetir();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  Future<List<Rehber>> _verileriGetir() {
    final String kapsam;

    if (_adminMi) {
      kapsam = 'tum';
    } else if (_muhendisMi && _kendiRehberlerim) {
      kapsam = 'kendi';
    } else {
      kapsam = 'yayinda';
    }

    return _apiServisi.rehberleriListele(kapsam: kapsam);
  }

  Future<void> _yenile() async {
    final gelecek = _verileriGetir();

    setState(() {
      _rehberler = gelecek;
    });

    try {
      await gelecek;
    } catch (_) {
      // Hata FutureBuilder tarafindan gosterilir.
    }
  }

  String _aramaMetni(String metin) {
    return metin.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  }

  List<Rehber> _filtrele(List<Rehber> rehberler) {
    final arama = _aramaMetni(_arama.trim());

    return rehberler.where((rehber) {
      final aramaUygun =
          _aramaMetni(rehber.baslik).contains(arama) ||
          _aramaMetni(rehber.mahsulAdi).contains(arama);

      final durumUygun =
          !_yonetimModu || _durum == 'tum' || rehber.onayDurumu == _durum;

      return aramaUygun && durumUygun;
    }).toList();
  }

  Future<void> _rehberOlustur() async {
    final sonuc = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RehberFormEkrani(apiServisi: _apiServisi),
      ),
    );

    if (sonuc == true && mounted) {
      await _yenile();
    }
  }

  Future<void> _detayAc(Rehber rehber) async {
    final sonuc = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RehberDetayEkrani(
          rehberId: rehber.rehberId,
          apiServisi: _apiServisi,
          muhendisYonetimi: _muhendisMi && _kendiRehberlerim,
          adminYonetimi: _adminMi,
        ),
      ),
    );

    if (sonuc == true && mounted) {
      await _yenile();
    }
  }

  Color _durumRengi(Rehber rehber) {
    if (rehber.onaylandiMi) return _anaRenk;

    if (rehber.bekliyorMu) {
      return const Color(0xFF997129);
    }

    if (rehber.reddedildiMi) {
      return const Color(0xFFB74B4B);
    }

    return Colors.blueGrey;
  }

  Widget _aramaAlani() {
    return TextField(
      controller: _aramaController,
      onChanged: (deger) {
        setState(() {
          _arama = deger;
        });
      },
      decoration: InputDecoration(
        hintText: 'Mahsul veya rehber ara...',
        prefixIcon: const Icon(Icons.search, color: _anaRenk),
        suffixIcon: _arama.isEmpty
            ? null
            : IconButton(
                onPressed: () {
                  _aramaController.clear();

                  setState(() {
                    _arama = '';
                  });
                },
                icon: const Icon(Icons.close),
              ),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  Widget _durumFiltreleri() {
    const durumlar = {
      'tum': 'Tümü',
      'taslak': 'Taslak',
      'bekliyor': 'Bekliyor',
      'onaylandi': 'Onaylandı',
      'reddedildi': 'Reddedildi',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: durumlar.entries.map((durum) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(durum.value),
              selected: _durum == durum.key,
              selectedColor: const Color(0xFFDCEAD7),
              onSelected: (_) {
                setState(() {
                  _durum = durum.key;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _muhendisSecimi() {
    return SegmentedButton<bool>(
      segments: const [
        ButtonSegment(
          value: true,
          label: Text('Rehberlerim'),
          icon: Icon(Icons.edit_note),
        ),
        ButtonSegment(
          value: false,
          label: Text('Yayındakiler'),
          icon: Icon(Icons.menu_book),
        ),
      ],
      selected: {_kendiRehberlerim},
      onSelectionChanged: (secim) {
        setState(() {
          _kendiRehberlerim = secim.first;
          _durum = 'tum';
          _rehberler = _verileriGetir();
        });
      },
    );
  }

  Widget _rehberKarti(Rehber rehber) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _detayAc(rehber),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EFDE),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.menu_book_outlined,
                  color: _anaRenk,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rehber.baslik,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _anaRenk,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      rehber.mahsulAdi,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rehber.muhendisAdi,
                      style: const TextStyle(
                        color: Colors.black54,
                        fontSize: 12,
                      ),
                    ),
                    if (_yonetimModu) ...[
                      const SizedBox(height: 8),
                      Text(
                        rehber.durumMetni,
                        style: TextStyle(
                          color: _durumRengi(rehber),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: _anaRenk),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bosEkran() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 65),
      child: Column(
        children: [
          Icon(Icons.menu_book_outlined, size: 65, color: Colors.grey),
          SizedBox(height: 18),
          Text(
            'Rehber bulunamadı',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(
            'Arama veya filtre seçeneklerini kontrol edin.',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _hataEkrani(Object hata) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 56, color: _anaRenk),
            const SizedBox(height: 16),
            Text(hata.toString(), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _yenile,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar Dene'),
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
      appBar: AppBar(title: Text(_baslik)),
      floatingActionButton: _muhendisMi && _kendiRehberlerim
          ? FloatingActionButton.extended(
              onPressed: _rehberOlustur,
              backgroundColor: _anaRenk,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('Rehber Ekle'),
            )
          : null,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_muhendisMi) ...[
                _muhendisSecimi(),
                const SizedBox(height: 16),
              ],
              _aramaAlani(),
              if (_yonetimModu) ...[
                const SizedBox(height: 12),
                _durumFiltreleri(),
              ],
              const SizedBox(height: 16),
              Expanded(
                child: FutureBuilder<List<Rehber>>(
                  future: _rehberler,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: _anaRenk),
                      );
                    }

                    if (snapshot.hasError) {
                      return _hataEkrani(snapshot.error!);
                    }

                    final rehberler = _filtrele(snapshot.data ?? []);

                    return RefreshIndicator(
                      onRefresh: _yenile,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 90),
                        children: [
                          Text(
                            'Rehberler (${rehberler.length})',
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              color: _anaRenk,
                            ),
                          ),
                          const SizedBox(height: 14),
                          if (rehberler.isEmpty)
                            _bosEkran()
                          else
                            ...rehberler.map(_rehberKarti),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
