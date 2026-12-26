import 'package:material_ui/material_ui.dart';

import '../../models/takvim/etkinlik.dart';
import '../../models/tarla/tarla.dart';
import '../../services/takvim/takvim_api_servisi.dart';
import '../../services/tarla/tarla_api_servisi.dart';
import '../../config/api_config.dart';
import '../../utils/renkler.dart';

class TakvimEkrani extends StatefulWidget {
  final bool aktif;
  const TakvimEkrani({super.key, required this.aktif});
  @override
  State<TakvimEkrani> createState() => _TakvimState();
}

class _TakvimState extends State<TakvimEkrani> {
  static const aylar = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];
  static const yesil = UygulamaRenkleri.anaRenk;
  final api = TakvimApiServisi();
  DateTime gun = DateUtils.dateOnly(DateTime.now());
  List<Etkinlik> liste = [];
  bool bekle = false;
  String? hata;
  @override
  void initState() {
    super.initState();
    if (widget.aktif) yukle();
  }

  @override
  void didUpdateWidget(TakvimEkrani oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.aktif && !oldWidget.aktif && !bekle) yukle();
  }

  Future<void> yukle([DateTime? hedef]) async {
    if (bekle) return;
    setState(() {
      bekle = true;
      hata = null;
      gun = hedef ?? gun;
      liste = [];
    });
    try {
      final veri = await api.getir(gun);
      if (mounted) setState(() => liste = veri);
    } catch (e) {
      if (mounted) setState(() => hata = e.toString());
    } finally {
      if (mounted) setState(() => bekle = false);
    }
  }

  Future<void> islem(Future<void> Function() fn) async {
    if (bekle) return;
    setState(() => bekle = true);
    try {
      await fn();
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

  Future<void> sil(Etkinlik e) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Görev silinsin mi?'),
        content: Text(e.baslik),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (mounted && onay == true) await islem(() => api.sil(e.id));
  }

  Future<void> form([Etkinlik? e]) async {
    final hedef = await Navigator.push<DateTime>(
      context,
      MaterialPageRoute(builder: (_) => _Form(gun, e, api)),
    );
    if (mounted && hedef != null) await yukle(hedef);
  }

  Widget ayDugme(int yon) => IconButton(
    tooltip: yon < 0 ? 'Önceki ay' : 'Sonraki ay',
    icon: Icon(yon < 0 ? Icons.chevron_left : Icons.chevron_right),
    onPressed: bekle ? null : () => yukle(DateTime(gun.year, gun.month + yon)),
  );
  Widget takvim() {
    final bos = DateTime(gun.year, gun.month).weekday - 1;
    final sayi = DateUtils.getDaysInMonth(gun.year, gun.month);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Row(
              children: [
                ayDugme(-1),
                Expanded(
                  child: Text(
                    '${aylar[gun.month - 1]} ${gun.year}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: yesil,
                    ),
                  ),
                ),
                ayDugme(1),
              ],
            ),
            Row(
              children: [
                for (final ad in ['Pt', 'Sa', 'Ça', 'Pe', 'Cu', 'Ct', 'Pz'])
                  Expanded(
                    child: Center(
                      child: Text(ad, style: TextStyle(color: Colors.black54)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            for (int hafta = 0; hafta < bos + sayi; hafta += 7)
              Row(
                children: [
                  for (int i = hafta; i < hafta + 7; i++)
                    Expanded(
                      child: i < bos || i >= bos + sayi
                          ? const SizedBox()
                          : hucre(DateTime(gun.year, gun.month, i - bos + 1)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget hucre(DateTime d) {
    final secili = d == gun;
    final isler = liste.where((e) => e.kapsar(d));
    final bugun = DateUtils.isSameDay(d, DateTime.now());
    return Semantics(
      label: '${tarih(d)}, ${isler.length} görev',
      selected: secili,
      button: true,
      child: InkWell(
        onTap: bekle ? null : () => setState(() => gun = d),
        child: Container(
          margin: const EdgeInsets.all(1),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: secili
                ? yesil
                : bugun
                ? const Color(0xffe5efde)
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                '${d.day}',
                style: TextStyle(
                  color: secili ? Colors.white : yesil,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 3),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isler.isEmpty
                      ? Colors.transparent
                      : isler.any((e) => e.gecikti)
                      ? const Color(0xffea724e)
                      : secili
                      ? Colors.white
                      : yesil,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget gorev(Etkinlik e) {
    final durum = e.bitti
        ? 'Tamamlandı'
        : e.gecikti
        ? 'Gecikti'
        : 'Planlandı';
    return Card(
      color: Colors.white,
      elevation: 0,
      child: ListTile(
        onTap: bekle ? null : () => form(e),
        contentPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        leading: Checkbox(
          value: e.bitti,
          onChanged: bekle ? null : (_) => islem(() => api.durum(e)),
        ),
        title: Text(
          e.baslik,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            decoration: e.bitti ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text([turler[e.tur] ?? e.tur, ?e.tarla].join(' · ')),
            Text(
              e.son == null
                  ? tarih(e.ilk)
                  : '${tarih(e.ilk)} – ${tarih(e.son!)}',
            ),
            if (e.not?.isNotEmpty == true)
              Text(e.not!, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(
              durum,
              style: TextStyle(
                color: e.gecikti ? Colors.red.shade800 : yesil,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        trailing: IconButton(
          tooltip: 'Görevi sil',
          onPressed: bekle ? null : () => sil(e),
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isler = liste.where((e) => e.kapsar(gun));
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      appBar: AppBar(
        title: const Text('Tarım Takvimi'),
        actions: [
          TextButton(
            onPressed: bekle
                ? null
                : () => yukle(DateUtils.dateOnly(DateTime.now())),
            child: const Text('Bugün'),
          ),
          IconButton(
            tooltip: 'Yenile',
            onPressed: bekle ? null : () => yukle(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 32),
          children: [
            takvim(),
            const SizedBox(height: 12),
            if (bekle)
              const LinearProgressIndicator()
            else if (hata != null) ...[
              Text(hata!),
              TextButton(
                onPressed: () => yukle(),
                child: const Text('Tekrar dene'),
              ),
            ] else ...[
              Text(
                'Bu ay ${liste.length} görev  ·  ${liste.where((e) => e.bitti).length} tamamlandı  ·  ${liste.where((e) => e.gecikti).length} gecikti',
                style: const TextStyle(color: yesil),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${gun.day} ${aylar[gun.month - 1]}',
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                      color: yesil,
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () => form(),
                    icon: const Icon(Icons.add),
                    label: const Text('Görev ekle'),
                  ),
                ],
              ),
              if (isler.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(22),
                  child: Center(child: Text('Bu gün için görev yok.')),
                ),
              ...isler.map(gorev),
            ],
          ],
        ),
      ),
    );
  }
}

class _Form extends StatefulWidget {
  final DateTime gun;
  final Etkinlik? eski;
  final TakvimApiServisi api;
  const _Form(this.gun, this.eski, this.api);
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late final baslik = TextEditingController(text: widget.eski?.baslik);
  late final aciklama = TextEditingController(text: widget.eski?.not);
  late String tur = widget.eski?.tur ?? 'ekim';
  late int tarla = widget.eski?.tarlaId ?? 0;
  late DateTime ilk = widget.eski?.ilk ?? widget.gun;
  late DateTime? son = widget.eski?.son;
  late Future<List<Tarla>> tarlalar = getir();
  bool bekle = false;
  String? hata;
  Future<List<Tarla>> getir() =>
      TarlaApiServisi(baseUrl: ApiConfig.temelAdres).tarlalariGetir();
  @override
  void dispose() {
    baslik.dispose();
    aciklama.dispose();
    super.dispose();
  }

  Future<void> sec(bool bitis) async {
    final d = await showDatePicker(
      context: context,
      initialDate: bitis ? son ?? ilk : ilk,
      firstDate: bitis ? ilk : DateTime(1),
      lastDate: DateTime(9999, 12, 31),
      helpText: bitis ? 'Bitiş tarihi' : 'Başlangıç tarihi',
      confirmText: 'Seç',
      cancelText: 'Vazgeç',
    );
    if (!mounted || d == null) return;
    setState(() {
      if (bitis) {
        son = d;
      } else {
        ilk = d;
        if (son?.isBefore(d) == true) son = null;
      }
    });
  }

  Future<void> kaydet() async {
    if (bekle) return;
    if (baslik.text.trim().isEmpty) {
      setState(() => hata = 'Görev başlığı girin.');
      return;
    }
    setState(() {
      bekle = true;
      hata = null;
    });
    try {
      await widget.api.kaydet(widget.eski?.id, {
        'baslik': baslik.text.trim(),
        'etkinlik_turu': tur,
        'tarla_id': tarla == 0 ? null : tarla,
        'baslangic_tarihi': iso(ilk),
        'bitis_tarihi': son == null ? null : iso(son!),
        'aciklama': aciklama.text.trim(),
      });
      if (mounted) Navigator.pop(context, ilk);
    } catch (e) {
      if (mounted) {
        setState(() {
          hata = e.toString();
          bekle = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !bekle,
      child: Scaffold(
        backgroundColor: UygulamaRenkleri.arkaPlan,
        appBar: AppBar(
          title: Text(widget.eski == null ? 'Görev ekle' : 'Görevi düzenle'),
        ),
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: bekle,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                TextField(
                  controller: baslik,
                  maxLength: 150,
                  decoration: const InputDecoration(
                    labelText: 'Görev başlığı',
                    hintText: 'Örn. Sabah sulaması',
                  ),
                ),
                DropdownButtonFormField<String>(
                  initialValue: tur,
                  decoration: const InputDecoration(labelText: 'İşlem türü'),
                  items: [
                    for (final t in turler.entries)
                      DropdownMenuItem(value: t.key, child: Text(t.value)),
                  ],
                  onChanged: (v) => setState(() => tur = v!),
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Tarla>>(
                  future: tarlalar,
                  builder: (ctx, s) {
                    if (s.hasError) {
                      return TextButton(
                        onPressed: () => setState(() => tarlalar = getir()),
                        child: const Text('Tarlalar alınamadı. Tekrar dene'),
                      );
                    }
                    if (!s.hasData) return const LinearProgressIndicator();
                    return DropdownButtonFormField<int>(
                      initialValue: tarla,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Tarla'),
                      items: [
                        const DropdownMenuItem(
                          value: 0,
                          child: Text('Tarla seçmeden devam et'),
                        ),
                        if (tarla != 0 &&
                            !s.data!.any((t) => t.tarlaId == tarla))
                          DropdownMenuItem(
                            value: tarla,
                            enabled: false,
                            child: const Text(
                              'Pasif tarla • seçimi değiştirin',
                            ),
                          ),
                        for (final t in s.data!)
                          DropdownMenuItem(
                            value: t.tarlaId,
                            child: Text(
                              '${t.tarlaAdi} · ${t.il}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                      onChanged: (v) => setState(() => tarla = v!),
                    );
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event),
                  title: const Text('Başlangıç'),
                  subtitle: Text(tarih(ilk)),
                  onTap: () => sec(false),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_available),
                  title: const Text('Bitiş'),
                  subtitle: Text(
                    son == null ? 'Tek günlük görev' : tarih(son!),
                  ),
                  onTap: () => sec(true),
                  trailing: son == null
                      ? null
                      : IconButton(
                          tooltip: 'Bitişi kaldır',
                          onPressed: () => setState(() => son = null),
                          icon: const Icon(Icons.clear),
                        ),
                ),
                TextField(
                  controller: aciklama,
                  minLines: 2,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama (isteğe bağlı)',
                  ),
                ),
                const SizedBox(height: 20),
                if (hata != null)
                  Text(hata!, style: const TextStyle(color: Colors.red)),
                FilledButton(
                  onPressed: bekle ? null : kaydet,
                  child: Text(bekle ? 'Kaydediliyor…' : 'Kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
