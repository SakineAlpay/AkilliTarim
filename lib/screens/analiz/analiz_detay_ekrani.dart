import 'package:material_ui/material_ui.dart';

import '../../models/analiz/analiz.dart';
import '../../services/analiz/analiz_api_servisi.dart';

class AnalizDetayEkrani extends StatefulWidget {
  final int analizId;
  final AnalizApiServisi apiServisi;

  const AnalizDetayEkrani({
    super.key,
    required this.analizId,
    required this.apiServisi,
  });

  @override
  State<AnalizDetayEkrani> createState() => _AnalizDetayEkraniState();
}

class _AnalizDetayEkraniState extends State<AnalizDetayEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  AnalizDetayi? _analiz;

  bool _yukleniyor = true;

  String? _hata;

  @override
  void initState() {
    super.initState();

    _analiziGetir();
  }

  Future<void> _analiziGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final analiz = await widget.apiServisi.analizGetir(widget.analizId);

      if (!mounted) return;

      setState(() {
        _analiz = analiz;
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

  Widget _kart({required String baslik, required List<Widget> cocuklar}) {
    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            baslik,

            style: const TextStyle(
              color: _anaRenk,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),

          const SizedBox(height: 14),

          ...cocuklar,
        ],
      ),
    );
  }

  Widget _bilgi(String baslik, String deger) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),

      child: Row(
        children: [
          Expanded(
            child: Text(baslik, style: const TextStyle(color: Colors.black54)),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Text(
              deger,
              textAlign: TextAlign.end,

              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _oneriKarti(AnalizOnerisi oneri) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),

      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),

            child: Image.asset(
              'assets/images/mahsuller/${oneri.mahsulKodu}.jpg',
              width: 56,
              height: 56,
              fit: BoxFit.cover,

              errorBuilder: (_, error, stackTrace) {
                return Container(
                  width: 56,
                  height: 56,
                  color: const Color(0xFFE5EFDE),

                  child: const Icon(Icons.grass, color: _anaRenk),
                );
              },
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  oneri.mahsulAdi,

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 8),

                LinearProgressIndicator(
                  value: (oneri.skor / 100).clamp(0.0, 1.0).toDouble(),

                  color: _anaRenk,
                  backgroundColor: const Color(0xFFE5EFDE),
                  minHeight: 7,
                ),
              ],
            ),
          ),

          const SizedBox(width: 14),

          Text(
            '%${oneri.skor.toStringAsFixed(2)}',

            style: const TextStyle(
              color: _anaRenk,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _degerlendirmeKarti(AnalizDegerlendirmesi degerlendirme) {
    final Color renk;

    if (degerlendirme.durum == 'yuksek') {
      renk = _anaRenk;
    } else if (degerlendirme.durum == 'orta') {
      renk = Colors.orange.shade800;
    } else {
      renk = Colors.red.shade700;
    }

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(18),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(
            degerlendirme.mahsulAdi,

            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
          ),

          const SizedBox(height: 12),

          Text(
            '%${degerlendirme.modelSkoru.toStringAsFixed(2)}',

            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: renk,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            '${degerlendirme.durumAdi} model skoru',

            style: TextStyle(fontWeight: FontWeight.w600, color: renk),
          ),

          const SizedBox(height: 12),

          Text(degerlendirme.mesaj),
        ],
      ),
    );
  }

  Widget _icerik() {
    final analiz = _analiz!;
    final veriler = analiz.toprakVerisi;
    final ozet = analiz.ozet;

    return ListView(
      padding: const EdgeInsets.all(20),

      children: [
        Container(
          padding: const EdgeInsets.all(22),

          decoration: BoxDecoration(
            color: _anaRenk,
            borderRadius: BorderRadius.circular(20),
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Icon(
                ozet.toprakAnaliziMi
                    ? Icons.science_outlined
                    : Icons.eco_outlined,

                color: Colors.white,
                size: 38,
              ),

              const SizedBox(height: 12),

              Text(
                ozet.turAdi,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                ozet.tarlaAdi ?? 'Tarlaya bağlı olmayan analiz',

                style: const TextStyle(color: Colors.white),
              ),

              const SizedBox(height: 6),

              Text(
                ozet.tarihMetni,

                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),

        if (analiz.degerlendirme != null) ...[
          const SizedBox(height: 18),

          _degerlendirmeKarti(analiz.degerlendirme!),
        ],

        const SizedBox(height: 18),

        _kart(
          baslik: 'Mahsul Önerileri',

          cocuklar: [
            if (analiz.oneriler.isEmpty)
              const Text('Mahsul önerisi bulunamadı.')
            else
              ...analiz.oneriler.map(_oneriKarti),
          ],
        ),

        const SizedBox(height: 18),

        _kart(
          baslik: 'Toprak ve İklim Bilgileri',

          cocuklar: [
            _bilgi('Azot (N)', '${veriler.azot}'),
            const Divider(),

            _bilgi('Fosfor (P)', '${veriler.fosfor}'),
            const Divider(),

            _bilgi('Potasyum (K)', '${veriler.potasyum}'),
            const Divider(),

            _bilgi('pH', '${veriler.ph}'),
            const Divider(),

            _bilgi('Sıcaklık', '${veriler.sicaklik} °C'),
            const Divider(),

            _bilgi('Nem', '%${veriler.nem}'),
            const Divider(),

            _bilgi('Yağış', '${veriler.yagis} mm'),
          ],
        ),

        const SizedBox(height: 18),

        _kart(
          baslik: 'Analiz Bilgileri',

          cocuklar: [
            _bilgi('Algoritma', ozet.algoritma),
            _bilgi('Tarih', ozet.tarihMetni),
          ],
        ),

        const SizedBox(height: 18),

        const Text(
          'Model skorları gerçek tarımsal yetişme '
          'garantisi değildir.',

          textAlign: TextAlign.center,

          style: TextStyle(color: Colors.black54, fontSize: 12),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: const Text('Analiz Detayı'),
        backgroundColor: _arkaPlan,
        foregroundColor: _anaRenk,
      ),

      body: _yukleniyor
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
                      onPressed: _analiziGetir,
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
