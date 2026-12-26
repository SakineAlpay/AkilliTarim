import 'package:material_ui/material_ui.dart';

import '../../config/api_config.dart';
import '../../models/tarla/tarla.dart';
import '../../services/tarla/tarla_api_servisi.dart';

import 'tarla_form_ekrani.dart';
import 'tarla_detay_ekrani.dart';

class TarlalarimEkrani extends StatefulWidget {
  final TarlaApiServisi? apiServisi;

  const TarlalarimEkrani({
    super.key,
    this.apiServisi,
  });

  @override
  State<TarlalarimEkrani> createState() =>
      _TarlalarimEkraniState();
}

class _TarlalarimEkraniState
    extends State<TarlalarimEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  late final TarlaApiServisi _apiServisi;

  final TextEditingController _aramaController =
      TextEditingController();

  List<Tarla> _tarlalar = [];

  bool _yukleniyor = true;

  String? _hata;

  @override
  void initState() {
    super.initState();

    _apiServisi = widget.apiServisi ??
        TarlaApiServisi(
          baseUrl: ApiConfig.temelAdres,
        );

    _tarlalariGetir();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  // ============================================
  // TARLALARI GETIR
  // ============================================

  Future<void> _tarlalariGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final tarlalar =
          await _apiServisi.tarlalariGetir();

      if (!mounted) return;

      setState(() {
        _tarlalar = tarlalar;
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

  // ============================================
  // YENI TARLA EKLE
  // ============================================

  Future<void> _tarlaEkle() async {
    final sonuc = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TarlaFormEkrani(
          apiServisi: _apiServisi,
        ),
      ),
    );

    if (sonuc == true && mounted) {
      // Yeni tarla eklendiğinde aramayı temizle.
      _aramaController.clear();

      await _tarlalariGetir();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tarla başarıyla eklendi.'),
          backgroundColor: _anaRenk,
        ),
      );
    }
  }

  // ============================================
  // TARLA DETAY EKRANI
  // ============================================

  Future<void> _detayAc(Tarla tarla) async {
    final silindi = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => TarlaDetayEkrani(
          tarlaId: tarla.tarlaId,
          apiServisi: _apiServisi,
        ),
      ),
    );

    if (!mounted) return;

    await _tarlalariGetir();

    if (!mounted) return;

    if (silindi == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tarla başarıyla silindi.'),
          backgroundColor: _anaRenk,
        ),
      );
    }
  }

  // ============================================
  // TARLA FILTRELEME
  // ============================================

  List<Tarla> get _filtrelenmisTarlalar {
    final arama =
        _aramaController.text.trim().toLowerCase();

    if (arama.isEmpty) {
      return _tarlalar;
    }

    return _tarlalar.where((tarla) {
      return tarla.tarlaAdi.toLowerCase().contains(arama) ||
          tarla.konum.toLowerCase().contains(arama) ||
          (tarla.mahsulAdi ?? '')
              .toLowerCase()
              .contains(arama);
    }).toList();
  }

  void _aramayiTemizle() {
    setState(() {
      _aramaController.clear();
    });
  }

  // ============================================
  // TOPLAM TARLA ALANI
  // ============================================

  double get _toplamAlan {
    return _tarlalar.fold<double>(
      0,
      (toplam, tarla) => toplam + tarla.alanDekar,
    );
  }

  // ============================================
  // OZET KARTI
  // ============================================

  Widget _ozetKarti() {
    return Container(
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF205B39),
            Color(0xFF478A55),
          ],
        ),

        borderRadius: BorderRadius.circular(22),
      ),

      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Toplam Tarla',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${_tarlalar.length}',
                  style: const TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(
            height: 60,

            child: VerticalDivider(
              color: Colors.white38,
            ),
          ),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,

              children: [
                const Text(
                  'Toplam Alan',
                  style: TextStyle(
                    color: Colors.white70,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  '${_toplamAlan.toStringAsFixed(2)} da',
                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontSize: 23,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // ARAMA KUTUSU
  // ============================================

  Widget _aramaKutusu() {
    return TextField(
      controller: _aramaController,

      onChanged: (_) {
        setState(() {});
      },

      decoration: InputDecoration(
        hintText: 'Tarla ara...',

        prefixIcon: const Icon(
          Icons.search,
          color: _anaRenk,
        ),

        suffixIcon: _aramaController.text.isNotEmpty
            ? IconButton(
                onPressed: _aramayiTemizle,
                tooltip: 'Aramayı temizle',

                icon: const Icon(
                  Icons.close,
                  color: _anaRenk,
                ),
              )
            : null,

        filled: true,
        fillColor: Colors.white,

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  // ============================================
  // TARLA KARTI
  // ============================================

  Widget _tarlaKarti(Tarla tarla) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,

        child: InkWell(
          onTap: () => _detayAc(tarla),

          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Row(
              children: [
                Container(
                  width: 62,
                  height: 62,

                  decoration: BoxDecoration(
                    color: const Color(0xFFE5EFDE),
                    borderRadius: BorderRadius.circular(15),
                  ),

                  child: const Icon(
                    Icons.agriculture_outlined,
                    color: _anaRenk,
                    size: 33,
                  ),
                ),

                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Text(
                        tarla.tarlaAdi,

                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: _anaRenk,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(
                        tarla.konum,

                        style: const TextStyle(
                          color: Colors.black54,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Wrap(
                        spacing: 8,
                        runSpacing: 6,

                        children: [
                          Text(
                            '${tarla.alanDekar.toStringAsFixed(2)} da',

                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          Text(
                            tarla.mahsulAdi ??
                                'Mahsul seçilmedi',

                            style: const TextStyle(
                              color: _anaRenk,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const Icon(
                  Icons.chevron_right,
                  color: _anaRenk,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================
  // BOS LISTE EKRANI
  // ============================================

  Widget _bosListe() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 48,
      ),

      child: Column(
        children: [
          const Icon(
            Icons.agriculture_outlined,
            size: 80,
            color: _anaRenk,
          ),

          const SizedBox(height: 18),

          Text(
            _tarlalar.isEmpty
                ? 'Henüz tarlanız bulunmuyor.'
                : 'Aramanıza uygun tarla bulunamadı.',

            textAlign: TextAlign.center,

            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _anaRenk,
            ),
          ),

          if (_tarlalar.isEmpty) ...[
            const SizedBox(height: 12),

            FilledButton.icon(
              onPressed: _tarlaEkle,
              icon: const Icon(Icons.add),
              label: const Text('İlk Tarlanı Ekle'),
            ),
          ] else ...[
            const SizedBox(height: 12),

            OutlinedButton(
              onPressed: _aramayiTemizle,
              child: const Text('Aramayı Temizle'),
            ),
          ],
        ],
      ),
    );
  }

  // ============================================
  // EKRAN ICERIGI
  // ============================================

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

              ElevatedButton.icon(
                onPressed: _tarlalariGetir,
                icon: const Icon(Icons.refresh),
                label: const Text('Tekrar Dene'),
              ),
            ],
          ),
        ),
      );
    }

    final tarlalar = _filtrelenmisTarlalar;

    return RefreshIndicator(
      onRefresh: _tarlalariGetir,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.fromLTRB(
          20,
          20,
          20,
          100,
        ),

        children: [
          _ozetKarti(),

          const SizedBox(height: 22),

          _aramaKutusu(),

          const SizedBox(height: 24),

          Text(
            'Kayıtlı Tarlalar (${tarlalar.length})',

            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: _anaRenk,
            ),
          ),

          const SizedBox(height: 15),

          if (tarlalar.isEmpty)
            _bosListe()
          else
            ...tarlalar.map(_tarlaKarti),
        ],
      ),
    );
  }

  // ============================================
  // ANA EKRAN
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: const Text('Tarlalarım'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
      ),

      body: SafeArea(
        top: false,
        child: _icerik(),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tarlaEkle,
        backgroundColor: _anaRenk,
        foregroundColor: Colors.white,

        icon: const Icon(Icons.add),

        label: const Text('Tarla Ekle'),
      ),
    );
  }
}