import 'package:material_ui/material_ui.dart';

import '../../config/api_config.dart';
import '../../models/tarla/tarla.dart';
import '../../services/tarla/tarla_api_servisi.dart';
import '../../utils/renkler.dart';

class TarlaSecimAlani extends StatefulWidget {
  final int? seciliTarlaId;
  final ValueChanged<int?> onChanged;
  final bool etkin;
  final TarlaApiServisi? apiServisi;

  const TarlaSecimAlani({
    super.key,
    required this.seciliTarlaId,
    required this.onChanged,
    this.etkin = true,
    this.apiServisi,
  });

  @override
  State<TarlaSecimAlani> createState() => _TarlaSecimAlaniState();
}

class _TarlaSecimAlaniState extends State<TarlaSecimAlani> {
  late final TarlaApiServisi _apiServisi;

  List<Tarla> _tarlalar = [];

  bool _yukleniyor = true;

  String? _hata;

  @override
  void initState() {
    super.initState();

    _apiServisi =
        widget.apiServisi ?? TarlaApiServisi(baseUrl: ApiConfig.temelAdres);

    _tarlalariGetir();
  }

  Future<void> _tarlalariGetir() async {
    setState(() {
      _yukleniyor = true;
      _hata = null;
    });

    try {
      final tarlalar = await _apiServisi.tarlalariGetir();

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

  @override
  Widget build(BuildContext context) {
    const anaRenk = UygulamaRenkleri.anaRenk;

    if (_yukleniyor) {
      return const Padding(
        padding: EdgeInsets.all(12),

        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,

              child: CircularProgressIndicator(color: anaRenk, strokeWidth: 2),
            ),

            SizedBox(width: 12),

            Text('Tarlalar yükleniyor...'),
          ],
        ),
      );
    }

    if (_hata != null) {
      return Container(
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            const Text(
              'Tarlalar yüklenemedi.',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text(_hata!),

            const SizedBox(height: 6),

            const Text('Tarla seçmeden analiz yapabilirsiniz.'),

            TextButton.icon(
              onPressed: widget.etkin ? _tarlalariGetir : null,

              icon: const Icon(Icons.refresh),

              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      );
    }

    final seciliIdGecerli = _tarlalar.any(
      (tarla) => tarla.tarlaId == widget.seciliTarlaId,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        InputDecorator(
          decoration: InputDecoration(
            labelText: 'Tarla Seçimi',

            prefixIcon: const Icon(Icons.agriculture_outlined, color: anaRenk),

            filled: true,
            fillColor: Colors.white,

            border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
          ),

          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              isExpanded: true,
              isDense: true,

              value: seciliIdGecerli ? widget.seciliTarlaId : 0,

              items: [
                const DropdownMenuItem<int>(
                  value: 0,
                  child: Text('Tarla seçmeden analiz et'),
                ),

                ..._tarlalar.map(
                  (tarla) => DropdownMenuItem<int>(
                    value: tarla.tarlaId,

                    child: Text(
                      tarla.tarlaAdi,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],

              onChanged: widget.etkin
                  ? (deger) {
                      widget.onChanged(deger == 0 ? null : deger);
                    }
                  : null,
            ),
          ),
        ),

        const SizedBox(height: 8),

        Text(
          _tarlalar.isEmpty
              ? 'Henüz kayıtlı tarlanız bulunmuyor.'
              : 'Analizi bir tarlanızla ilişkilendirebilirsiniz.',

          style: const TextStyle(fontSize: 12, color: Color(0xFF68766A)),
        ),
      ],
    );
  }
}
