import 'il_ilce.dart';

import 'package:material_ui/material_ui.dart';

import '../../config/api_config.dart';
import '../../models/hava_durumu/hava_durumu.dart';
import '../../models/tarla/tarla.dart';
import '../../services/hava_durumu/hava_durumu_api_servisi.dart';
import '../../services/tarla/tarla_api_servisi.dart';
import '../../utils/renkler.dart';

class HavaDurumuEkrani extends StatefulWidget {
  final HavaDurumu? ilkVeri;
  final int? tarlaId;
  final void Function(HavaDurumu, int?)? secildi;
  const HavaDurumuEkrani({super.key, this.ilkVeri, this.tarlaId, this.secildi});

  @override
  State<HavaDurumuEkrani> createState() => _HavaDurumuEkraniState();
}

class _HavaDurumuEkraniState extends State<HavaDurumuEkrani> {
  final _havaServisi = HavaDurumuApiServisi();

  final _tarlaServisi = TarlaApiServisi(baseUrl: ApiConfig.temelAdres);

  String? il, ilce;
  String? eslestir(Iterable<String> liste, String? ad) {
    String norm(String? x) => (x ?? '')
        .trim()
        .replaceAll('İ', 'i')
        .toLowerCase()
        .replaceAll('ı', 'i');
    return liste.where((x) => norm(x) == norm(ad)).firstOrNull;
  }

  void sec(String? yeniIl, String? yeniIlce) {
    setState(() {
      il = yeniIl;
      ilce = yeniIlce;
      _havaDurumu = null;
      _hata = null;
    });
  }

  List<Tarla> _tarlalar = [];

  Tarla? _secilenTarla;
  HavaDurumu? _havaDurumu;

  bool _manuel = false;
  bool _yukleniyor = false;
  bool _tarlalarYukleniyor = true;

  String? _hata;
  String? _tarlaHatasi;

  @override
  void initState() {
    super.initState();
    _tarlalariGetir();
  }

  Future<void> _tarlalariGetir() async {
    try {
      final liste = await _tarlaServisi.tarlalariGetir();

      if (!mounted) return;

      setState(() {
        _tarlalar = liste.where((t) => t.aktif).toList();
        _tarlalarYukleniyor = false;
        _tarlaHatasi = null;

        final ilk = widget.ilkVeri;
        final eslesen = _tarlalar
            .where((t) => t.tarlaId == widget.tarlaId)
            .firstOrNull;
        if (ilk != null && widget.tarlaId == null) {
          _manuel = true;
          il = eslestir(iller.keys, ilk.il);
          ilce = eslestir(iller[il] ?? const <String>[], ilk.ilce);
          _secilenTarla = _tarlalar.firstOrNull;
          _havaDurumu = ilk;
        } else {
          _secilenTarla = eslesen ?? _tarlalar.firstOrNull;
          _manuel = _secilenTarla == null;
          if (eslesen != null) _havaDurumu = ilk;
        }
      });
      if (_secilenTarla != null && _havaDurumu == null) {
        await _havaDurumuGetir();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _tarlalarYukleniyor = false;
        _manuel = true;
        _tarlaHatasi = e.toString();
      });
    }
  }

  Future<void> _havaDurumuGetir() async {
    if (_yukleniyor) return;

    FocusScope.of(context).unfocus();

    if (_manuel && (il == null || ilce == null)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('İl ve ilçe seçin.')));
      return;
    }

    if (!_manuel && _secilenTarla == null) return;

    setState(() {
      _yukleniyor = true;
      _hata = null;
      _havaDurumu = null;
    });

    try {
      final sonuc = _manuel
          ? await _havaServisi.havaDurumuGetir(il: il!, ilce: ilce)
          : await _havaServisi.tarlaHavaDurumuGetir(_secilenTarla!.tarlaId);

      if (!mounted) return;

      setState(() {
        _havaDurumu = sonuc;
      });
      widget.secildi?.call(sonuc, _manuel ? null : _secilenTarla?.tarlaId);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _hata = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  IconData _havaIkonu(int? kod) {
    if (kod == null) return Icons.cloud_outlined;
    if (kod == 0) return Icons.wb_sunny_rounded;
    if (kod <= 3) return Icons.cloud_rounded;
    if (kod <= 48) return Icons.foggy;
    if (kod <= 67) return Icons.water_drop_rounded;
    if (kod <= 77) return Icons.ac_unit_rounded;
    if (kod <= 82) return Icons.grain_rounded;
    if (kod <= 86) return Icons.ac_unit_rounded;

    return Icons.thunderstorm_rounded;
  }

  String _gunAdi(DateTime tarih) {
    const gunler = [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ];

    return gunler[tarih.weekday - 1];
  }

  String _tarih(DateTime tarih) {
    return '${tarih.day.toString().padLeft(2, '0')}.'
        '${tarih.month.toString().padLeft(2, '0')}.'
        '${tarih.year}';
  }

  String _derece(double? deger) {
    return deger == null ? '—' : '${deger.toStringAsFixed(1)}°';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,
      appBar: AppBar(
        title: const Text('Hava Durumu'),
        actions: [
          IconButton(
            onPressed: _yukleniyor || _tarlalarYukleniyor
                ? null
                : _havaDurumuGetir,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: _tarlalarYukleniyor
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _konumSecimi(),

                  const SizedBox(height: 18),

                  if (_yukleniyor)
                    const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(child: CircularProgressIndicator()),
                    ),

                  if (_hata != null) _hataKarti(),

                  if (_havaDurumu != null) ...[
                    _anlikHavaKarti(_havaDurumu!),

                    const SizedBox(height: 24),

                    _baslik('7 Günlük Tahmin'),

                    const SizedBox(height: 12),

                    _haftalikTahmin(_havaDurumu!),

                    const SizedBox(height: 24),

                    _baslik('Tarımsal Uyarılar'),

                    const SizedBox(height: 12),

                    _uyarilar(_havaDurumu!),

                    const SizedBox(height: 16),

                    const Text(
                      'Hava verileri: Open-Meteo',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  Widget _baslik(String metin) {
    return Text(
      metin,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: UygulamaRenkleri.anaRenk,
      ),
    );
  }

  Widget _konumSecimi() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.location_on_outlined, color: UygulamaRenkleri.anaRenk),
              SizedBox(width: 6),
              Text(
                'Konum Seçimi',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                  color: UygulamaRenkleri.anaRenk,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (_tarlaHatasi != null)
            Text(_tarlaHatasi!, style: const TextStyle(color: Colors.red)),

          if (_tarlalar.isNotEmpty)
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: false, label: Text('Tarlalarım')),
                  ButtonSegment(value: true, label: Text('Manuel')),
                ],
                selected: {_manuel},
                onSelectionChanged: _yukleniyor
                    ? null
                    : (secim) {
                        setState(() {
                          _manuel = secim.first;
                          _havaDurumu = null;
                          _hata = null;
                        });

                        if (!_manuel) {
                          _havaDurumuGetir();
                        }
                      },
              ),
            ),

          const SizedBox(height: 14),

          if (!_manuel)
            DropdownButtonFormField<Tarla>(
              initialValue: _secilenTarla,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: 'Tarla seçiniz',
                prefixIcon: const Icon(Icons.agriculture_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              items: _tarlalar.map((tarla) {
                return DropdownMenuItem<Tarla>(
                  value: tarla,
                  child: Text(
                    '${tarla.tarlaAdi} - ${tarla.il}',
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              }).toList(),
              onChanged: _yukleniyor
                  ? null
                  : (tarla) {
                      if (tarla == null) return;

                      setState(() {
                        _secilenTarla = tarla;
                      });

                      _havaDurumuGetir();
                    },
            ),

          if (_manuel) ...[
            DropdownButtonFormField<String>(
              initialValue: il,
              isExpanded: true,
              menuMaxHeight: 350,
              decoration: const InputDecoration(
                labelText: 'İl',
                prefixIcon: Icon(Icons.location_city_outlined),
                border: OutlineInputBorder(),
              ),
              items: [
                for (final ad in iller.keys)
                  DropdownMenuItem(value: ad, child: Text(ad)),
              ],
              onChanged: _yukleniyor ? null : (v) => sec(v, null),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: ValueKey(il),
              initialValue: ilce,
              isExpanded: true,
              menuMaxHeight: 350,
              decoration: const InputDecoration(
                labelText: 'İlçe',
                prefixIcon: Icon(Icons.place_outlined),
                border: OutlineInputBorder(),
              ),
              hint: Text(il == null ? 'Önce il seçin' : 'İlçe seçin'),
              items: [
                for (final ad in iller[il] ?? const <String>[])
                  DropdownMenuItem(value: ad, child: Text(ad)),
              ],
              onChanged: _yukleniyor || il == null ? null : (v) => sec(il, v),
            ),
            const SizedBox(height: 14),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton.icon(
                onPressed: _yukleniyor || ilce == null
                    ? null
                    : _havaDurumuGetir,
                icon: const Icon(Icons.search),
                label: const Text('Hava Durumunu Getir'),
                style: FilledButton.styleFrom(
                  backgroundColor: UygulamaRenkleri.anaRenk,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _anlikHavaKarti(HavaDurumu veri) {
    final anlik = veri.anlik;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF24658A), Color(0xFF3980A0)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.location_on_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  [veri.il, veri.ilce].whereType<String>().join(' / '),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _derece(anlik.sicaklik),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 60,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Icon(
                _havaIkonu(anlik.havaKodu),
                color: const Color(0xFFFFE6A0),
                size: 76,
              ),
            ],
          ),

          Text(
            'Hissedilen ${_derece(anlik.hissedilenSicaklik)}',
            style: const TextStyle(color: Colors.white, fontSize: 15),
          ),

          const SizedBox(height: 18),

          const Divider(color: Colors.white38),

          const SizedBox(height: 12),

          Wrap(
            spacing: 32,
            runSpacing: 14,
            children: [
              _havaBilgisi(
                Icons.water_drop_outlined,
                'Nem',
                anlik.nem == null ? '—' : '%${anlik.nem}',
              ),
              _havaBilgisi(
                Icons.air_rounded,
                'Rüzgâr',
                anlik.ruzgarHizi == null ? '—' : '${anlik.ruzgarHizi} km/sa',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _havaBilgisi(IconData ikon, String baslik, String deger) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, color: Colors.white, size: 25),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              baslik,
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
            Text(
              deger,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _haftalikTahmin(HavaDurumu veri) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: veri.haftalikTahmin.map((gun) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _gunAdi(gun.tarih),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Text(
                        _tarih(gun.tarih),
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  _havaIkonu(gun.havaKodu),
                  color: UygulamaRenkleri.mavi,
                  size: 24,
                ),

                Expanded(
                  flex: 2,
                  child: Text(
                    gun.yagisIhtimali == null ? '—' : '%${gun.yagisIhtimali}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF286B99),
                      fontSize: 13,
                    ),
                  ),
                ),

                Expanded(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${_derece(gun.minimumSicaklik)}'
                      ' / '
                      '${_derece(gun.maksimumSicaklik)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _uyarilar(HavaDurumu veri) {
    if (veri.uyarilar.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE4F1E3),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Text(
          'Belirlenen eşiklere göre uyarı bulunmuyor.',
          style: TextStyle(color: UygulamaRenkleri.anaRenk),
        ),
      );
    }

    return Column(
      children: veri.uyarilar.map((uyari) {
        final yuksek = uyari.seviye == 'YUKSEK';

        final renk = yuksek ? const Color(0xFFB33A32) : const Color(0xFF996013);

        IconData ikon;

        switch (uyari.tur) {
          case 'DON':
          case 'DUSUK_SICAKLIK':
            ikon = Icons.ac_unit_rounded;
            break;

          case 'ASIRI_SICAKLIK':
            ikon = Icons.wb_sunny_rounded;
            break;

          default:
            ikon = Icons.water_drop_outlined;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: yuksek ? const Color(0xFFFCEAE7) : const Color(0xFFFFF3DB),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(ikon, color: renk, size: 25),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      uyari.baslik,
                      style: TextStyle(
                        color: renk,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      _tarih(uyari.tarih),
                      style: TextStyle(color: renk, fontSize: 12),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      uyari.mesaj,
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _hataKarti() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFCEAE7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 36),
          const SizedBox(height: 10),
          Text(_hata!, textAlign: TextAlign.center),
          const SizedBox(height: 10),
          TextButton(
            onPressed: _havaDurumuGetir,
            child: const Text('Tekrar Dene'),
          ),
        ],
      ),
    );
  }
}
