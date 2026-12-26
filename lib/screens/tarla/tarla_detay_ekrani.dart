import 'package:material_ui/material_ui.dart';

import '../../models/tarla/tarla.dart';
import '../../services/tarla/tarla_api_servisi.dart';

import '../analiz/analiz_gecmisi_ekrani.dart';
import 'tarla_form_ekrani.dart';

class TarlaDetayEkrani extends StatefulWidget {
  final int tarlaId;
  final TarlaApiServisi apiServisi;

  const TarlaDetayEkrani({
    super.key,
    required this.tarlaId,
    required this.apiServisi,
  });

  @override
  State<TarlaDetayEkrani> createState() =>
      _TarlaDetayEkraniState();
}

class _TarlaDetayEkraniState
    extends State<TarlaDetayEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  Tarla? _tarla;

  bool _yukleniyor = true;
  bool _siliniyor = false;

  String? _hata;

  @override
  void initState() {
    super.initState();
    _tarlaGetir();
  }

  // ============================================
  // TARLA BILGILERINI GETIR
  // ============================================

  Future<void> _tarlaGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final tarla = await widget.apiServisi.tarlaGetir(
        widget.tarlaId,
      );

      if (!mounted) return;

      setState(() {
        _tarla = tarla;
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
  // TARLA ANALIZLERI
  // ============================================

  void _tarlaAnalizleriniAc() {
    final tarla = _tarla;

    if (tarla == null) return;

    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (_) => AnalizGecmisiEkrani(
          tarlaId: tarla.tarlaId,
          tarlaAdi: tarla.tarlaAdi,
        ),
      ),
    );
  }

  // ============================================
  // TARLA DUZENLE
  // ============================================

  Future<void> _duzenle() async {
    final sonuc = await Navigator.push<bool>(
      context,

      MaterialPageRoute(
        builder: (_) => TarlaFormEkrani(
          apiServisi: widget.apiServisi,
          tarla: _tarla!,
        ),
      ),
    );

    if (sonuc == true && mounted) {
      await _tarlaGetir();

      if (!mounted) return;

      if (_hata == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Tarla başarıyla güncellendi.',
            ),
            backgroundColor: _anaRenk,
          ),
        );
      }
    }
  }

  // ============================================
  // TARLA SIL
  // ============================================

  Future<void> _sil() async {
    if (_siliniyor) return;

    final onay = await showDialog<bool>(
      context: context,

      builder: (dialogContext) => AlertDialog(
        title: const Text('Tarlayı Sil'),

        content: Text(
          '${_tarla!.tarlaAdi} adlı tarlayı '
          'silmek istediğinizden emin misiniz?',
        ),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, false);
            },

            child: const Text('Vazgeç'),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            child: const Text(
              'Sil',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (onay != true || !mounted) return;

    setState(() {
      _siliniyor = true;
    });

    try {
      await widget.apiServisi.tarlaSil(
        widget.tarlaId,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (hata) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hata.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _siliniyor = false;
        });
      }
    }
  }

  // ============================================
  // BILGI SATIRI
  // ============================================

  Widget _bilgi(
    IconData ikon,
    String baslik,
    String deger,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            ikon,
            color: _anaRenk,
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  baslik,

                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  deger,

                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _tarihBicimlendir(DateTime tarih) {
    final yerel = tarih.toLocal();

    final gun = yerel.day.toString().padLeft(2, '0');
    final ay = yerel.month.toString().padLeft(2, '0');

    return '$gun.$ay.${yerel.year}';
  }

  // ============================================
  // TARLA ICERIGI
  // ============================================

  Widget _icerik() {
    final tarla = _tarla!;

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        Container(
          padding: const EdgeInsets.all(24),

          decoration: BoxDecoration(
            color: _anaRenk,
            borderRadius: BorderRadius.circular(22),
          ),

          child: Column(
            children: [
              const CircleAvatar(
                radius: 38,
                backgroundColor: Colors.white,

                child: Icon(
                  Icons.agriculture,
                  color: _anaRenk,
                  size: 42,
                ),
              ),

              const SizedBox(height: 16),

              Text(
                tarla.tarlaAdi,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                tarla.konum,

                style: const TextStyle(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        Container(
          padding: const EdgeInsets.all(20),

          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),

          child: Column(
            children: [
              _bilgi(
                Icons.location_on_outlined,
                'Konum',
                tarla.konum,
              ),

              const Divider(),

              _bilgi(
                Icons.square_foot,
                'Tarla Alanı',
                '${tarla.alanDekar.toStringAsFixed(2)} dekar',
              ),

              const Divider(),

              _bilgi(
                Icons.grass,
                'Yetiştirilen Mahsul',
                tarla.mahsulAdi ?? 'Mahsul seçilmedi',
              ),

              const Divider(),

              _bilgi(
                Icons.notes,
                'Açıklama',
                tarla.aciklama ?? 'Açıklama bulunmuyor.',
              ),

              const Divider(),

              _bilgi(
                Icons.calendar_today_outlined,
                'Kayıt Tarihi',
                _tarihBicimlendir(
                  tarla.olusturmaTarihi,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Tarla analizleri
        SizedBox(
          height: 54,

          child: ElevatedButton.icon(
            onPressed:
                _siliniyor ? null : _tarlaAnalizleriniAc,

            style: ElevatedButton.styleFrom(
              backgroundColor: _anaRenk,
              foregroundColor: Colors.white,
            ),

            icon: const Icon(Icons.analytics_outlined),

            label: const Text('Tarla Analizleri'),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 54,

          child: OutlinedButton.icon(
            onPressed: _siliniyor ? null : _duzenle,

            style: OutlinedButton.styleFrom(
              foregroundColor: _anaRenk,
              side: const BorderSide(
                color: _anaRenk,
              ),
            ),

            icon: const Icon(Icons.edit_outlined),

            label: const Text('Tarlayı Düzenle'),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 54,

          child: OutlinedButton.icon(
            onPressed: _siliniyor ? null : _sil,

            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(
                color: Colors.red,
              ),
            ),

            icon: const Icon(Icons.delete_outline),

            label: Text(
              _siliniyor
                  ? 'Siliniyor...'
                  : 'Tarlayı Sil',
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: const Text('Tarla Detayı'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
      ),

      body: _yukleniyor
          ? const Center(
              child: CircularProgressIndicator(
                color: _anaRenk,
              ),
            )
          : _hata != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),

                    child: Column(
                      mainAxisSize: MainAxisSize.min,

                      children: [
                        Text(
                          _hata!,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 16),

                        ElevatedButton(
                          onPressed: _tarlaGetir,
                          child: const Text('Tekrar Dene'),
                        ),
                      ],
                    ),
                  ),
                )
              : _icerik(),
    );
  }
}