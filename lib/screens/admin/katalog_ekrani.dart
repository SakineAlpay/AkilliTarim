import '../../widgets/mahsul_fotografi.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/katalog_api.dart';

class KatalogEkrani extends StatefulWidget {
  final KatalogApi? api;
  const KatalogEkrani({super.key, this.api});
  @override
  State<KatalogEkrani> createState() => _KatalogState();
}

class _KatalogState extends State<KatalogEkrani> {
  late final api = widget.api ?? KatalogApi();
  late Future<List<MahsulSatiri>> sonuc = api.liste();
  final arama = TextEditingController();
  bool? filtre;
  String sade(String s) =>
      s.trim().replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();
  @override
  void dispose() {
    arama.dispose();
    super.dispose();
  }

  void yenile() => setState(() {
    sonuc = api.liste();
  });
  Future<void> form([MahsulSatiri? m]) async {
    final yeni = await Navigator.push<MahsulSatiri>(
      context,
      MaterialPageRoute(builder: (_) => _Form(api, m)),
    );
    if (!mounted || yeni == null) {
      return;
    }
    arama.clear();
    filtre = null;
    yenile();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${yeni["mahsul_adi"]} kaydedildi.')),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Mahsul Yönetimi'),
      actions: [
        IconButton(
          onPressed: yenile,
          tooltip: 'Yenile',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => form(),
      icon: const Icon(Icons.add),
      label: const Text('Mahsul ekle'),
    ),
    body: SafeArea(
      child: FutureBuilder<List<MahsulSatiri>>(
        future: sonuc,
        builder: (context, s) {
          if (s.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (s.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(s.error.toString()),
                  TextButton(
                    onPressed: yenile,
                    child: const Text('Tekrar dene'),
                  ),
                ],
              ),
            );
          }
          final tum = s.data!;
          final sayi = tum.where((r) => r['model_destegi'] == true).length;
          final q = sade(arama.text);
          final liste = tum
              .where(
                (r) =>
                    (filtre == null || r['model_destegi'] == filtre) &&
                    (sade(r['mahsul_adi']).contains(q) ||
                        r['mahsul_kodu'].toString().contains(
                          arama.text.trim().toLowerCase(),
                        )),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xff174d3c),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${tum.length} mahsul',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$sayi mahsul için model tahmin yapabiliyor.',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: arama,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Ad veya kod ara',
                  suffixIcon: arama.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () => setState(arama.clear),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                children: [
                  for (final e in <bool?, String>{
                    null: 'Tümü',
                    true: 'Modelde',
                    false: 'Model dışında',
                  }.entries)
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(e.value),
                      selected: filtre == e.key,
                      onSelected: (_) => setState(() => filtre = e.key),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              if (liste.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Eşleşen mahsul bulunamadı.'),
                ),
              for (final r in liste)
                Card(
                  child: ListTile(
                    onTap: () => form(r),
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: mahsulFotografi(r['gorsel_yolu']),
                    ),
                    title: Text(r['mahsul_adi']),
                    subtitle: Text(
                      '${r["mahsul_kodu"]} · ${r["model_destegi"] ? "Modelde" : "Model dışında"}',
                    ),
                    trailing: const Icon(Icons.edit_outlined),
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
  final KatalogApi api;
  final MahsulSatiri? m;
  const _Form(this.api, this.m);
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final anahtar = GlobalKey<FormState>();
  final veri = <String, dynamic>{};
  bool bekle = false;
  String? hata;
  Uint8List? onizleme;
  bool seciliyor = false;
  Future<void> sec(ImageSource kaynak) async {
    if (bekle || seciliyor) {
      return;
    }
    setState(() {
      seciliyor = true;
      hata = null;
    });
    try {
      final dosya = await ImagePicker().pickImage(
        source: kaynak,
        maxWidth: 1600,
        maxHeight: 1600,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (dosya == null || !mounted) {
        return;
      }
      if (await dosya.length() > 5242880) {
        if (mounted) {
          setState(() => hata = 'En fazla 5 MB boyutunda bir fotoğraf seçin.');
        }
        return;
      }
      final veri = await dosya.readAsBytes();
      if (mounted) {
        setState(() => onizleme = veri);
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => hata =
              'Fotoğraf alınamadı. Kamera veya galeri iznini kontrol edin.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => seciliyor = false);
      }
    }
  }

  Future<void> kaydet() async {
    if (bekle || !anahtar.currentState!.validate()) {
      return;
    }
    anahtar.currentState!.save();
    setState(() {
      bekle = true;
      hata = null;
    });
    try {
      final r = await widget.api.kaydet(widget.m?['mahsul_id'], {
        ...veri,
        if (onizleme != null) 'fotograf': base64Encode(onizleme!),
      });
      if (mounted) {
        Navigator.pop(context, r);
      }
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
    final yeni = widget.m == null;
    return PopScope(
      canPop: !bekle,
      child: Scaffold(
        appBar: AppBar(title: Text(yeni ? 'Mahsul ekle' : 'Mahsulü düzenle')),
        body: SafeArea(
          child: Form(
            key: anahtar,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: onizleme != null
                        ? Image.memory(
                            onizleme!,
                            height: 158,
                            fit: BoxFit.cover,
                            errorBuilder: (_, e, t) => const Text(
                              'Önizleme açılamadı. Başka bir fotoğraf seçin.',
                            ),
                          )
                        : mahsulFotografi(
                            widget.m?['gorsel_yolu'] ??
                                'assets/images/tarim.jpg',
                            boy: 158,
                            en: double.infinity,
                          ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    children: [
                      OutlinedButton.icon(
                        onPressed: bekle || seciliyor
                            ? null
                            : () => sec(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined),
                        label: const Text('Galeri'),
                      ),
                      OutlinedButton.icon(
                        onPressed: bekle || seciliyor
                            ? null
                            : () => sec(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined),
                        label: const Text('Kamera'),
                      ),
                    ],
                  ),
                  if (seciliyor) const LinearProgressIndicator(),
                  if (onizleme != null)
                    TextButton(
                      onPressed: bekle || seciliyor
                          ? null
                          : () => setState(() {
                              onizleme = null;
                              hata = null;
                            }),
                      child: const Text('Seçimi geri al'),
                    ),
                  const SizedBox(height: 16),
                  const SizedBox(height: 14),
                  TextFormField(
                    enabled: !bekle,
                    initialValue: widget.m?['mahsul_adi'],
                    maxLength: 100,
                    decoration: const InputDecoration(labelText: 'Mahsul adı'),
                    validator: (s) =>
                        s!.trim().isEmpty ? 'Mahsul adı gerekli' : null,
                    onSaved: (s) => veri['mahsul_adi'] = s!.trim(),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    enabled: yeni && !bekle,
                    initialValue: widget.m?['mahsul_kodu'],
                    maxLength: 50,
                    decoration: InputDecoration(
                      labelText: 'Mahsul kodu',
                      helperText: yeni
                          ? 'Örnek: apricot'
                          : 'Kayıtlı kod değiştirilemez.',
                    ),
                    validator: (s) =>
                        yeni &&
                            !RegExp(r'^[a-z][a-z0-9_]{0,49}$')
                                .hasMatch(s!.trim())
                        ? 'Küçük İngilizce harfle başlayın. Rakam ve _ kullanılabilir.'
                        : null,
                    onSaved: (s) {
                      if (yeni) {
                        veri['mahsul_kodu'] = s!.trim();
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    enabled: !bekle,
                    initialValue: widget.m?['aciklama'],
                    maxLines: 4,
                    maxLength: 2000,
                    decoration: const InputDecoration(labelText: 'Açıklama'),
                    onSaved: (s) => veri['aciklama'] = s!.trim(),
                  ),
                  if (widget.m?['model_destegi'] != true)
                    const Text(
                      'Bu mahsulü kaydetmek tahmin modeline yeni bir sınıf eklemez. Model desteği için yeniden eğitim gerekir.',
                    ),
                  if (hata != null)
                    Text(
                      hata!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: bekle || seciliyor ? null : kaydet,
                    child: Text(bekle ? 'Kaydediliyor…' : 'Kaydet'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
