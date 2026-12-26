import 'package:material_ui/material_ui.dart';

import '../../models/sulama/plan.dart';
import '../../models/tarla/tarla.dart';
import '../../services/sulama/sulama_api_servisi.dart';
import '../../services/tarla/tarla_api_servisi.dart';
import '../../config/api_config.dart';
import '../../utils/renkler.dart';

// FAO 56, Table 22 https://www.fao.org/4/x0490e/x0490e0e.htm
const sulamaOranlari = <String, double>{
  'apple': 0.50,
  'apricot': 0.50,
  'peach': 0.50,
  'pear': 0.50,
  'cherry': 0.50,
  'cotton': 0.65,
  'coffee': 0.40,
  'orange': 0.50,
  'lentil': 0.50,
  'mungbean': 0.45,
  'kidneybeans': 0.45,
  'chickpea': 0.50,
};

class SulamaEkrani extends StatefulWidget {
  const SulamaEkrani({super.key});
  @override
  State<SulamaEkrani> createState() => _SulamaState();
}

class _SulamaState extends State<SulamaEkrani> {
  final api = SulamaApiServisi();
  final tApi = TarlaApiServisi(baseUrl: ApiConfig.temelAdres);
  final form = GlobalKey<FormState>();
  final kutular = List.generate(5, (_) => TextEditingController());
  List<Tarla> tarlalar = [];
  List<Plan> planlar = [];
  Tarla? tarla;
  Plan? sonuc;
  bool bekle = false, gecmis = false;
  String? hata;
  static const yesil = UygulamaRenkleri.anaRenk;
  static const mavi = Color(0xff215e79);
  static const etiket = [
    'Toprak nemi',
    'Tarla kapasitesi',
    'Solma noktası',
    'Etkin kök derinliği',
    'İzinli tüketim oranı',
  ];
  static const bilgi = [
    'Kök bölgesinin ortalama hacimsel nemi. Hava nemini kullanmayın.',
    'Toprağın drenaj sonrası tuttuğu hacimsel su yüzdesi.',
    'Bitkinin kalıcı olarak solduğu hacimsel su yüzdesi.',
    'Mevcut gelişim dönemindeki etkin derinlik.',
    'Mahsule ait p katsayısı. Örneğin %50 için 0,50 girin.',
  ];

  @override
  void initState() {
    super.initState();
    yenile();
  }

  @override
  void dispose() {
    for (final k in kutular) {
      k.dispose();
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
      hata = e.toString();
    } finally {
      if (mounted) setState(() => bekle = false);
    }
  }

  void sec(Tarla? t) {
    tarla = t;
    sonuc = null;
    hata = null;
    form.currentState?.reset();
    for (final c in kutular) {
      c.clear();
    }
    final oran = sulamaOranlari[t?.mahsulKodu];
    if (oran != null) {
      kutular[4].text = oran.toStringAsFixed(2).replaceAll('.', ',');
    }
  }

  Future<void> yenile() => calis(() async {
    if (gecmis) {
      planlar = await api.liste();
      return;
    }
    final tum = await tApi.tarlalariGetir();
    if (!mounted) return;
    tarlalar = tum.where((t) => t.aktif && t.mahsulId != null).toList();
    sec(tarlalar.firstOrNull);
  });
  void hesapla() {
    FocusScope.of(context).unfocus();
    if (!form.currentState!.validate()) return;
    final veri = <String, dynamic>{
      'tarla_id': tarla!.tarlaId,
      for (int i = 0; i < 5; i++) alanlar[i]: oku(kutular[i].text),
    };
    calis(() async {
      sonuc = await api.olustur(veri);
    });
  }

  Future<void> degistir(Plan p, bool tamam) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tamam ? 'Sulama tamamlandı mı?' : 'Plan iptal edilsin mi?'),
        content: Text('${p.konum}\n${p.tarih} · ${p.litre} L'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Onayla'),
          ),
        ],
      ),
    );
    if (!mounted || onay != true) return;
    await calis(() async {
      await api.durum(p.id!, tamam ? 'tamamlandi' : 'iptal_edildi');
      planlar = await api.liste();
    });
  }

  Widget kart(List<Widget> items, {Color renk = Colors.white}) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: renk,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items,
    ),
  );
  Widget baslik(String s) => Text(
    s,
    style: const TextStyle(
      color: yesil,
      fontSize: 18,
      fontWeight: FontWeight.bold,
    ),
  );
  Widget kutu(int i) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: TextFormField(
      controller: kutular[i],
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: i == 4 ? TextInputAction.done : TextInputAction.next,
      decoration: InputDecoration(
        labelText: etiket[i],
        suffixText: i < 3
            ? '%'
            : i == 3
            ? 'cm'
            : '0–1',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        helperText: bilgi[i],
        helperMaxLines: 4,
      ),
      validator: (s) {
        final hata = kontrol(i, s ?? '');
        if (hata != null) return hata;
        if (i == 2 &&
            oku(kutular[1].text) != null &&
            oku(s!)! >= oku(kutular[1].text)!) {
          return 'Tarla kapasitesinden küçük olmalı.';
        }
        return null;
      },
    ),
  );
  Widget plan(Plan p) {
    final durum = const {
      'planlandi': 'Planlandı',
      'tamamlandi': 'Tamamlandı',
      'iptal_edildi': 'İptal edildi',
      'sicaklik_uyarisi': 'Düşük sıcaklık uyarısı',
      'gerekmiyor': 'Sulama gerekmiyor',
    }[p.durum];
    return kart([
      baslik(p.konum.isEmpty ? tarla!.tarlaAdi : p.konum),
      Text('${p.tarih} · $durum'),
      const SizedBox(height: 12),
      Text(
        '${p.litre} L',
        style: const TextStyle(
          fontSize: 28,
          color: mavi,
          fontWeight: FontWeight.bold,
        ),
      ),
      Text(
        p.durum == 'sicaklik_uyarisi'
            ? 'Hesaplanan su açığı • Plan oluşturulmadı'
            : 'Tahmini net su ihtiyacı',
      ),
      const Divider(height: 24),
      Wrap(
        spacing: 14,
        runSpacing: 6,
        children: [
          Text('Nem %${p.nem}'),
          Text('${p.isi} °C'),
          Text('Yağış ${p.yagis} mm'),
        ],
      ),
      const SizedBox(height: 10),
      Text(p.metin),
      if (gecmis && p.durum == 'planlandi')
        Wrap(
          alignment: WrapAlignment.end,
          children: [
            TextButton(
              onPressed: () => degistir(p, false),
              child: const Text('İptal et'),
            ),
            FilledButton(
              onPressed: () => degistir(p, true),
              child: const Text('Tamamla'),
            ),
          ],
        ),
    ], renk: const Color(0xffe2f2f5));
  }

  @override
  Widget build(BuildContext context) {
    final t = tarla;
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      appBar: AppBar(
        title: const Text('Akıllı Sulama'),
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
            key: ValueKey((gecmis, sonuc != null)),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: false, label: Text('Hesapla')),
                  ButtonSegment(value: true, label: Text('Plan geçmişi')),
                ],
                selected: {gecmis},
                onSelectionChanged: (s) {
                  setState(() {
                    gecmis = s.first;
                    sonuc = null;
                    planlar = [];
                  });
                  yenile();
                },
              ),
              if (bekle) const LinearProgressIndicator(),
              if (hata != null)
                kart([
                  Text(hata!, style: const TextStyle(color: Colors.red)),
                  TextButton(onPressed: yenile, child: const Text('Yenile')),
                ]),
              if (gecmis) ...[
                if (planlar.isEmpty && !bekle && hata == null)
                  kart([const Text('Henüz sulama planı yok.')]),
                ...planlar.map(plan),
              ] else if (sonuc != null) ...[
                plan(sonuc!),
                const SizedBox(height: 12),
                Text(
                  sonuc!.id == null
                      ? 'Yeni plan oluşturulmadı.'
                      : 'Plan geçmişine kaydedildi.',
                ),
                OutlinedButton(
                  onPressed: () => setState(() => sonuc = null),
                  child: const Text('Ölçümlere dön'),
                ),
              ] else if (t == null) ...[
                if (!bekle && hata == null)
                  kart([
                    baslik('Mahsul seçimi gerekli'),
                    const Text(
                      'Tarlalarım ekranında aktif bir tarlaya mahsul ekleyin.',
                    ),
                  ]),
              ] else ...[
                kart([
                  DropdownButton<int>(
                    value: t.tarlaId,
                    isExpanded: true,
                    items: [
                      for (final a in tarlalar)
                        DropdownMenuItem(
                          value: a.tarlaId,
                          child: Text(
                            a.tarlaAdi,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (id) => setState(
                      () => sec(tarlalar.firstWhere((x) => x.tarlaId == id)),
                    ),
                  ),
                  baslik('${t.mahsulAdi ?? "Mahsul"} · ${t.alanDekar} dekar'),
                  Text([t.il, ?t.ilce].join(' / ')),
                ]),
                Form(
                  key: form,
                  child: kart([
                    baslik('Toprak ve bitki ölçümleri'),
                    const SizedBox(height: 6),
                    const Text(
                      'Toprak analizi ve mahsul bilgilerinizi kullanın. Sıcaklık ve yağış otomatik alınır.',
                    ),
                    const SizedBox(height: 12),
                    if (sulamaOranlari.containsKey(t.mahsulKodu))
                      Text(
                        'FAO 56 • Tablo 22 — ${t.mahsulAdi} için başlangıç oranı %${(100 * sulamaOranlari[t.mahsulKodu]!).round()}. Günlük bitki su tüketimi yaklaşık 5 mm varsayılır. Yerel ölçümünüze göre değiştirebilirsiniz.',
                      )
                    else
                      const Text(
                        'Bu mahsule otomatik oran atanmadı. Yerel olarak doğrulanmış tüketim oranını girin.',
                      ),
                    for (int i = 0; i < 5; i++) kutu(i),
                    const SizedBox(height: 16),
                    const Text(
                      'Sulama eşiğine ulaşıldığında bugüne plan kaydedilir. Anlık sıcaklık 3 °C veya altındaysa ya da günün en düşük tahmini 0 °C veya altındaysa yalnızca hesap gösterilir. Tahmin, sulama sistemi kayıplarını içermez.',
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: hesapla,
                      icon: const Icon(Icons.water_drop_outlined),
                      label: const Text('Hesapla ve planla'),
                    ),
                  ]),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
