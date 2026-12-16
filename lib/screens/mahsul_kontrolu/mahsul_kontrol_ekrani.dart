import 'package:flutter/material.dart';

import '../../utils/renkler.dart';
import '../../utils/mahsul_bilgileri.dart';
import '../../models/toprak_analizi/toprak_verisi.dart';
import '../../models/toprak_analizi/mahsul_degerlendirme_sonucu.dart';
import '../../services/toprak_analizi/mahsul_api_servisi.dart';
import 'mahsul_kontrol_sonuc_ekrani.dart';

class MahsulKontrolEkrani extends StatefulWidget {
  const MahsulKontrolEkrani({super.key});

  @override
  State<MahsulKontrolEkrani> createState() =>
      _MahsulKontrolEkraniState();
}

class _MahsulKontrolEkraniState
    extends State<MahsulKontrolEkrani> {

  final _formAnahtari = GlobalKey<FormState>();

  final _azot = TextEditingController();
  final _fosfor = TextEditingController();
  final _potasyum = TextEditingController();
  final _ph = TextEditingController();
  final _sicaklik = TextEditingController();
  final _nem = TextEditingController();
  final _yagis = TextEditingController();

  final _mahsulServisi = MahsulApiServisi();

  String? _secilenMahsul;

  bool _sunucuBagli = false;
  bool _baglantiKontrolEdiliyor = true;
  bool _analizYapiliyor = false;

  @override
  void initState() {
    super.initState();
    sunucuBaglantisiniKontrolEt();
  }

  @override
  void dispose() {
    _azot.dispose();
    _fosfor.dispose();
    _potasyum.dispose();
    _ph.dispose();
    _sicaklik.dispose();
    _nem.dispose();
    _yagis.dispose();
    super.dispose();
  }

  // Sunucu durumunu kontrol eder.
  Future<void> sunucuBaglantisiniKontrolEt() async {
    setState(() {
      _baglantiKontrolEdiliyor = true;
    });

    final sonuc = await _mahsulServisi.sunucuKontrolu();

    if (!mounted) return;

    setState(() {
      _sunucuBagli = sonuc;
      _baglantiKontrolEdiliyor = false;
    });
  }

  // Girilen metni sayiya donusturur.
  double sayiyaDonustur(
    TextEditingController kontrolcu,
  ) {
    return double.parse(
      kontrolcu.text.trim().replaceAll(',', '.'),
    );
  }

  // Mahsul gorselini getirir.
  Widget mahsulGorseli(
    String mahsulAdi, {
    double boyut = 55,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: boyut,
        height: boyut,

        child: Image.asset(
          'assets/images/mahsuller/$mahsulAdi.jpg',

          fit: BoxFit.cover,

          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFFE5EFDE),
              child: const Icon(
                Icons.eco_outlined,
                color: UygulamaRenkleri.anaRenk,
              ),
            );
          },
        ),
      ),
    );
  }

  // Fotografli mahsul secim penceresi
  Future<void> mahsulSec() async {
    FocusScope.of(context).unfocus();

    final secim = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF5F7F2),

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),

      builder: (sheetContext) {
        final mahsuller =
            MahsulBilgileri.mahsulIsimleri.entries.toList();

        return SafeArea(
          child: FractionallySizedBox(
            heightFactor: 0.80,

            child: Column(
              children: [

                const SizedBox(height: 12),

                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Mahsul Seçiniz',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: UygulamaRenkleri.anaRenk,
                  ),
                ),

                const SizedBox(height: 6),

                const Text(
                  'Eklemek istediğiniz mahsulü seçin.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF68766A),
                  ),
                ),

                const SizedBox(height: 16),

                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),

                    itemCount: mahsuller.length,

                    separatorBuilder: (context, index) {
                      return const SizedBox(height: 8);
                    },

                    itemBuilder: (context, index) {
                      final mahsul = mahsuller[index];

                      final secili =
                          _secilenMahsul == mahsul.key;

                      return Material(
                        color: secili
                            ? const Color(0xFFE5EFDE)
                            : Colors.white,

                        borderRadius:
                            BorderRadius.circular(14),

                        clipBehavior: Clip.antiAlias,

                        child: ListTile(
                          contentPadding:
                              const EdgeInsets.all(10),

                          leading: mahsulGorseli(
                            mahsul.key,
                          ),

                          title: Text(
                            mahsul.value,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          trailing: Icon(
                            secili
                                ? Icons.check_circle
                                : Icons.chevron_right,

                            color: UygulamaRenkleri.anaRenk,
                          ),

                          onTap: () {
                            Navigator.pop(
                              sheetContext,
                              mahsul.key,
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || secim == null) return;

    setState(() {
      _secilenMahsul = secim;
    });
  }

  // Secilen mahsulu API ile degerlendirir.
  Future<void> mahsuluDegerlendir() async {
    if (_analizYapiliyor) return;

    final secilenMahsul = _secilenMahsul;

    if (secilenMahsul == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lütfen eklemek istediğiniz mahsulü seçiniz.',
          ),
        ),
      );
      return;
    }

    if (!_formAnahtari.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _analizYapiliyor = true;
    });

    try {
      final toprakVerisi = ToprakVerisi(
        azot: sayiyaDonustur(_azot),
        fosfor: sayiyaDonustur(_fosfor),
        potasyum: sayiyaDonustur(_potasyum),
        sicaklik: sayiyaDonustur(_sicaklik),
        nem: sayiyaDonustur(_nem),
        ph: sayiyaDonustur(_ph),
        yagis: sayiyaDonustur(_yagis),
      );

      final sonuc =
          await _mahsulServisi.mahsulDegerlendir(
        toprakVerisi,
        secilenMahsul,
      );

      if (!mounted) return;

      setState(() {
        _sunucuBagli = true;
      });

      sonucGoster(sonuc);

    } catch (hata) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,

          content: Text(
            hata.toString().replaceFirst(
              'Exception: ',
              '',
            ),
          ),
        ),
      );

    } finally {
      if (mounted) {
        setState(() {
          _analizYapiliyor = false;
        });
      }
    }
  }

// Mahsul degerlendirme sonuc ekranina gecis
void sonucGoster(
  MahsulDegerlendirmeSonucu sonuc,
) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => MahsulKontrolSonucEkrani(
        sonuc: sonuc,
      ),
    ),
  );
}

  // Ortak veri giris alani
  Widget veriAlani({
    required String baslik,
    required String ipucu,
    required IconData ikon,
    required TextEditingController kontrolcu,
    double? maksimum,
    bool negatifOlabilir = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),

      child: TextFormField(
        controller: kontrolcu,
        enabled: !_analizYapiliyor,

        keyboardType: TextInputType.numberWithOptions(
          decimal: true,
          signed: negatifOlabilir,
        ),

        decoration: InputDecoration(
          labelText: baslik,
          hintText: ipucu,

          prefixIcon: Icon(
            ikon,
            color: UygulamaRenkleri.anaRenk,
            size: 22,
          ),

          filled: true,
          fillColor: Colors.white,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 18,
          ),

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFDCE5D9),
            ),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: UygulamaRenkleri.anaRenk,
              width: 1.6,
            ),
          ),
        ),

        validator: (deger) {
          if (deger == null || deger.trim().isEmpty) {
            return 'Bu alan zorunludur.';
          }

          final sayi = double.tryParse(
            deger.trim().replaceAll(',', '.'),
          );

          if (sayi == null || !sayi.isFinite) {
            return 'Geçersiz değer.';
          }

          if (!negatifOlabilir && sayi < 0) {
            return 'Negatif olamaz.';
          }

          if (maksimum != null && sayi > maksimum) {
            return 'En fazla $maksimum olabilir.';
          }

          return null;
        },
      ),
    );
  }

  // Mahsul secim karti
  Widget mahsulSecimKarti() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _analizYapiliyor ? null : mahsulSec,

        child: Container(
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFDCE5D9),
            ),
          ),

          child: Row(
            children: [

              if (_secilenMahsul != null)
                mahsulGorseli(
                  _secilenMahsul!,
                  boyut: 65,
                )
              else
                Container(
                  width: 65,
                  height: 65,

                  decoration: BoxDecoration(
                    color: const Color(0xFFE5EFDE),
                    borderRadius:
                        BorderRadius.circular(12),
                  ),

                  child: const Icon(
                    Icons.eco_outlined,
                    size: 30,
                    color: UygulamaRenkleri.anaRenk,
                  ),
                ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Ekilecek mahsul',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF68766A),
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      _secilenMahsul == null
                          ? 'Mahsul seçiniz'
                          : MahsulBilgileri.turkceIsim(
                              _secilenMahsul!,
                            ),

                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: UygulamaRenkleri.anaRenk,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.keyboard_arrow_down,
                color: UygulamaRenkleri.anaRenk,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Baglanti durum karti
  Widget baglantiDurumuKarti() {
    final renk = _baglantiKontrolEdiliyor
        ? Colors.orange
        : _sunucuBagli
            ? UygulamaRenkleri.anaRenk
            : Colors.red.shade700;

    final baslik = _baglantiKontrolEdiliyor
        ? 'Bağlantı kontrol ediliyor...'
        : _sunucuBagli
            ? 'Analiz sistemi hazır'
            : 'Sunucuya bağlanılamadı';

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: renk.withValues(alpha: 0.20),
        ),
      ),

      child: Row(
        children: [
          Icon(
            _baglantiKontrolEdiliyor
                ? Icons.sync
                : _sunucuBagli
                    ? Icons.check_circle_outline
                    : Icons.wifi_off_rounded,

            color: renk,
            size: 28,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  baslik,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: renk,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  _baglantiKontrolEdiliyor
                      ? 'Lütfen bekleyiniz.'
                      : _sunucuBagli
                          ? 'Sunucu bağlantısı başarılı.'
                          : 'Python sunucusunu kontrol ediniz.',

                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF68766A),
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Bağlantıyı yenile',

            onPressed:
                _baglantiKontrolEdiliyor ||
                        _analizYapiliyor
                    ? null
                    : sunucuBaglantisiniKontrolEt,

            icon: Icon(Icons.refresh, color: renk),
          ),
        ],
      ),
    );
  }

  Widget bolumBasligi(
    String baslik,
    IconData ikon,
  ) {
    return Row(
      children: [
        Icon(
          ikon,
          color: UygulamaRenkleri.anaRenk,
          size: 24,
        ),

        const SizedBox(width: 8),

        Text(
          baslik,
          style: const TextStyle(
            color: UygulamaRenkleri.anaRenk,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    const anaRenk = UygulamaRenkleri.anaRenk;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F2),

      appBar: AppBar(
        title: const Text('Mahsul Kontrolü'),
        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formAnahtari,

            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                // Bilgilendirme karti
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),

                  decoration: BoxDecoration(
                    color: anaRenk,
                    borderRadius:
                        BorderRadius.circular(20),
                  ),

                  child: const Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: Colors.white,
                        size: 38,
                      ),

                      SizedBox(height: 12),

                      Text(
                        'Doğru Mahsul, Verimli Toprak',

                        style: TextStyle(
                          fontSize: 23,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 8),

                      Text(
                        'Eklemek istediğiniz mahsulü seçin, '
                        'toprak ve iklim koşullarınızı '
                        'yapay zekâ ile değerlendirin.',

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: 14),

                      Text(
                        'Random Forest destekli değerlendirme',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                baglantiDurumuKarti(),

                const SizedBox(height: 26),

                bolumBasligi(
                  'Ekilecek Mahsul',
                  Icons.eco_outlined,
                ),

                const SizedBox(height: 14),

                mahsulSecimKarti(),

                const SizedBox(height: 26),

                bolumBasligi(
                  'Toprak Bilgileri',
                  Icons.science_outlined,
                ),

                const SizedBox(height: 16),

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Expanded(
                      child: veriAlani(
                        baslik: 'Azot (N)',
                        ipucu: 'Örn: 90',
                        ikon: Icons.science_outlined,
                        kontrolcu: _azot,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: veriAlani(
                        baslik: 'Fosfor (P)',
                        ipucu: 'Örn: 42',
                        ikon: Icons.science_outlined,
                        kontrolcu: _fosfor,
                      ),
                    ),
                  ],
                ),

                Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Expanded(
                      child: veriAlani(
                        baslik: 'Potasyum (K)',
                        ipucu: 'Örn: 43',
                        ikon: Icons.science_outlined,
                        kontrolcu: _potasyum,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: veriAlani(
                        baslik: 'Toprak pH',
                        ipucu: '0 - 14',
                        ikon: Icons.biotech_outlined,
                        kontrolcu: _ph,
                        maksimum: 14,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                bolumBasligi(
                  'İklim Bilgileri',
                  Icons.cloud_outlined,
                ),

                const SizedBox(height: 16),

                veriAlani(
                  baslik: 'Sıcaklık (°C)',
                  ipucu: 'Örn: 20,87',
                  ikon: Icons.thermostat_outlined,
                  kontrolcu: _sicaklik,
                  negatifOlabilir: true,
                ),

                veriAlani(
                  baslik: 'Bağıl hava nemi (%)',
                  ipucu: '0 - 100',
                  ikon: Icons.water_drop_outlined,
                  kontrolcu: _nem,
                  maksimum: 100,
                ),

                veriAlani(
                  baslik: 'Yağış miktarı (mm)',
                  ipucu: 'Örn: 202,93',
                  ikon: Icons.grain,
                  kontrolcu: _yagis,
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 56,

                  child: ElevatedButton.icon(
                    onPressed:
                        _analizYapiliyor ||
                                _baglantiKontrolEdiliyor
                            ? null
                            : mahsuluDegerlendir,

                    icon: _analizYapiliyor
                        ? const SizedBox(
                            width: 21,
                            height: 21,

                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.5,
                            ),
                          )

                        : const Icon(
                            Icons.verified_user_outlined,
                          ),

                    label: Text(
                      _analizYapiliyor
                          ? 'Değerlendiriliyor...'
                          : 'Mahsulü Değerlendir',

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: anaRenk,
                      foregroundColor: Colors.white,

                      disabledBackgroundColor:
                          anaRenk.withValues(alpha: 0.60),

                      disabledForegroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                const Center(
                  child: Text(
                    '7 özellik • 22 mahsul sınıfı',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF68766A),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}