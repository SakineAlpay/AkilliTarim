import 'package:material_ui/material_ui.dart';

import '../../config/api_config.dart';
import '../../models/analiz/analiz.dart';
import '../../services/analiz/analiz_api_servisi.dart';

import 'analiz_detay_ekrani.dart';

class AnalizGecmisiEkrani extends StatefulWidget {
  final int? tarlaId;
  final String? tarlaAdi;
  final AnalizApiServisi? apiServisi;

  const AnalizGecmisiEkrani({
    super.key,
    this.tarlaId,
    this.tarlaAdi,
    this.apiServisi,
  });

  @override
  State<AnalizGecmisiEkrani> createState() => _AnalizGecmisiEkraniState();
}

class _AnalizGecmisiEkraniState extends State<AnalizGecmisiEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  late final AnalizApiServisi _apiServisi;

  List<AnalizOzeti> _analizler = [];

  bool _yukleniyor = true;

  String? _hata;

  int? _filtreTarlaId;

  String _filtreTur = 'tumu';

  @override
  void initState() {
    super.initState();

    _apiServisi =
        widget.apiServisi ?? AnalizApiServisi(baseUrl: ApiConfig.temelAdres);

    _analizleriGetir();
  }

  Future<void> _analizleriGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final analizler = await _apiServisi.analizleriGetir(
        tarlaId: widget.tarlaId,
      );

      if (!mounted) return;

      setState(() {
        _analizler = analizler;

        if (_filtreTarlaId != null &&
            !analizler.any((analiz) => analiz.tarlaId == _filtreTarlaId)) {
          _filtreTarlaId = null;
        }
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

  List<AnalizOzeti> get _filtrelenmisAnalizler {
    return _analizler.where((analiz) {
      final turUygun = _filtreTur == 'tumu' || analiz.analizTuru == _filtreTur;

      final tarlaUygun =
          _filtreTarlaId == null || analiz.tarlaId == _filtreTarlaId;

      return turUygun && tarlaUygun;
    }).toList();
  }

  Map<int, String> get _tarlaSecenekleri {
    final tarlalar = <int, String>{};

    for (final analiz in _analizler) {
      if (analiz.tarlaId != null) {
        tarlalar[analiz.tarlaId!] =
            analiz.tarlaAdi ?? 'Tarla ${analiz.tarlaId}';
      }
    }

    return tarlalar;
  }

  Future<void> _detayAc(AnalizOzeti analiz) async {
    await Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => AnalizDetayEkrani(
          analizId: analiz.analizId,
          apiServisi: _apiServisi,
        ),
      ),
    );
  }

  Widget _ozetKarti() {
    final toprakSayisi = _analizler
        .where((analiz) => analiz.toprakAnaliziMi)
        .length;

    final mahsulSayisi = _analizler.length - toprakSayisi;

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF205B39), Color(0xFF478A55)],
        ),

        borderRadius: BorderRadius.circular(20),
      ),

      child: Row(
        children: [
          _sayac('Toplam', _analizler.length),
          _sayac('Toprak', toprakSayisi),
          _sayac('Mahsul', mahsulSayisi),
        ],
      ),
    );
  }

  Widget _sayac(String baslik, int sayi) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$sayi',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 6),

          Text(baslik, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _filtreler() {
    final tarlalar = _tarlaSecenekleri;

    return Column(
      children: [
        if (widget.tarlaId == null) ...[
          InputDecorator(
            decoration: InputDecoration(
              labelText: 'Tarlaya göre filtrele',

              prefixIcon: const Icon(
                Icons.agriculture_outlined,
                color: _anaRenk,
              ),

              filled: true,
              fillColor: Colors.white,

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),

            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: _filtreTarlaId ?? 0,
                isExpanded: true,
                isDense: true,

                items: [
                  const DropdownMenuItem<int>(
                    value: 0,
                    child: Text('Tüm Tarlalar'),
                  ),

                  ...tarlalar.entries.map(
                    (tarla) => DropdownMenuItem<int>(
                      value: tarla.key,

                      child: Text(tarla.value, overflow: TextOverflow.ellipsis),
                    ),
                  ),
                ],

                onChanged: (deger) {
                  setState(() {
                    _filtreTarlaId = deger == 0 ? null : deger;
                  });
                },
              ),
            ),
          ),

          const SizedBox(height: 12),
        ],

        Wrap(
          spacing: 8,
          runSpacing: 8,

          children: [
            _filtreSecenegi('Tümü', 'tumu'),

            _filtreSecenegi('Toprak Analizi', 'toprak_analizi'),

            _filtreSecenegi('Mahsul Kontrolü', 'mahsul_kontrolu'),
          ],
        ),
      ],
    );
  }

  Widget _filtreSecenegi(String baslik, String deger) {
    return ChoiceChip(
      label: Text(baslik),

      selected: _filtreTur == deger,

      selectedColor: const Color(0xFFDDEAD8),

      onSelected: (_) {
        setState(() {
          _filtreTur = deger;
        });
      },
    );
  }

  Widget _analizKarti(AnalizOzeti analiz) {
    final mahsul = analiz.toprakAnaliziMi
        ? analiz.onerilenMahsul
        : analiz.secilenMahsul;

    final skor = analiz.toprakAnaliziMi
        ? analiz.oneriSkoru
        : analiz.secilenMahsulSkoru;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,

        child: InkWell(
          onTap: () => _detayAc(analiz),

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              children: [
                CircleAvatar(
                  radius: 27,
                  backgroundColor: const Color(0xFFE5EFDE),

                  child: Icon(
                    analiz.toprakAnaliziMi
                        ? Icons.science_outlined
                        : Icons.eco_outlined,

                    color: _anaRenk,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Text(
                        analiz.turAdi,

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _anaRenk,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(analiz.tarlaAdi ?? 'Tarla seçilmedi'),

                      if (mahsul != null) ...[
                        const SizedBox(height: 7),

                        Text(
                          skor == null
                              ? mahsul
                              : '$mahsul • %${skor.toStringAsFixed(2)}',

                          style: const TextStyle(
                            color: _anaRenk,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],

                      const SizedBox(height: 6),

                      Text(
                        analiz.tarihMetni,

                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const Icon(Icons.chevron_right, color: _anaRenk),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _bosListe() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 20),

      child: Column(
        children: [
          const Icon(Icons.history, size: 75, color: _anaRenk),

          const SizedBox(height: 18),

          Text(
            _analizler.isEmpty
                ? 'Henüz bir analiz bulunmuyor.'
                : 'Filtrelere uygun analiz bulunamadı.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _anaRenk,
            ),
          ),
        ],
      ),
    );
  }

  Widget _icerik() {
    if (_yukleniyor) {
      return const Center(child: CircularProgressIndicator(color: _anaRenk));
    }

    if (_hata != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisSize: MainAxisSize.min,

            children: [
              Text(_hata!, textAlign: TextAlign.center),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: _analizleriGetir,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    final analizler = _filtrelenmisAnalizler;

    return RefreshIndicator(
      onRefresh: _analizleriGetir,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),

        children: [
          if (widget.tarlaAdi != null) ...[
            Text(
              widget.tarlaAdi!,

              style: const TextStyle(
                fontSize: 22,
                color: _anaRenk,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),
          ],

          _ozetKarti(),

          const SizedBox(height: 22),

          _filtreler(),

          const SizedBox(height: 22),

          Text(
            'Kayıtlı Analizler (${analizler.length})',

            style: const TextStyle(
              fontSize: 19,
              color: _anaRenk,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          if (analizler.isEmpty)
            _bosListe()
          else
            ...analizler.map(_analizKarti),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: const Text('Analiz Geçmişi'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
      ),

      body: SafeArea(child: _icerik()),
    );
  }
}
