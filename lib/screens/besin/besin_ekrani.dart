import 'package:material_ui/material_ui.dart';

import '../../config/api_config.dart';
import '../../models/besin/besin.dart';
import '../../models/tarla/tarla.dart';
import '../../services/besin/besin_api_servisi.dart';
import '../../services/tarla/tarla_api_servisi.dart';
import '../../utils/renkler.dart';

const _yesil = UygulamaRenkleri.anaRenk;
const _renk = {
  'dusuk': Color(0xffaa422c),
  'yeterli': _yesil,
  'yuksek': Color(0xff875108),
};
Widget _kart(List<Widget> items) => Container(
  margin: const EdgeInsets.only(top: 14),
  padding: const EdgeInsets.all(16),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(20),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: items,
  ),
);
Widget _baslik(String s) => Text(
  s,
  style: const TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 18,
    color: _yesil,
  ),
);
Widget _rozet(Besin b, int i) {
  final kod = b.durum[i], renk = _renk[kod] ?? Colors.black;
  return Container(
    decoration: BoxDecoration(
      color: renk.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(12),
    ),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    child: Text(
      '${simgeler[i]} · ${etiket[kod] ?? kod}',
      style: TextStyle(color: renk, fontWeight: FontWeight.w600, fontSize: 13),
    ),
  );
}

class BesinEkrani extends StatefulWidget {
  const BesinEkrani({super.key});
  @override
  State<BesinEkrani> createState() => _Ekran();
}

class _Ekran extends State<BesinEkrani> {
  final api = BesinApiServisi();
  final tApi = TarlaApiServisi(baseUrl: ApiConfig.temelAdres);
  final form = GlobalKey<FormState>();
  final kutular = List.generate(3, (_) => TextEditingController());
  List<Tarla> tarlalar = [];
  List<Besin> liste = [];
  Tarla? tarla;
  int filtre = 0;
  bool bekle = false, gecmis = false;
  String? hata;
  @override
  void initState() {
    super.initState();
    yenile();
  }

  @override
  void dispose() {
    for (final c in kutular) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> calis(Future<void> Function() fn) async {
    if (bekle) return;
    setState(() {
      bekle = true;
      hata = null;
    });
    try {
      await fn();
    } catch (e) {
      if (mounted) setState(() => hata = e.toString());
    } finally {
      if (mounted) setState(() => bekle = false);
    }
  }

  void temizle() {
    form.currentState?.reset();
    for (final c in kutular) {
      c.clear();
    }
  }

  Future<void> yenile() => calis(() async {
    final tum = await tApi.tarlalariGetir();
    if (!mounted) return;
    final aktif = tum.where((t) => t.aktif).toList();
    final secim = aktif
        .where(
          (t) => t.tarlaId == tarla?.tarlaId && t.mahsulId == tarla?.mahsulId,
        )
        .firstOrNull;
    if (secim == null) temizle();
    tarlalar = aktif;
    tarla = secim ?? aktif.where((t) => t.mahsulId != null).firstOrNull;
    if (!aktif.any((t) => t.tarlaId == filtre)) filtre = 0;
    if (gecmis) liste = await api.gecmis(filtre);
  });
  void sonuc(Besin b) {
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => _Sonuc(b)));
  }

  void kaydet() {
    FocusScope.of(context).unfocus();
    if (!form.currentState!.validate()) return;
    final t = tarla!;
    final veri = <String, dynamic>{
      'tarla_id': t.tarlaId,
      'mahsul_id': t.mahsulId,
      for (int i = 0; i < 3; i++) anahtarlar[i]: olcum(kutular[i].text, i),
    };
    calis(() async {
      final b = await api.kaydet(veri);
      if (!mounted) return;
      temizle();
      sonuc(b);
    });
  }

  Widget secici() => DropdownButton<int>(
    isExpanded: true,
    value: gecmis ? filtre : tarla?.tarlaId,
    items: [
      if (gecmis) const DropdownMenuItem(value: 0, child: Text('Tüm tarlalar')),
      for (final t in tarlalar)
        if (gecmis || t.mahsulId != null)
          DropdownMenuItem(
            value: t.tarlaId,
            child: Text(t.tarlaAdi, overflow: TextOverflow.ellipsis),
          ),
    ],
    onChanged: (v) {
      if (v == null) return;
      if (gecmis) {
        setState(() {
          filtre = v;
          liste = [];
        });
        calis(() async {
          liste = await api.gecmis(v);
        });
      } else {
        temizle();
        setState(() {
          tarla = tarlalar.firstWhere((t) => t.tarlaId == v);
          hata = null;
        });
      }
    },
  );
  Widget alan(int i) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: TextFormField(
      controller: kutular[i],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: i == 2 ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(
        labelText: adlar[i],
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixIcon: Center(widthFactor: 1, child: _baslik(simgeler[i])),
        suffixText: birimler[i],
        helperText: 'Genel referans  ${araliklar[i]} ${birimler[i]}',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
      validator: (s) => olcum(s ?? '', i) == null
          ? (i == 0
                ? '0 ile 100 arasında bir yüzde girin.'
                : '0 ile 1000000 arasında değer girin.')
          : null,
    ),
  );
  Widget giris(Tarla t) => Column(
    children: [
      _kart([
        secici(),
        _baslik('${t.mahsulAdi ?? "Mahsul"} · ${yerel(t.alanDekar)} dekar'),
        Text([t.il, ?t.ilce].join(' / ')),
      ]),
      Form(
        key: form,
        child: _kart([
          _baslik('Laboratuvar sonuçları'),
          const SizedBox(height: 8),
          const Text(
            'Rapordaki yöntem ve birimler aşağıdakilerle aynı olmalı. Mahsul tahmini ekranındaki sayıları doğrudan kullanmayın.',
          ),
          for (int i = 0; i < 3; i++) alan(i),
          const SizedBox(height: 14),
          Text(
            const {
                  'apple',
                  'apricot',
                  'peach',
                  'cherry',
                  'pear',
                }.contains(t.mahsulKodu)
                ? 'Genel sonuca ek olarak meyve bahçeleri için Olsen P ve amonyum asetat K karşılaştırması gösterilir.'
                : 'Bu mahsulde yalnızca genel toprak referansı mevcut. Gübre dozu hesaplanmaz.',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: kaydet,
            icon: const Icon(Icons.eco_outlined),
            label: const Text('Değerlendir ve kaydet'),
          ),
        ]),
      ),
    ],
  );
  Widget kayit(Besin b) => _kart([
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: _baslik(b.tarla),
      subtitle: Text('${b.mahsul} · ${b.tarih}'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => calis(() async {
        sonuc(await api.detay(b.id));
      }),
    ),
    Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [for (int i = 0; i < 3; i++) _rozet(b, i)],
    ),
  ]);
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UygulamaRenkleri.arkaPlan,
    appBar: AppBar(
      title: const Text('Toprak Besinleri'),
      actions: [
        IconButton(
          tooltip: 'Yenile',
          onPressed: bekle ? null : yenile,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: SafeArea(
      child: AbsorbPointer(
        absorbing: bekle,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Değerlendir')),
                ButtonSegment(value: true, label: Text('Geçmiş')),
              ],
              selected: {gecmis},
              onSelectionChanged: (s) {
                setState(() {
                  gecmis = s.first;
                  liste = [];
                });
                yenile();
              },
            ),
            if (bekle) const LinearProgressIndicator(),
            if (hata != null)
              _kart([
                Text(hata!, style: const TextStyle(color: Colors.red)),
                TextButton(onPressed: yenile, child: const Text('Yenile')),
              ]),
            if (gecmis) ...[
              _kart([secici()]),
              if (liste.isEmpty && !bekle && hata == null)
                _kart([const Text('Bu seçimde değerlendirme yok.')]),
              ...liste.map(kayit),
            ] else if (tarla != null)
              giris(tarla!)
            else if (!bekle && hata == null)
              _kart([
                const Text(
                  'Tarlalarım ekranında aktif bir tarlaya mahsul ekleyin.',
                ),
              ]),
          ],
        ),
      ),
    ),
  );
}

class _Sonuc extends StatelessWidget {
  final Besin b;
  const _Sonuc(this.b);
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UygulamaRenkleri.arkaPlan,
    appBar: AppBar(title: const Text('Besin değerlendirmesi')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
        children: [
          _kart([
            _baslik('${b.tarla} · ${b.mahsul}'),
            Text('Kayıt tarihi  ${b.tarih}'),
          ]),
          for (int i = 0; i < 3; i++)
            _kart([
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: 6,
                children: [_baslik(adlar[i]), _rozet(b, i)],
              ),
              const SizedBox(height: 8),
              Text(
                '${yerel(b.deger[i])} ${birimler[i]}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  for (final kod in etiket.keys)
                    Expanded(
                      child: Container(
                        height: 7,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: b.durum[i] == kod
                              ? _renk[kod]
                              : const Color(0xffe8ece5),
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text('Genel referans  ${araliklar[i]} ${birimler[i]}'),
            ]),
          _kart([
            _baslik('Genel değerlendirme'),
            const SizedBox(height: 8),
            Text(b.metin.split('\n\nMahsul karşılaştırması\n').first),
            if (b.metin.contains('\n\nMahsul karşılaştırması\n')) ...[
              const Divider(height: 28),
              _baslik('Mahsul karşılaştırması'),
              const SizedBox(height: 8),
              Text(b.metin.split('\n\nMahsul karşılaştırması\n').last),
            ],
          ]),
        ],
      ),
    ),
  );
}
