import 'package:material_ui/material_ui.dart';

import '../../config/api_config.dart';
import '../../models/analiz/analiz.dart';
import '../../models/danismanlik/talep.dart';
import '../../services/analiz/analiz_api_servisi.dart';
import '../../services/danismanlik/danismanlik_api_servisi.dart';
import '../../utils/renkler.dart';

const _yesil = UygulamaRenkleri.anaRenk;
Widget _baslik(String s) => Text(
  s,
  style: const TextStyle(
    color: _yesil,
    fontWeight: FontWeight.bold,
    fontSize: 18,
  ),
);
Widget _kart(List<Widget> widgets) => Container(
  padding: const EdgeInsets.all(16),
  margin: const EdgeInsets.only(bottom: 14),
  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(18),
  ),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: widgets,
  ),
);
Widget _etiket(Talep t) {
  final renk = switch (t.durum) {
    'bekliyor' => const Color(0xff885800),
    'reddedildi' => Colors.red.shade800,
    'iptal_edildi' => Colors.blueGrey,
    _ => _yesil,
  };
  return Align(
    alignment: Alignment.centerLeft,
    child: Container(
      decoration: BoxDecoration(
        color: renk.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Text(
        durumlar[t.durum] ?? t.durum,
        style: TextStyle(color: renk, fontWeight: FontWeight.w600),
      ),
    ),
  );
}

Widget _hata(Object e, VoidCallback tekrar) => _kart([
  Text(e.toString(), style: TextStyle(color: Colors.red.shade800)),
  TextButton(onPressed: tekrar, child: const Text('Tekrar dene')),
]);

class DanismanlikEkrani extends StatefulWidget {
  final bool muhendis;
  final String bolum;
  const DanismanlikEkrani({
    super.key,
    this.muhendis = false,
    this.bolum = 'talepler',
  });
  @override
  State<DanismanlikEkrani> createState() => _Liste();
}

class _Liste extends State<DanismanlikEkrani> {
  final api = DanismanlikApiServisi();
  late Future<List<Talep>> liste = api.liste();
  String filtre = 'hepsi';
  Future<void> yenile() async {
    setState(() {
      liste = api.liste();
    });
    try {
      await liste;
    } catch (_) {}
  }

  Future<void> ac(Widget sayfa) async {
    final kayit = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => sayfa),
    );
    if (!mounted) return;
    if (kayit == true) filtre = 'hepsi';
    await yenile();
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.muhendis;
    final b = widget.bolum;
    final ad = switch (b) {
      'analizler' => 'Paylaşılan analizler',
      'tavsiyeler' => 'Uzman tavsiyelerim',
      _ => m ? 'Danışmanlık talepleri' : 'Mühendise danış',
    };
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      appBar: AppBar(
        title: Text(ad),
        actions: [
          IconButton(
            onPressed: yenile,
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: m
          ? null
          : FloatingActionButton.extended(
              backgroundColor: _yesil,
              foregroundColor: Colors.white,
              onPressed: () => ac(_Yeni(api)),
              icon: const Icon(Icons.add),
              label: const Text('Yeni talep'),
            ),
      body: SafeArea(
        child: FutureBuilder<List<Talep>>(
          future: liste,
          builder: (ctx, s) {
            if (s.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (s.hasError) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [_hata(s.error!, yenile)],
              );
            }
            final veriler = s.data!
                .where(
                  (t) =>
                      t.goster(b) && (filtre == 'hepsi' || t.durum == filtre),
                )
                .toList();
            return RefreshIndicator(
              onRefresh: yenile,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                children: [
                  if (b == 'talepler')
                    _kart([
                      DropdownButton<String>(
                        isExpanded: true,
                        value: filtre,
                        items: [
                          const DropdownMenuItem(
                            value: 'hepsi',
                            child: Text('Tüm talepler'),
                          ),
                          for (final e in durumlar.entries)
                            DropdownMenuItem(
                              value: e.key,
                              child: Text(e.value),
                            ),
                        ],
                        onChanged: (v) => setState(() => filtre = v!),
                      ),
                    ]),
                  if (veriler.isEmpty)
                    _kart([
                      _baslik('Kayıt bulunamadı'),
                      const SizedBox(height: 8),
                      Text(
                        !m && filtre == 'hepsi'
                            ? 'Yeni talep ile bir ziraat mühendisine soru gönderebilirsiniz.'
                            : b == 'analizler'
                            ? 'Kabul ettiğiniz taleplere eklenen analizler burada görünür.'
                            : 'Bu seçimde gösterilecek kayıt yok.',
                      ),
                    ]),
                  for (final t in veriler)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(14),
                          title: _baslik(
                            b == 'tavsiyeler'
                                ? t.yanitBaslik ?? t.baslik
                                : t.baslik,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${m ? t.ciftci : t.muhendis} · ${t.tarih}'),
                              const SizedBox(height: 8),
                              _etiket(t),
                            ],
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => ac(_Detay(api, t.id, m)),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Yeni extends StatefulWidget {
  final DanismanlikApiServisi api;
  const _Yeni(this.api);
  @override
  State<_Yeni> createState() => _YeniState();
}

class _YeniState extends State<_Yeni> {
  final baslik = TextEditingController(), soru = TextEditingController();
  late Future<List<Muhendis>> uzmanlar = widget.api.muhendisler();
  final analizApi = AnalizApiServisi(baseUrl: ApiConfig.temelAdres);
  Future<List<AnalizOzeti>>? analizler;
  int? uzman, analiz;
  bool bekle = false;
  String? hata;
  @override
  void dispose() {
    baslik.dispose();
    soru.dispose();
    super.dispose();
  }

  Future<void> gonder() async {
    if (bekle) return;
    if (uzman == null ||
        baslik.text.trim().isEmpty ||
        soru.text.trim().isEmpty ||
        (analizler != null && analiz == null)) {
      setState(
        () => hata = 'Mühendis, başlık ve soru alanlarını doldurun. Paylaşım açıksa bir analiz seçin.',
      );
      return;
    }
    setState(() {
      bekle = true;
      hata = null;
    });
    try {
      await widget.api.olustur(
        uzman!,
        baslik.text.trim(),
        soru.text.trim(),
        analiz,
      );
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() {
          bekle = false;
          hata = e.toString();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !bekle,
    child: Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      appBar: AppBar(title: const Text('Yeni danışmanlık talebi')),
      body: SafeArea(
        child: AbsorbPointer(
          absorbing: bekle,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FutureBuilder<List<Muhendis>>(
                future: uzmanlar,
                builder: (ctx, s) {
                  if (s.hasError) {
                    return _hata(
                      s.error!,
                      () => setState(() {
                        uzmanlar = widget.api.muhendisler();
                      }),
                    );
                  }
                  if (!s.hasData) return const LinearProgressIndicator();
                  if (s.data!.isEmpty) {
                    return _kart([
                      _baslik('Onaylı mühendis yok'),
                      const Text(
                        'Aktif bir mühendis onaylandığında talep gönderebilirsiniz.',
                      ),
                      TextButton(
                        onPressed: () => setState(() {
                          uzmanlar = widget.api.muhendisler();
                        }),
                        child: const Text('Yenile'),
                      ),
                    ]);
                  }
                  return _kart([
                    _baslik('Ziraat mühendisi'),
                    DropdownButton<int>(
                      isExpanded: true,
                      hint: const Text('Mühendis seçin'),
                      value: uzman,
                      items: [
                        for (final m in s.data!)
                          DropdownMenuItem(
                            value: m.id,
                            child: Text(
                              '${m.ad} · ${m.uzmanlik}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => uzman = v),
                    ),
                    if (uzman != null)
                      Text(s.data!.firstWhere((m) => m.id == uzman).uzmanlik),
                  ]);
                },
              ),
              _kart([
                TextField(
                  controller: baslik,
                  maxLength: 150,
                  decoration: const InputDecoration(
                    labelText: 'Başlık',
                    hintText: 'Örn. Karpuzda yaprak sararması',
                  ),
                ),
                TextField(
                  controller: soru,
                  minLines: 4,
                  maxLines: 8,
                  decoration: const InputDecoration(
                    labelText: 'Sorunuz',
                    border: OutlineInputBorder(),
                  ),
                ),
              ]),
              _kart([
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Analiz paylaş'),
                  subtitle: const Text(
                    'İsteğe bağlı. Seçtiğiniz mühendis talebi kabul edince bu analizin ölçümlerini görebilir.',
                  ),
                  value: analizler != null,
                  onChanged: (v) => setState(() {
                    analiz = null;
                    analizler = v ? analizApi.analizleriGetir() : null;
                  }),
                ),
                if (analizler != null)
                  FutureBuilder<List<AnalizOzeti>>(
                    future: analizler,
                    builder: (ctx, s) {
                      if (s.hasError) {
                        return _hata(
                          s.error!,
                          () => setState(() {
                            analizler = analizApi.analizleriGetir();
                          }),
                        );
                      }
                      if (!s.hasData) return const LinearProgressIndicator();
                      if (s.data!.isEmpty) {
                        return const Text(
                          'Kayıt bulunamadı. Analiz paylaşımını kapatarak devam edebilirsiniz.',
                        );
                      }
                      return DropdownButton<int>(
                        isExpanded: true,
                        itemHeight: null,
                        hint: const Text('Analiz seçin'),
                        value: analiz,
                        items: [
                          for (final a in s.data!)
                            DropdownMenuItem(
                              value: a.analizId,
                              child: Text(
                                '${a.tarlaAdi ?? a.turAdi} · ${a.tarihMetni} · #${a.analizId}',
                              ),
                            ),
                        ],
                        onChanged: (v) => setState(() => analiz = v),
                      );
                    },
                  ),
              ]),
              if (hata != null)
                Text(hata!, style: TextStyle(color: Colors.red.shade800)),
              FilledButton.icon(
                onPressed: bekle ? null : gonder,
                icon: const Icon(Icons.send_outlined),
                label: Text(bekle ? 'Gönderiliyor…' : 'Talebi gönder'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Detay extends StatefulWidget {
  final DanismanlikApiServisi api;
  final int id;
  final bool muhendis;
  const _Detay(this.api, this.id, this.muhendis);
  @override
  State<_Detay> createState() => _DetayState();
}

class _DetayState extends State<_Detay> {
  late Future<Talep> veri = widget.api.detay(widget.id);
  Future<Map<String, dynamic>>? olcumler;
  final baslik = TextEditingController(), metin = TextEditingController();
  bool bekle = false, ret = false;
  String? hata;
  @override
  void dispose() {
    baslik.dispose();
    metin.dispose();
    super.dispose();
  }

  void yenile() => setState(() {
    veri = widget.api.detay(widget.id);
    olcumler = null;
    hata = null;
    ret = false;
  });
  Future<void> islem(String ad, Future<void> Function() gonder) async {
    if (bekle) return;
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ad),
        content: const Text('Bu işlemi onaylıyor musunuz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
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
    setState(() {
      bekle = true;
      hata = null;
    });
    try {
      await gonder();
      if (mounted) {
        baslik.clear();
        metin.clear();
        yenile();
      }
    } catch (e) {
      if (mounted) setState(() => hata = e.toString());
    } finally {
      if (mounted) setState(() => bekle = false);
    }
  }

  Widget analiz(int id) {
    olcumler ??= widget.api.analiz(id);
    const adlar = {
      'azot': 'Azot (N)',
      'fosfor': 'Fosfor (P)',
      'potasyum': 'Potasyum (K)',
      'sicaklik': 'Sıcaklık (°C)',
      'nem': 'Nem (%)',
      'ph': 'pH',
      'yagis': 'Yağış (mm)',
    };
    return FutureBuilder<Map<String, dynamic>>(
      future: olcumler,
      builder: (ctx, s) {
        if (s.hasError) {
          return _hata(s.error!, () => setState(() => olcumler = null));
        }
        if (!s.hasData) return const LinearProgressIndicator();
        return _kart([
          _baslik('Paylaşılan analiz'),
          const SizedBox(height: 8),
          for (final a in adlar.entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  Expanded(child: Text(a.value)),
                  Text(
                    '${s.data![a.key] ?? "—"}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
        ]);
      },
    );
  }

  Widget yazi(String etiket) => TextField(
    controller: metin,
    minLines: 3,
    maxLines: 8,
    decoration: InputDecoration(
      labelText: etiket,
      border: const OutlineInputBorder(),
    ),
  );
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !bekle,
    child: Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      appBar: AppBar(
        title: const Text('Talep detayı'),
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
          child: FutureBuilder<Talep>(
            future: veri,
            builder: (ctx, s) {
              if (s.connectionState != ConnectionState.done) {
                return const Center(child: CircularProgressIndicator());
              }
              if (s.hasError) {
                return ListView(children: [_hata(s.error!, yenile)]);
              }
              final t = s.data!, m = widget.muhendis;
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _kart([
                    _etiket(t),
                    const SizedBox(height: 12),
                    _baslik(t.baslik),
                    Text('${m ? t.ciftci : t.muhendis} · ${t.tarih}'),
                    const Divider(height: 26),
                    SelectableText(t.soru),
                    if (t.analiz != null) Text('\nEkli analiz #${t.analiz}'),
                  ]),
                  if (m && t.paylasildi) analiz(t.id),
                  if (t.neden != null)
                    _kart([_baslik('Ret nedeni'), Text(t.neden!)]),
                  if (t.yanit != null)
                    _kart([
                      _baslik(t.yanitBaslik ?? 'Uzman tavsiyesi'),
                      const SizedBox(height: 8),
                      SelectableText(t.yanit!),
                    ]),
                  if (t.durum == 'bekliyor' && !m)
                    OutlinedButton(
                      onPressed: () => islem(
                        'Talebi iptal et',
                        () => widget.api.iptal(t.id),
                      ),
                      child: const Text('Talebi iptal et'),
                    ),
                  if (t.durum == 'bekliyor' && m) ...[
                    if (!ret)
                      FilledButton(
                        onPressed: () => islem(
                          'Talebi kabul et',
                          () => widget.api.karar(t.id, true, null),
                        ),
                        child: const Text('Kabul et'),
                      ),
                    if (ret)
                      _kart([
                        yazi('Ret nedeni'),
                        FilledButton(
                          onPressed: () => islem(
                            'Talebi reddet',
                            () => widget.api.karar(
                              t.id,
                              false,
                              metin.text.trim(),
                            ),
                          ),
                          child: const Text('Ret nedenini gönder'),
                        ),
                      ]),
                    TextButton(
                      onPressed: () => setState(() {
                        ret = !ret;
                        metin.clear();
                        hata = null;
                      }),
                      child: Text(ret ? 'Vazgeç' : 'Reddet'),
                    ),
                  ],
                  if (m && t.durum == 'kabul_edildi')
                    _kart([
                      _baslik('Uzman tavsiyesi'),
                      TextField(
                        controller: baslik,
                        maxLength: 150,
                        decoration: const InputDecoration(
                          labelText: 'Tavsiye başlığı',
                        ),
                      ),
                      yazi('Tavsiyeniz'),
                      FilledButton(
                        onPressed: () => islem(
                          'Gönder ve talebi tamamla',
                          () => widget.api.yanitla(
                            t.id,
                            baslik.text.trim(),
                            metin.text.trim(),
                          ),
                        ),
                        child: const Text('Gönder ve tamamla'),
                      ),
                    ]),
                  if (hata != null)
                    Text(hata!, style: TextStyle(color: Colors.red.shade800)),
                  if (bekle) const LinearProgressIndicator(),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
