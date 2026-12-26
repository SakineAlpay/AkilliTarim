part of 'gelir_gider_ekrani.dart';

class _Form extends StatefulWidget {
  final GelirGiderApiServisi api;
  final List<Tarla> tarlalar;
  final int tarla;
  final Kayit? eski;
  const _Form(this.api, this.tarlalar, this.tarla, this.eski);
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  late bool gelir = widget.eski?.gelir ?? false;
  late String kategori = widget.eski?.kategori ?? 'tohum';
  late int tarla = widget.eski?.tarlaId ?? widget.tarla;
  late DateTime zaman = widget.eski?.zaman ?? DateTime.now();
  late final miktar = TextEditingController(
    text: widget.eski?.tutar.replaceAll('.', ','),
  );
  late final not = TextEditingController(text: widget.eski?.aciklama);
  bool bekle = false;
  String? hata;
  @override
  void dispose() {
    miktar.dispose();
    not.dispose();
    super.dispose();
  }

  Future<void> kaydet() async {
    final deger = tutarOku(miktar.text);
    if (deger == null) {
      setState(() => hata = 'Pozitif bir tutar girin. Örnek 1250,50');
      return;
    }
    if (bekle) return;
    setState(() {
      bekle = true;
      hata = null;
    });
    try {
      await widget.api.kaydet(widget.eski?.id, {
        'islem_turu': gelir ? 'gelir' : 'gider',
        'kategori': kategori,
        'tarla_id': tarla == 0 ? null : tarla,
        'tutar': deger,
        'islem_tarihi': tarih(zaman),
        'aciklama': not.text.trim(),
      });
      if (mounted) Navigator.pop(context, (zaman, tarla));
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
  Widget build(BuildContext context) {
    final turler = gelir ? gelirler : giderler;
    return PopScope(
      canPop: !bekle,
      child: Scaffold(
        backgroundColor: UygulamaRenkleri.arkaPlan,
        appBar: AppBar(
          title: Text(widget.eski == null ? 'İşlem ekle' : 'İşlemi düzenle'),
        ),
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: bekle,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Gelir')),
                    ButtonSegment(value: false, label: Text('Gider')),
                  ],
                  selected: {gelir},
                  onSelectionChanged: (s) => setState(() {
                    gelir = s.first;
                    kategori = (gelir ? gelirler : giderler).keys.first;
                  }),
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: miktar,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  style: TextStyle(
                    fontSize: 24,
                    color: gelir ? yesil : kiremit,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Tutar',
                    suffixText: '₺',
                    hintText: '0,00',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  key: ValueKey(gelir),
                  initialValue: kategori,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: [
                    for (final e in turler.entries)
                      DropdownMenuItem(value: e.key, child: Text(e.value)),
                  ],
                  onChanged: (v) => setState(() => kategori = v!),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<int>(
                  initialValue: tarla,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Tarla'),
                  items: [
                    const DropdownMenuItem(
                      value: 0,
                      child: Text('Genel işlem'),
                    ),
                    if (tarla != 0 &&
                        !widget.tarlalar.any((t) => t.tarlaId == tarla))
                      DropdownMenuItem(
                        value: tarla,
                        child: Text(widget.eski?.tarla ?? 'Pasif tarla'),
                      ),
                    for (final t in widget.tarlalar)
                      DropdownMenuItem(
                        value: t.tarlaId,
                        child: Text(
                          t.tarlaAdi,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => tarla = v!),
                ),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.calendar_month),
                  title: const Text('İşlem tarihi'),
                  subtitle: Text(gun(zaman)),
                  onTap: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: zaman,
                      firstDate: DateTime(1),
                      lastDate: DateTime(9999, 12, 31),
                      helpText: 'İşlem tarihini seç',
                      confirmText: 'Seç',
                      cancelText: 'Vazgeç',
                    );
                    if (d != null && mounted) setState(() => zaman = d);
                  },
                ),
                TextField(
                  controller: not,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Açıklama (isteğe bağlı)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                if (hata != null)
                  Text(hata!, style: const TextStyle(color: kiremit)),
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
