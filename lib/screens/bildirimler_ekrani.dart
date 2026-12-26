import 'package:material_ui/material_ui.dart';

import '../config/api_config.dart';
import '../services/bolge_api.dart';
import '../services/danismanlik/danismanlik_api_servisi.dart';
import 'danismanlik/danismanlik_ekrani.dart';
import '../models/takvim/etkinlik.dart';
import '../models/sulama/plan.dart';
import '../services/profil/profil_api_servisi.dart';
import '../services/takvim/takvim_api_servisi.dart';
import '../services/sulama/sulama_api_servisi.dart';
import '../utils/renkler.dart';
import 'profil/bildirim_ayarlari_ekrani.dart';
import 'sulama/sulama_ekrani.dart';

class BildirimlerEkrani extends StatefulWidget {
  final VoidCallback? takvimAc;
  final bool muhendis;
  const BildirimlerEkrani({super.key, this.takvimAc, this.muhendis = false});
  @override
  State<BildirimlerEkrani> createState() => _BildirimlerState();
}

class _BildirimlerState extends State<BildirimlerEkrani> {
  final bolge = BolgeApi();
  List<Uyari> uyarilar = [];
  Future<void> uyariAc(Uyari u) async {
    if (aciliyor) return;
    aciliyor = true;
    try {
      if (!u.okundu) await bolge.oku(u);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          scrollable: true,
          title: Text(u.baslik),
          content: Text('${u.ozet}\n\n${u.mesaj}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Kapat'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      aciliyor = false;
      if (mounted) await yukle();
    }
  }

  final api = DanismanlikApiServisi();
  List<Map<String, dynamic>> haberler = [];
  bool aciliyor = false;
  Future<void> goster(Map<String, dynamic> h) async {
    if (aciliyor) return;
    aciliyor = true;
    try {
      if (h['okundu'] != true) await api.oku(h['bildirim_id']);
      if (mounted) await ac(DanismanlikEkrani(muhendis: widget.muhendis));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bildirim açılamadı. Listeyi yenileyin.'),
          ),
        );
      }
    } finally {
      aciliyor = false;
    }
  }

  final profil = ProfilApiServisi(baseUrl: ApiConfig.temelAdres);
  bool bekle = false, izin = false;
  final sorunlar = <String>[];
  List<Etkinlik> isler = [];
  List<Plan> planlar = [];
  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    if (bekle) return;
    setState(() {
      bekle = true;
      sorunlar.clear();
      haberler = [];
      uyarilar = [];
      isler = [];
      planlar = [];
      izin = false;
    });
    try {
      izin = (await profil.profilGetir()).bildirimIzni;
      if (!izin || !mounted) return;
      try {
        haberler = await api.bildirimler();
      } catch (_) {
        sorunlar.add('Danışmanlık bildirimleri alınamadı.');
      }
      if (widget.muhendis || !mounted) return;
      final simdi = DateTime.now().toUtc().add(const Duration(hours: 3));
      await Future.wait([
        () async {
          try {
            uyarilar = await bolge.liste();
          } catch (_) {
            sorunlar.add('Tarımsal uyarılar alınamadı.');
          }
        }(),
        () async {
          try {
            isler = (await TakvimApiServisi().getir(simdi))
                .where((e) => !e.bitti)
                .toList();
          } catch (_) {
            sorunlar.add('Takvim görevleri alınamadı.');
          }
        }(),
        () async {
          try {
            planlar = (await SulamaApiServisi().liste())
                .where((p) => p.durum == 'planlandi')
                .toList();
          } catch (_) {
            sorunlar.add('Sulama planları alınamadı.');
          }
        }(),
      ]);
    } catch (_) {
      sorunlar.add('Bildirim tercihi alınamadı.');
    } finally {
      if (mounted) setState(() => bekle = false);
    }
  }

  Future<void> ac(Widget sayfa) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => sayfa));
    if (mounted) await yukle();
  }

  void ayarlar() {
    ac(BildirimAyarlariEkrani(apiServisi: profil));
  }

  Widget baslik(String s) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Text(
      s,
      style: const TextStyle(
        fontSize: 18,
        color: UygulamaRenkleri.anaRenk,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
  Widget satir(
    IconData icon,
    String ad,
    String bilgi,
    VoidCallback tikla, {
    bool gec = false,
  }) => Card(
    color: Colors.white,
    elevation: 0,
    child: ListTile(
      leading: Icon(
        icon,
        color: gec ? Colors.red.shade800 : UygulamaRenkleri.anaRenk,
      ),
      title: Text(ad),
      subtitle: Text(bilgi),
      trailing: const Icon(Icons.chevron_right),
      onTap: tikla,
    ),
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UygulamaRenkleri.arkaPlan,
    appBar: AppBar(
      title: const Text('Bildirimler'),
      actions: [
        IconButton(
          tooltip: 'Bildirim ayarları',
          onPressed: bekle ? null : ayarlar,
          icon: const Icon(Icons.settings_outlined),
        ),
      ],
    ),
    body: SafeArea(
      child: RefreshIndicator(
        onRefresh: yukle,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            if (bekle)
              const LinearProgressIndicator()
            else ...[
              if (sorunlar.isNotEmpty) ...[
                Text(sorunlar.join('\n')),
                TextButton(onPressed: yukle, child: const Text('Tekrar dene')),
              ],
              if (!izin && sorunlar.isEmpty) ...[
                baslik('Bildirimler kapalı'),
                const Text(
                  'Bildirimleri görmek için ayarlardan bildirim iznini açın.',
                ),
                FilledButton(
                  onPressed: ayarlar,
                  child: const Text('Bildirim ayarları'),
                ),
              ],
              if (izin &&
                  sorunlar.isEmpty &&
                  uyarilar.isEmpty &&
                  haberler.isEmpty &&
                  isler.isEmpty &&
                  planlar.isEmpty) ...[
                baslik('Bekleyen bildirim yok'),
                const Text('Gösterilecek bildirim bulunmuyor.'),
              ],
              if (uyarilar.isNotEmpty) baslik('Tarımsal uyarılar'),
              for (final u in uyarilar)
                satir(
                  Icons.warning_amber_rounded,
                  u.baslik,
                  [if (!u.okundu) 'Yeni', u.ozet].join(' · '),
                  () => uyariAc(u),
                  gec: u.seviye == 'yuksek',
                ),
              if (haberler.isNotEmpty) baslik('Danışmanlık'),
              for (final h in haberler)
                satir(
                  h['okundu'] == true
                      ? Icons.drafts_outlined
                      : Icons.mark_email_unread,
                  h['baslik'],
                  [
                    if (h['okundu'] != true) 'Yeni',
                    h['mesaj'],
                    tarih(DateTime.parse(h['olusturma_tarihi'])),
                  ].join(' · '),
                  () => goster(h),
                ),
              if (isler.isNotEmpty) baslik('Bu ayın açık görevleri'),
              for (final e in isler)
                satir(
                  e.gecikti ? Icons.schedule : Icons.event_outlined,
                  e.baslik,
                  [
                    if (e.gecikti) 'Gecikti',
                    ?e.tarla,
                    tarih(e.ilk),
                  ].join(' · '),
                  () {
                    Navigator.pop(context);
                    widget.takvimAc?.call();
                  },
                  gec: e.gecikti,
                ),
              if (planlar.isNotEmpty) baslik('Bekleyen sulama planları'),
              for (final p in planlar)
                satir(
                  Icons.water_drop_outlined,
                  p.konum,
                  '${p.tarih} · ${p.litre} L · Plan geçmişi',
                  () => ac(const SulamaEkrani()),
                ),
            ],
          ],
        ),
      ),
    ),
  );
}
