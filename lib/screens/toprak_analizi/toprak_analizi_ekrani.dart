import 'package:flutter/material.dart';

import '../../utils/renkler.dart';
import '../../models/toprak_analizi/toprak_verisi.dart';
import '../../models/toprak_analizi/mahsul_tahmin_sonucu.dart';
import '../../services/toprak_analizi/mahsul_api_servisi.dart';
import 'toprak_analizi_sonuc_ekrani.dart';

class ToprakAnaliziEkrani extends StatefulWidget {
  const ToprakAnaliziEkrani({super.key});

  @override
  State<ToprakAnaliziEkrani> createState() =>
      _ToprakAnaliziEkraniState();
}

class _ToprakAnaliziEkraniState
    extends State<ToprakAnaliziEkrani> {

  final _formAnahtari = GlobalKey<FormState>();

  final _azot = TextEditingController();
  final _fosfor = TextEditingController();
  final _potasyum = TextEditingController();
  final _ph = TextEditingController();
  final _sicaklik = TextEditingController();
  final _nem = TextEditingController();
  final _yagis = TextEditingController();

  final _mahsulServisi = MahsulApiServisi();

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

  // Backend sunucusunun durumunu kontrol eder.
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

  // Girilen metni sayisal degere donusturur.
  double sayiyaDonustur(
    TextEditingController kontrolcu,
  ) {
    return double.parse(
      kontrolcu.text.trim().replaceAll(',', '.'),
    );
  }

  // Toprak ve iklim verilerini analiz eder.
  Future<void> analizEt() async {

    if (_analizYapiliyor) return;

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
          await _mahsulServisi.mahsulTahminiYap(
        toprakVerisi,
      );

      if (!mounted) return;

      setState(() {
        _sunucuBagli = true;
      });

      analizSonucunuGoster(sonuc);

    } catch (hata) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            hata.toString().replaceFirst(
              'Exception: ',
              '',
            ),
          ),
          backgroundColor: Colors.red.shade700,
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

  // Analiz sonuc ekranina gecis
void analizSonucunuGoster(
  MahsulTahminSonucu sonuc,
) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => ToprakAnaliziSonucEkrani(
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

  // Sunucu baglanti durumu karti
  Widget baglantiDurumuKarti() {

    final Color durumRengi = _baglantiKontrolEdiliyor
        ? Colors.orange
        : _sunucuBagli
            ? UygulamaRenkleri.anaRenk
            : Colors.red.shade700;

    final String baslik = _baglantiKontrolEdiliyor
        ? 'Bağlantı kontrol ediliyor...'
        : _sunucuBagli
            ? 'Analiz sistemi hazır'
            : 'Sunucuya bağlanılamadı';

    final String aciklama = _baglantiKontrolEdiliyor
        ? 'Lütfen bekleyiniz.'
        : _sunucuBagli
            ? 'Sunucu bağlantısı başarılı.'
            : 'Python sunucusunu kontrol ediniz.';

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: durumRengi.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: durumRengi.withValues(alpha: 0.20),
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

            color: durumRengi,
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
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: durumRengi,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  aciklama,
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

            onPressed: _baglantiKontrolEdiliyor ||
                    _analizYapiliyor
                ? null
                : sunucuBaglantisiniKontrolEt,

            icon: Icon(
              Icons.refresh,
              color: durumRengi,
            ),
          ),
        ],
      ),
    );
  }

  // Bolum basliklari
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
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: UygulamaRenkleri.anaRenk,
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
        title: const Text('Toprak Analizi'),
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
                        Icons.eco_outlined,
                        color: Colors.white,
                        size: 38,
                      ),

                      SizedBox(height: 12),

                      Text(
                        'Toprağınızı Tanıyın',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 8),

                      Text(
                        'Toprak ve iklim değerlerinizi '
                        'girerek yapay zekâ destekli '
                        'mahsul önerileri alın.',

                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),

                      SizedBox(height: 14),

                      Row(
                        children: [

                          Icon(
                            Icons.psychology_outlined,
                            color: Colors.white70,
                            size: 19,
                          ),

                          SizedBox(width: 6),

                          Expanded(
                            child: Text(
                              'Random Forest destekli analiz',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                baglantiDurumuKarti(),

                const SizedBox(height: 26),

                // Toprak bilgileri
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

                // Iklim bilgileri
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

                // Analiz butonu
                SizedBox(
                  width: double.infinity,
                  height: 56,

                  child: ElevatedButton.icon(

                    onPressed: _analizYapiliyor ||
                            _baglantiKontrolEdiliyor
                        ? null
                        : analizEt,

                    icon: _analizYapiliyor
                        ? const SizedBox(
                            width: 21,
                            height: 21,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.analytics_outlined,
                          ),

                    label: Text(
                      _analizYapiliyor
                          ? 'Analiz Yapılıyor...'
                          : 'Toprağı Analiz Et',

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: anaRenk,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: anaRenk
                          .withValues(alpha: 0.60),
                      disabledForegroundColor:
                          Colors.white,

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