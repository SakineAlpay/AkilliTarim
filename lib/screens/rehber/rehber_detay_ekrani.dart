import '../../widgets/mahsul_fotografi.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/rehber/rehber.dart';
import '../../services/rehber/rehber_api_servisi.dart';

import 'rehber_form_ekrani.dart';

class RehberDetayEkrani extends StatefulWidget {
  final int rehberId;
  final RehberApiServisi apiServisi;

  final bool muhendisYonetimi;
  final bool adminYonetimi;

  const RehberDetayEkrani({
    super.key,
    required this.rehberId,
    required this.apiServisi,
    this.muhendisYonetimi = false,
    this.adminYonetimi = false,
  });

  @override
  State<RehberDetayEkrani> createState() => _RehberDetayEkraniState();
}

class _RehberDetayEkraniState extends State<RehberDetayEkrani> {
  static const _anaRenk = Color(0xFF205B39);
  static const _arkaPlan = Color(0xFFF5F7EE);

  late Future<Rehber> _rehber;

  bool _islemYapiliyor = false;

  bool get _yonetimModu => widget.muhendisYonetimi || widget.adminYonetimi;

  @override
  void initState() {
    super.initState();

    _rehber = widget.apiServisi.rehberGetir(widget.rehberId);
  }

  void _yenile() {
    setState(() {
      _rehber = widget.apiServisi.rehberGetir(widget.rehberId);
    });
  }

  void _mesajGoster(String mesaj) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mesaj)));
  }

  Future<void> _islemYap(
    Future<void> Function() islem,
    String basariMesaji,
  ) async {
    if (_islemYapiliyor) return;

    setState(() {
      _islemYapiliyor = true;
    });

    try {
      await islem();

      if (!mounted) return;

      _mesajGoster(basariMesaji);

      Navigator.pop(context, true);
    } catch (hata) {
      if (!mounted) return;

      _mesajGoster(hata.toString());
    } finally {
      if (mounted) {
        setState(() {
          _islemYapiliyor = false;
        });
      }
    }
  }

  Future<bool> _onayIste({
    required String baslik,
    required String mesaj,
    required String buton,
  }) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(baslik),
            content: Text(mesaj),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('Vazgeç'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: Text(buton),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _duzenle(Rehber rehber) async {
    final sonuc = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            RehberFormEkrani(apiServisi: widget.apiServisi, rehber: rehber),
      ),
    );

    if (sonuc == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _sil(Rehber rehber) async {
    final onay = await _onayIste(
      baslik: 'Rehberi Sil',
      mesaj: 'Bu rehber kalıcı olarak silinecek. Emin misiniz?',
      buton: 'Sil',
    );

    if (onay && mounted) {
      await _islemYap(
        () => widget.apiServisi.rehberSil(rehber.rehberId),
        'Rehber silindi.',
      );
    }
  }

  Future<void> _onayaGonder(Rehber rehber) async {
    final onay = await _onayIste(
      baslik: 'Onaya Gönder',
      mesaj: 'Rehber inceleme sürecindeyken düzenlenemez.',
      buton: 'Gönder',
    );

    if (onay && mounted) {
      await _islemYap(
        () => widget.apiServisi.onayaGonder(rehber.rehberId),
        'Rehber onaya gönderildi.',
      );
    }
  }

  Future<void> _onayla(Rehber rehber) async {
    final onay = await _onayIste(
      baslik: 'Rehberi Onayla',
      mesaj: 'Onaylanan rehber çiftçiler tarafından görüntülenebilecek.',
      buton: 'Onayla',
    );

    if (onay && mounted) {
      await _islemYap(
        () => widget.apiServisi.rehberOnayla(rehber.rehberId),
        'Rehber onaylandı.',
      );
    }
  }

  Future<void> _reddet(Rehber rehber) async {
    final formAnahtari = GlobalKey<FormState>();

    String neden = '';

    final sonuc = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Rehberi Reddet'),
          content: SingleChildScrollView(
            child: Form(
              key: formAnahtari,
              child: TextFormField(
                maxLines: 4,
                maxLength: 1000,
                decoration: const InputDecoration(
                  labelText: 'Ret nedeni',
                  border: OutlineInputBorder(),
                ),
                onChanged: (deger) {
                  neden = deger;
                },
                validator: (deger) {
                  if (deger == null || deger.trim().isEmpty) {
                    return 'Ret nedeni zorunludur.';
                  }

                  return null;
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red.shade700,
              ),
              onPressed: () {
                if (formAnahtari.currentState!.validate()) {
                  Navigator.pop(context, neden.trim());
                }
              },
              child: const Text('Reddet'),
            ),
          ],
        );
      },
    );

    if (sonuc != null && mounted) {
      await _islemYap(
        () => widget.apiServisi.rehberReddet(rehber.rehberId, sonuc),
        'Rehber reddedildi.',
      );
    }
  }

  Widget _bilgiKarti(String baslik, IconData ikon, String? aciklama) {
    if (aciklama == null || aciklama.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, color: _anaRenk),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  baslik,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: _anaRenk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SelectableText(
            aciklama,
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _rehberBasligi(Rehber rehber) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [_anaRenk, Color(0xFF478A53)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(borderRadius: BorderRadius.circular(14), child: mahsulFotografi(rehber.gorselYolu, boy: 120, en: double.infinity)),
          const SizedBox(height: 14),
          Text(
            rehber.baslik,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            rehber.mahsulAdi,
            style: const TextStyle(color: Colors.white, fontSize: 17),
          ),
          const SizedBox(height: 8),
          Text(
            'Ziraat Müh. ${rehber.muhendisAdi}',
            style: const TextStyle(color: Colors.white70),
          ),
          if (_yonetimModu) ...[
            const SizedBox(height: 15),
            Chip(label: Text(rehber.durumMetni), backgroundColor: Colors.white),
          ],
        ],
      ),
    );
  }

  Widget _yonetimButonlari(Rehber rehber) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.muhendisYonetimi) ...[
          if (rehber.duzenlenebilir)
            OutlinedButton.icon(
              onPressed: _islemYapiliyor ? null : () => _duzenle(rehber),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Rehberi Düzenle'),
            ),
          if (rehber.onayaGonderilebilir)
            FilledButton.icon(
              onPressed: _islemYapiliyor ? null : () => _onayaGonder(rehber),
              icon: const Icon(Icons.send_outlined),
              label: const Text('Onaya Gönder'),
            ),
          if (rehber.silinebilir)
            TextButton.icon(
              onPressed: _islemYapiliyor ? null : () => _sil(rehber),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Rehberi Sil'),
              style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            ),
        ],
        if (widget.adminYonetimi && rehber.bekliyorMu) ...[
          FilledButton.icon(
            onPressed: _islemYapiliyor ? null : () => _onayla(rehber),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Rehberi Onayla'),
            style: FilledButton.styleFrom(backgroundColor: _anaRenk),
          ),
          OutlinedButton.icon(
            onPressed: _islemYapiliyor ? null : () => _reddet(rehber),
            icon: const Icon(Icons.cancel_outlined),
            label: const Text('Rehberi Reddet'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
            ),
          ),
        ],
        if (_islemYapiliyor)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _icerik(Rehber rehber) {
    final icerik = rehber.icerik;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _rehberBasligi(rehber),
        const SizedBox(height: 20),
        if (_yonetimModu && rehber.reddedildiMi)
          _bilgiKarti('Ret Nedeni', Icons.error_outline, rehber.redNedeni),
        _bilgiKarti('Genel Açıklama', Icons.info_outline, icerik.genelAciklama),
        _bilgiKarti('Ekim Bilgisi', Icons.grass, icerik.ekimBilgisi),
        _bilgiKarti(
          'Toprak Gereksinimi',
          Icons.landscape_outlined,
          icerik.toprakGereksinimi,
        ),
        _bilgiKarti(
          'Sulama Bilgisi',
          Icons.water_drop_outlined,
          icerik.sulamaBilgisi,
        ),
        _bilgiKarti(
          'Gübreleme Bilgisi',
          Icons.eco_outlined,
          icerik.gubrelemeBilgisi,
        ),
        _bilgiKarti(
          'Hastalık ve Zararlılar',
          Icons.bug_report_outlined,
          icerik.hastalikVeZararlilar,
        ),
        _bilgiKarti(
          'Hasat Bilgisi',
          Icons.agriculture_outlined,
          icerik.hasatBilgisi,
        ),
        _bilgiKarti(
          'Kaynaklar',
          Icons.library_books_outlined,
          icerik.kaynaklar,
        ),
        const SizedBox(height: 10),
        _yonetimButonlari(rehber),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,
      appBar: AppBar(title: const Text('Rehber Detayı')),
      body: SafeArea(
        child: FutureBuilder<Rehber>(
          future: _rehber,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _anaRenk),
              );
            }

            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 60,
                        color: _anaRenk,
                      ),
                      const SizedBox(height: 18),
                      Text(
                        snapshot.error.toString(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 18),
                      ElevatedButton.icon(
                        onPressed: _yenile,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Tekrar Dene'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(child: Text('Rehber bulunamadı.'));
            }

            return _icerik(snapshot.data!);
          },
        ),
      ),
    );
  }
}
