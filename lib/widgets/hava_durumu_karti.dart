import 'package:material_ui/material_ui.dart';

import '../config/api_config.dart';
import '../models/hava_durumu/hava_durumu.dart';
import '../screens/hava_durumu/hava_durumu_ekrani.dart';
import '../services/hava_durumu/hava_durumu_api_servisi.dart';
import '../services/tarla/tarla_api_servisi.dart';
import '../utils/renkler.dart';

class HavaDurumuKarti extends StatefulWidget {
  const HavaDurumuKarti({super.key});
  @override
  State<HavaDurumuKarti> createState() => _KartState();
}

class _KartState extends State<HavaDurumuKarti> {
  final api = HavaDurumuApiServisi();
  HavaDurumu? veri;
  int? tarlaId;
  bool bekle = true;
  String? hata;
  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    setState(() {
      bekle = true;
      hata = null;
    });
    try {
      final eski = veri;
      if (eski == null) {
        final liste = await TarlaApiServisi(baseUrl: ApiConfig.temelAdres)
            .tarlalariGetir();
        if (!mounted) return;
        tarlaId = liste.where((t) => t.aktif).firstOrNull?.tarlaId;
      }
      final id = tarlaId;
      final sonuc = id != null
          ? await api.tarlaHavaDurumuGetir(id)
          : eski == null
          ? null
          : await api.havaDurumuGetir(il: eski.il, ilce: eski.ilce);
      if (mounted) setState(() => veri = sonuc);
    } catch (e) {
      if (mounted) {
        setState(() {
          hata = e.toString();
          veri = null;
          tarlaId = null;
        });
      }
    } finally {
      if (mounted) setState(() => bekle = false);
    }
  }

  void ac() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HavaDurumuEkrani(
          ilkVeri: veri,
          tarlaId: tarlaId,
          secildi: (sonuc, id) {
            if (mounted) {
              setState(() {
                veri = sonuc;
                tarlaId = id;
                hata = null;
              });
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final v = veri;
    final u = v?.uyarilar.firstOrNull;
    const yesil = UygulamaRenkleri.anaRenk;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: bekle ? null : ac,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Hava Durumu',
                      style: TextStyle(
                        color: yesil,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Yenile',
                    onPressed: bekle ? null : yukle,
                    icon: const Icon(Icons.refresh, color: yesil),
                  ),
                ],
              ),
              if (bekle)
                const LinearProgressIndicator()
              else if (v == null)
                Text(
                  hata ?? 'Tahmini görmek için il ve ilçe seçin.',
                  style: TextStyle(
                    color: hata == null ? yesil : Colors.red.shade800,
                  ),
                )
              else ...[
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      [v.il, v.ilce]
                          .whereType<String>()
                          .where((x) => x.isNotEmpty)
                          .join(' / '),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      v.anlik.sicaklik == null ? '—' : '${v.anlik.sicaklik} °C',
                      style: const TextStyle(
                        fontSize: 28,
                        color: yesil,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 18,
                  children: [
                    Text(
                      'Nem  ${v.anlik.nem == null ? "—" : "%${v.anlik.nem}"}',
                    ),
                    Text('Rüzgâr  ${v.anlik.ruzgarHizi ?? "—"} km/sa'),
                  ],
                ),
                const SizedBox(height: 12),
                if (u == null)
                  const Text('Tahminde uyarı eşiği aşılmadı.')
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: u.seviye == 'YUKSEK'
                          ? const Color(0xffffebe5)
                          : const Color(0xfffff3d9),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${u.tarih.day}.${u.tarih.month} · ${u.baslik}\n${u.mesaj}',
                      style: const TextStyle(color: Color(0xff78391e)),
                    ),
                  ),
              ],
              if (!bekle)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          v == null
                              ? 'Konum seç'
                              : '7 günlük tahmin ve uyarılar (${v.uyarilar.length})',
                          style: const TextStyle(
                            color: yesil,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: yesil),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
