import 'package:material_ui/material_ui.dart';

import '../../models/gelir_gider/kayit.dart';
import '../../models/tarla/tarla.dart';
import '../../services/gelir_gider/gelir_gider_api_servisi.dart';
import '../../services/tarla/tarla_api_servisi.dart';
import '../../config/api_config.dart';
import '../../utils/renkler.dart';
part 'islem_formu.dart';

const yesil = UygulamaRenkleri.anaRenk;
const kiremit = Color(0xffad462d);

class GelirGiderEkrani extends StatefulWidget {
  const GelirGiderEkrani({super.key});
  @override
  State<GelirGiderEkrani> createState() => _Ekran();
}

class _Ekran extends State<GelirGiderEkrani> {
  final api = GelirGiderApiServisi();
  int yil = DateTime.now().year, ay = DateTime.now().month, tarla = 0;
  bool bekle = false, gelirGrafik = false;
  String? hata;
  Rapor? rapor;
  List<Tarla>? alanlar;
  @override
  void initState() {
    super.initState();
    yukle();
  }

  Future<void> yukle() async {
    if (bekle) return;
    setState(() {
      bekle = true;
      hata = null;
      rapor = null;
    });
    try {
      alanlar ??= await TarlaApiServisi(baseUrl: ApiConfig.temelAdres)
          .tarlalariGetir();
      final sonuc = await api.getir(yil, ay, tarla);
      if (!mounted) return;
      rapor = sonuc;
      if (sonuc.gider == '0.00') gelirGrafik = true;
      if (sonuc.gelir == '0.00') gelirGrafik = false;
    } catch (e) {
      hata = e.toString();
    } finally {
      if (mounted) setState(() => bekle = false);
    }
  }

  Future<void> form([Kayit? eski]) async {
    final sonuc = await Navigator.push<(DateTime, int)>(
      context,
      MaterialPageRoute(builder: (_) => _Form(api, alanlar!, tarla, eski)),
    );
    if (!mounted || sonuc == null) return;
    yil = sonuc.$1.year;
    if (ay != 0) ay = sonuc.$1.month;
    if (tarla != 0 && tarla != sonuc.$2) tarla = 0;
    await yukle();
  }

  Future<void> sil(Kayit k) async {
    final tamam = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('İşlem silinsin mi?'),
        content: Text('${gun(k.zaman)} · ${adlar[k.kategori]}\n${tl(k.tutar)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil', style: TextStyle(color: kiremit)),
          ),
        ],
      ),
    );
    if (tamam != true || !mounted) return;
    setState(() => bekle = true);
    try {
      await api.sil(k.id);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
    if (!mounted) return;
    bekle = false;
    await yukle();
  }

  Widget kart(Widget child, {Color renk = Colors.white}) => Container(
    padding: const EdgeInsets.all(16),
    margin: const EdgeInsets.only(bottom: 14),
    decoration: BoxDecoration(
      color: renk,
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );
  Widget miktar(String ad, String deger, Color renk) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(ad, style: TextStyle(color: renk)),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          tl(deger),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            color: renk,
          ),
        ),
      ),
    ],
  );
  Widget ozet(Rapor r) => kart(
    Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Net bakiye  ·  ${ay == 0 ? yil : "${aylar[ay]} $yil"}',
          style: const TextStyle(color: Colors.white),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            tl(r.net),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const Divider(height: 26, color: Colors.white38),
        Row(
          children: [
            Expanded(
              child: miktar('↗ Gelir', r.gelir, const Color(0xffd3f4b5)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: miktar('↘ Gider', r.gider, const Color(0xffffd6bf)),
            ),
          ],
        ),
      ],
    ),
    renk: yesil,
  );
  Widget grafik(Rapor r) {
    final renk = gelirGrafik ? yesil : kiremit;
    final toplam = double.parse(gelirGrafik ? r.gelir : r.gider);
    final kalemler =
        r.dagilim.entries
            .where(
              (e) => (gelirGrafik ? gelirler : giderler).containsKey(e.key),
            )
            .toList()
          ..sort(
            (a, b) => double.parse(b.value).compareTo(double.parse(a.value)),
          );
    return kart(
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Kategori dağılımı',
            style: TextStyle(
              color: yesil,
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: true, label: Text('Gelir')),
              ButtonSegment(value: false, label: Text('Gider')),
            ],
            selected: {gelirGrafik},
            onSelectionChanged: (s) => setState(() => gelirGrafik = s.first),
          ),
          if (kalemler.isEmpty) const Text('Bu işlem türünde kayıt yok.'),
          for (final k in kalemler) ...[
            const SizedBox(height: 14),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                Text(adlar[k.key]!),
                Text(
                  tl(k.value),
                  style: TextStyle(color: renk, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 5),
            LinearProgressIndicator(
              value: toplam == 0 ? 0 : double.parse(k.value) / toplam,
              minHeight: 8,
              color: renk,
              backgroundColor: const Color(0xffeef1ea),
              borderRadius: BorderRadius.circular(6),
            ),
          ],
        ],
      ),
    );
  }

  Widget satir(Kayit k) => Card(
    elevation: 0,
    color: Colors.white,
    child: ListTile(
      onTap: () => form(k),
      title: Text(
        adlar[k.kategori]!,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${k.gelir ? "+" : "−"}${tl(k.tutar)}',
            style: TextStyle(
              color: k.gelir ? yesil : kiremit,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text([gun(k.zaman), ?k.tarla].join(' · ')),
          if (k.aciklama != null)
            Text(k.aciklama!, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
      trailing: IconButton(
        tooltip: 'Sil',
        onPressed: () => sil(k),
        icon: const Icon(Icons.delete_outline),
      ),
    ),
  );
  Widget filtre() => kart(
    Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Önceki yıl',
              onPressed: yil <= 1
                  ? null
                  : () {
                      yil--;
                      yukle();
                    },
              icon: const Icon(Icons.chevron_left),
            ),
            Text(
              '$yil',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            IconButton(
              tooltip: 'Sonraki yıl',
              onPressed: yil >= 9999
                  ? null
                  : () {
                      yil++;
                      yukle();
                    },
              icon: const Icon(Icons.chevron_right),
            ),
            Expanded(
              child: DropdownButton<int>(
                value: ay,
                isExpanded: true,
                items: [
                  for (int i = 0; i < aylar.length; i++)
                    DropdownMenuItem(value: i, child: Text(aylar[i])),
                ],
                onChanged: (v) {
                  ay = v!;
                  yukle();
                },
              ),
            ),
          ],
        ),
        DropdownButton<int>(
          value: tarla,
          isExpanded: true,
          items: [
            const DropdownMenuItem(
              value: 0,
              child: Text('Tüm tarlalar ve genel işlemler'),
            ),
            for (final t in alanlar ?? <Tarla>[])
              DropdownMenuItem(
                value: t.tarlaId,
                child: Text(t.tarlaAdi, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) {
            tarla = v!;
            yukle();
          },
        ),
      ],
    ),
  );
  @override
  Widget build(BuildContext context) {
    final r = rapor;
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      appBar: AppBar(
        title: const Text('Gelir ve Gider'),
        actions: [
          IconButton(
            tooltip: 'Yenile',
            onPressed: bekle
                ? null
                : () {
                    yukle();
                  },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: r == null || bekle
          ? null
          : FloatingActionButton.extended(
              backgroundColor: yesil,
              foregroundColor: Colors.white,
              onPressed: () => form(),
              icon: const Icon(Icons.add),
              label: const Text('İşlem ekle'),
            ),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: bekle,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
            children: [
              filtre(),
              if (bekle)
                const LinearProgressIndicator()
              else if (hata != null) ...[
                Text(hata!),
                TextButton(onPressed: yukle, child: const Text('Tekrar dene')),
              ] else if (r != null) ...[
                ozet(r),
                if (r.kayitlar.isNotEmpty) grafik(r),
                Text(
                  'İşlemler (${r.kayitlar.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                    color: yesil,
                  ),
                ),
                if (r.kayitlar.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text(
                      'Bu seçimde kayıt yok. İşlem ekle ile başlayın.',
                    ),
                  ),
                ...r.kayitlar.map(satir),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
