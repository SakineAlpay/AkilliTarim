import 'package:material_ui/material_ui.dart';

import '../../services/bolge_api.dart';
import '../../utils/renkler.dart';
import '../hava_durumu/il_ilce.dart';

const _yesil = UygulamaRenkleri.anaRenk;

class BolgeUyariEkrani extends StatefulWidget {
  final BolgeApi? api;
  const BolgeUyariEkrani({super.key, this.api});
  @override
  State<BolgeUyariEkrani> createState() => _Liste();
}

class _Liste extends State<BolgeUyariEkrani> {
  late final api = widget.api ?? BolgeApi();
  late Future<List<Uyari>> veri = api.liste();
  bool siliniyor = false;
  void yenile() {
    setState(() {
      veri = api.liste();
    });
  }

  Future<void> form([Uyari? u]) async {
    final tamam = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => _Form(api, u)),
    );
    if (mounted && tamam == true) yenile();
  }

  Future<void> sil(Uyari u) async {
    final evet = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Uyarı silinsin mi?'),
        content: Text(
          '“${u.baslik}” çiftçilerin bildirimlerinden de kaldırılacak.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (!mounted || evet != true) return;
    setState(() {
      siliniyor = true;
    });
    try {
      await api.sil(u);
      if (mounted) yenile();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() {
          siliniyor = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UygulamaRenkleri.arkaPlan,
    appBar: AppBar(
      title: const Text('Tarımsal Uyarılar'),
      actions: [
        IconButton(
          onPressed: yenile,
          tooltip: 'Yenile',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      backgroundColor: _yesil,
      foregroundColor: Colors.white,
      onPressed: () => form(),
      icon: const Icon(Icons.add),
      label: const Text('Yeni uyarı'),
    ),
    body: SafeArea(
      child: FutureBuilder<List<Uyari>>(
        future: veri,
        builder: (c, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return Center(
              child: TextButton(
                onPressed: yenile,
                child: Text('${s.error}\nTekrar dene'),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
            children: [
              if (s.data!.isEmpty)
                const Text(
                  'Henüz uyarı yok. Bir il veya ilçe seçerek ilk uyarınızı yayımlayın.',
                ),
              for (final u in s.data!)
                Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 14),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          u.aktif
                              ? '${seviyeler[u.seviye]} önem · Yayında'
                              : 'Süresi doldu',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: !u.aktif
                                ? Colors.blueGrey
                                : u.seviye == 'yuksek'
                                ? Colors.red.shade800
                                : _yesil,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          u.baslik,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('${u.yer} · Bitiş ${tarihYaz(u.bitis)}'),
                        const SizedBox(height: 10),
                        Text(u.mesaj),
                        Wrap(
                          children: [
                            TextButton.icon(
                              onPressed: siliniyor ? null : () => form(u),
                              icon: const Icon(Icons.edit_outlined),
                              label: const Text('Düzenle'),
                            ),
                            TextButton.icon(
                              onPressed: siliniyor ? null : () => sil(u),
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Sil'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class _Form extends StatefulWidget {
  final BolgeApi api;
  final Uyari? eski;
  const _Form(this.api, this.eski);
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final key = GlobalKey<FormState>();
  late String? il = widget.eski?.il;
  late String? ilce = widget.eski?.ilce;
  late String seviye = widget.eski?.seviye ?? 'orta';
  DateTime get bugun =>
      DateTime.parse(gun(DateTime.now().toUtc().add(const Duration(hours: 3))));
  late DateTime bitis = widget.eski == null
      ? bugun.add(const Duration(days: 2))
      : DateTime.parse(widget.eski!.bitis);
  String baslik = '', mesaj = '';
  bool bekle = false;
  Future<void> kaydet() async {
    if (bekle || !key.currentState!.validate()) return;
    key.currentState!.save();
    if (bitis.isBefore(bugun)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Yeni bir bitiş tarihi seçin.')),
      );
      return;
    }
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Uyarı yayımlansın mı?'),
        content: Text(
          '$il / ${ilce ?? "Tüm ilçeler"} bölgesinde aktif tarlası olan ve bildirim izni veren çiftçiler bu uyarıyı ${tarihYaz(gun(bitis))} günü dahil görebilecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Yayımla'),
          ),
        ],
      ),
    );
    if (!mounted || onay != true) return;
    setState(() {
      bekle = true;
    });
    try {
      await widget.api.kaydet({
        'il': il,
        'ilce': ilce,
        'seviye': seviye,
        'bitis': gun(bitis),
        'baslik': baslik,
        'mesaj': mesaj,
      }, widget.eski);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() {
          bekle = false;
        });
      }
    }
  }

  InputDecoration alan(String ad) => InputDecoration(
    labelText: ad,
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
  );
  String? zorunlu(String? s) =>
      (s ?? '').trim().isEmpty ? 'Bu alanı doldurun.' : null;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UygulamaRenkleri.arkaPlan,
    appBar: AppBar(
      title: Text(widget.eski == null ? 'Yeni uyarı' : 'Uyarıyı düzenle'),
    ),
    body: SafeArea(
      child: Form(
        key: key,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Hedef bölge',
                style: TextStyle(
                  fontSize: 18,
                  color: _yesil,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: il,
                decoration: alan('İl'),
                validator: zorunlu,
                isExpanded: true,
                items: [
                  for (final x in iller.keys)
                    DropdownMenuItem(value: x, child: Text(x)),
                ],
                onChanged: (x) => setState(() {
                  if (x != il) ilce = null;
                  il = x;
                }),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey(il),
                initialValue: ilce ?? '',
                decoration: alan('İlçe'),
                isExpanded: true,
                items: [
                  const DropdownMenuItem(value: '', child: Text('Tüm ilçeler')),
                  for (final x in iller[il] ?? <String>[])
                    DropdownMenuItem(value: x, child: Text(x)),
                ],
                onChanged: il == null
                    ? null
                    : (x) => setState(() {
                        ilce = x == '' ? null : x;
                      }),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: seviye,
                decoration: alan('Önem seviyesi'),
                items: [
                  for (final e in seviyeler.entries)
                    DropdownMenuItem(value: e.key, child: Text(e.value)),
                ],
                onChanged: (x) {
                  seviye = x!;
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.calendar_today_outlined),
                title: const Text('Son yayın günü'),
                subtitle: Text(tarihYaz(gun(bitis))),
                trailing: const Icon(Icons.edit_calendar),
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    initialDate: bitis.isBefore(bugun) ? bugun : bitis,
                    firstDate: bugun,
                    lastDate: DateTime(9999, 12, 31),
                    helpText: 'Son yayın gününü seçin',
                    cancelText: 'Vazgeç',
                    confirmText: 'Seç',
                  );
                  if (mounted && d != null) {
                    setState(() {
                      bitis = d;
                    });
                  }
                },
              ),
              TextFormField(
                initialValue: widget.eski?.baslik,
                decoration: alan('Başlık'),
                maxLength: 150,
                validator: zorunlu,
                onSaved: (x) {
                  baslik = x!.trim();
                },
              ),
              TextFormField(
                initialValue: widget.eski?.mesaj,
                decoration: alan('Uyarı mesajı'),
                maxLength: 1500,
                minLines: 4,
                maxLines: 8,
                validator: zorunlu,
                onSaved: (x) {
                  mesaj = x!.trim();
                },
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _yesil,
                  minimumSize: const Size(0, 50),
                ),
                onPressed: bekle ? null : kaydet,
                icon: const Icon(Icons.campaign_outlined),
                label: Text(bekle ? 'Kaydediliyor…' : 'Yayını kontrol et'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
