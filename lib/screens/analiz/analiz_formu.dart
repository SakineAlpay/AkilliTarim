import 'package:material_ui/material_ui.dart';

import '../../utils/renkler.dart';
import '../../utils/mahsul_bilgileri.dart';

import '../../models/toprak_analizi/toprak_verisi.dart';
import '../../services/toprak_analizi/mahsul_api_servisi.dart';

import '../../widgets/analiz/tarla_secim_alani.dart';

import '../toprak_analizi/toprak_analizi_sonuc_ekrani.dart';
import '../mahsul_kontrolu/mahsul_kontrol_sonuc_ekrani.dart';

class AnalizFormu extends StatefulWidget {
  final bool mahsulKontrolu;

  const AnalizFormu({super.key, required this.mahsulKontrolu});

  @override
  State<AnalizFormu> createState() => _AnalizFormuState();
}

class _AnalizFormuState extends State<AnalizFormu> {
  static const _anaRenk = UygulamaRenkleri.anaRenk;

  static const _arkaPlan = Color(0xFFF5F7F2);

  final _formAnahtari = GlobalKey<FormState>();

  final _azot = TextEditingController();
  final _fosfor = TextEditingController();
  final _potasyum = TextEditingController();
  final _ph = TextEditingController();
  final _sicaklik = TextEditingController();
  final _nem = TextEditingController();
  final _yagis = TextEditingController();

  final _mahsulServisi = MahsulApiServisi();

  int? _secilenTarlaId;
  String? _secilenMahsul;

  bool _sunucuBagli = false;
  bool _baglantiKontrolEdiliyor = true;
  bool _analizYapiliyor = false;

  bool get _mahsulKontrolu => widget.mahsulKontrolu;

  @override
  void initState() {
    super.initState();

    _sunucuKontrolEt();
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

  // ============================================
  // SUNUCU BAGLANTISINI KONTROL ET
  // ============================================

  Future<void> _sunucuKontrolEt() async {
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

  double _sayiyaDonustur(TextEditingController kontrolcu) {
    return double.parse(kontrolcu.text.trim().replaceAll(',', '.'));
  }

  // ============================================
  // ANALIZ YAP VE VERITABANINA KAYDET
  // ============================================

  Future<void> _analizEt() async {
    if (_analizYapiliyor) return;

    if (_mahsulKontrolu && _secilenMahsul == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen değerlendirmek istediğiniz mahsulü seçiniz.'),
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
        azot: _sayiyaDonustur(_azot),
        fosfor: _sayiyaDonustur(_fosfor),
        potasyum: _sayiyaDonustur(_potasyum),
        sicaklik: _sayiyaDonustur(_sicaklik),
        nem: _sayiyaDonustur(_nem),
        ph: _sayiyaDonustur(_ph),
        yagis: _sayiyaDonustur(_yagis),
      );

      if (_mahsulKontrolu) {
        final sonuc = await _mahsulServisi.mahsulDegerlendir(
          toprakVerisi,
          _secilenMahsul!,
          tarlaId: _secilenTarlaId,
        );

        if (!mounted) return;

        setState(() {
          _sunucuBagli = true;
        });

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MahsulKontrolSonucEkrani(sonuc: sonuc),
          ),
        );
      } else {
        final sonuc = await _mahsulServisi.mahsulTahminiYap(
          toprakVerisi,
          tarlaId: _secilenTarlaId,
        );

        if (!mounted) return;

        setState(() {
          _sunucuBagli = true;
        });

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ToprakAnaliziSonucEkrani(sonuc: sonuc),
          ),
        );
      }
    } catch (hata) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(hata.toString().replaceFirst('Exception: ', '')),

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

  // ============================================
  // MAHSUL GORSELI
  // ============================================

  Widget _mahsulGorseli(String mahsul, {double boyut = 55}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),

      child: SizedBox(
        width: boyut,
        height: boyut,

        child: Image.asset(
          'assets/images/mahsuller/$mahsul.jpg',
          fit: BoxFit.cover,

          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFFE5EFDE),

              child: const Icon(Icons.eco_outlined, color: _anaRenk),
            );
          },
        ),
      ),
    );
  }

  // ============================================
  // FOTOGRAFLI MAHSUL SECIM PENCERESI
  // ============================================

  Future<void> _mahsulSec() async {
    if (_analizYapiliyor) return;

    FocusScope.of(context).unfocus();

    final secim = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: _arkaPlan,

      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),

      builder: (sheetContext) {
        final mahsuller = MahsulBilgileri.mahsulIsimleri.entries.toList();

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
                    color: _anaRenk,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 6),

                const Text('Ekmek istediğiniz mahsulü seçin.'),

                const SizedBox(height: 16),

                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),

                    itemCount: mahsuller.length,

                    separatorBuilder: (_, index) => const SizedBox(height: 8),

                    itemBuilder: (context, index) {
                      final mahsul = mahsuller[index];

                      final secili = _secilenMahsul == mahsul.key;

                      return Material(
                        color: secili ? const Color(0xFFE5EFDE) : Colors.white,

                        borderRadius: BorderRadius.circular(14),
                        clipBehavior: Clip.antiAlias,

                        child: ListTile(
                          contentPadding: const EdgeInsets.all(10),

                          leading: _mahsulGorseli(mahsul.key),

                          title: Text(
                            mahsul.value,

                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),

                          trailing: Icon(
                            secili ? Icons.check_circle : Icons.chevron_right,
                            color: _anaRenk,
                          ),

                          onTap: () {
                            Navigator.pop(sheetContext, mahsul.key);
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

  // ============================================
  // MAHSUL SECIM KARTI
  // ============================================

  Widget _mahsulSecimKarti() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: _analizYapiliyor ? null : _mahsulSec,

        child: Container(
          padding: const EdgeInsets.all(14),

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),

            border: Border.all(color: const Color(0xFFDCE5D9)),
          ),

          child: Row(
            children: [
              if (_secilenMahsul != null)
                _mahsulGorseli(_secilenMahsul!, boyut: 65)
              else
                Container(
                  width: 65,
                  height: 65,

                  decoration: BoxDecoration(
                    color: const Color(0xFFE5EFDE),
                    borderRadius: BorderRadius.circular(12),
                  ),

                  child: const Icon(
                    Icons.eco_outlined,
                    size: 30,
                    color: _anaRenk,
                  ),
                ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    const Text(
                      'Ekilecek mahsul',

                      style: TextStyle(fontSize: 12, color: Color(0xFF68766A)),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      _secilenMahsul == null
                          ? 'Mahsul seçiniz'
                          : MahsulBilgileri.turkceIsim(_secilenMahsul!),

                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: _anaRenk,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(Icons.keyboard_arrow_down, color: _anaRenk),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================
  // ORTAK VERI GIRIS ALANI
  // ============================================

  Widget _veriAlani({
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

          prefixIcon: Icon(ikon, color: _anaRenk, size: 22),

          filled: true,
          fillColor: Colors.white,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 18,
          ),

          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),

          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),

            borderSide: const BorderSide(color: Color(0xFFDCE5D9)),
          ),

          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),

            borderSide: const BorderSide(color: _anaRenk, width: 1.6),
          ),
        ),

        validator: (deger) {
          if (deger == null || deger.trim().isEmpty) {
            return 'Bu alan zorunludur.';
          }

          final sayi = double.tryParse(deger.trim().replaceAll(',', '.'));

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

  // ============================================
  // BILGILENDIRME KARTI
  // ============================================

  Widget _bilgilendirmeKarti() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: _anaRenk,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            _mahsulKontrolu ? Icons.verified_user_outlined : Icons.eco_outlined,

            color: Colors.white,
            size: 38,
          ),

          const SizedBox(height: 12),

          Text(
            _mahsulKontrolu
                ? 'Doğru Mahsul, Verimli Toprak'
                : 'Toprağınızı Tanıyın',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            _mahsulKontrolu
                ? 'Mahsulünüzü seçin, toprak ve iklim '
                      'koşullarınızı yapay zekâ ile değerlendirin.'
                : 'Toprak ve iklim değerlerinizi girerek '
                      'yapay zekâ destekli mahsul önerileri alın.',

            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 14),

          const Row(
            children: [
              Icon(Icons.psychology_outlined, color: Colors.white70, size: 19),

              SizedBox(width: 6),

              Expanded(
                child: Text(
                  'Random Forest destekli analiz',

                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================
  // BAGLANTI DURUMU
  // ============================================

  Widget _baglantiDurumuKarti() {
    final renk = _baglantiKontrolEdiliyor
        ? Colors.orange
        : _sunucuBagli
        ? _anaRenk
        : Colors.red.shade700;

    return Container(
      padding: const EdgeInsets.all(14),

      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.09),

        borderRadius: BorderRadius.circular(14),

        border: Border.all(color: renk.withValues(alpha: 0.20)),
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
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  _baglantiKontrolEdiliyor
                      ? 'Bağlantı kontrol ediliyor...'
                      : _sunucuBagli
                      ? 'Analiz sistemi hazır'
                      : 'Sunucuya bağlanılamadı',

                  style: TextStyle(color: renk, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 5),

                Text(
                  _baglantiKontrolEdiliyor
                      ? 'Lütfen bekleyiniz.'
                      : _sunucuBagli
                      ? 'Sunucu bağlantısı başarılı.'
                      : 'Python sunucusunu kontrol ediniz.',

                  style: const TextStyle(
                    color: Color(0xFF68766A),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            tooltip: 'Bağlantıyı yenile',

            onPressed: _baglantiKontrolEdiliyor || _analizYapiliyor
                ? null
                : _sunucuKontrolEt,

            icon: Icon(Icons.refresh, color: renk),
          ),
        ],
      ),
    );
  }

  Widget _bolumBasligi(String baslik, IconData ikon) {
    return Row(
      children: [
        Icon(ikon, color: _anaRenk, size: 24),

        const SizedBox(width: 8),

        Expanded(
          child: Text(
            baslik,

            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: _anaRenk,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================
  // ANALIZ EKRANI
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _arkaPlan,

      appBar: AppBar(
        title: Text(_mahsulKontrolu ? 'Mahsul Kontrolü' : 'Toprak Analizi'),

        centerTitle: true,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Form(
            key: _formAnahtari,

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                _bilgilendirmeKarti(),

                const SizedBox(height: 16),

                _baglantiDurumuKarti(),

                const SizedBox(height: 26),

                _bolumBasligi('Tarla Bilgisi', Icons.agriculture_outlined),

                const SizedBox(height: 14),

                TarlaSecimAlani(
                  seciliTarlaId: _secilenTarlaId,
                  etkin: !_analizYapiliyor,

                  onChanged: (deger) {
                    setState(() {
                      _secilenTarlaId = deger;
                    });
                  },
                ),

                if (_mahsulKontrolu) ...[
                  const SizedBox(height: 26),

                  _bolumBasligi('Ekilecek Mahsul', Icons.eco_outlined),

                  const SizedBox(height: 14),

                  _mahsulSecimKarti(),
                ],

                const SizedBox(height: 26),

                _bolumBasligi('Toprak Bilgileri', Icons.science_outlined),

                const SizedBox(height: 16),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Expanded(
                      child: _veriAlani(
                        baslik: 'Azot (N)',
                        ipucu: 'Örn: 90',
                        ikon: Icons.science_outlined,
                        kontrolcu: _azot,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _veriAlani(
                        baslik: 'Fosfor (P)',
                        ipucu: 'Örn: 42',
                        ikon: Icons.science_outlined,
                        kontrolcu: _fosfor,
                      ),
                    ),
                  ],
                ),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Expanded(
                      child: _veriAlani(
                        baslik: 'Potasyum (K)',
                        ipucu: 'Örn: 43',
                        ikon: Icons.science_outlined,
                        kontrolcu: _potasyum,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: _veriAlani(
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

                _bolumBasligi('İklim Bilgileri', Icons.cloud_outlined),

                const SizedBox(height: 16),

                _veriAlani(
                  baslik: 'Sıcaklık (°C)',
                  ipucu: 'Örn: 20,87',
                  ikon: Icons.thermostat_outlined,
                  kontrolcu: _sicaklik,
                  negatifOlabilir: true,
                ),

                _veriAlani(
                  baslik: 'Bağıl hava nemi (%)',
                  ipucu: '0 - 100',
                  ikon: Icons.water_drop_outlined,
                  kontrolcu: _nem,
                  maksimum: 100,
                ),

                _veriAlani(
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
                    onPressed: _analizYapiliyor || _baglantiKontrolEdiliyor
                        ? null
                        : _analizEt,

                    icon: _analizYapiliyor
                        ? const SizedBox(
                            width: 21,
                            height: 21,

                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            _mahsulKontrolu
                                ? Icons.verified_user_outlined
                                : Icons.analytics_outlined,
                          ),

                    label: Text(
                      _analizYapiliyor
                          ? 'Analiz Yapılıyor...'
                          : _mahsulKontrolu
                          ? 'Mahsulü Değerlendir'
                          : 'Toprağı Analiz Et',

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    style: ElevatedButton.styleFrom(
                      backgroundColor: _anaRenk,
                      foregroundColor: Colors.white,

                      disabledBackgroundColor: _anaRenk.withValues(alpha: 0.60),

                      disabledForegroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                const Center(
                  child: Text(
                    'Tamamlanan analizler geçmişinize kaydedilir.',

                    textAlign: TextAlign.center,

                    style: TextStyle(fontSize: 12, color: Color(0xFF68766A)),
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
