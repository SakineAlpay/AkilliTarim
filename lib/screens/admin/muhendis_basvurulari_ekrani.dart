import 'package:flutter/material.dart';

import '../../models/admin/muhendis_basvurusu.dart';
import '../../services/admin/admin_api_servisi.dart';
import '../../services/kimlik/kimlik_api_servisi.dart';
import '../../utils/renkler.dart';

class MuhendisBasvurulariEkrani extends StatefulWidget {
  const MuhendisBasvurulariEkrani({super.key});

  @override
  State<MuhendisBasvurulariEkrani> createState() =>
      _MuhendisBasvurulariEkraniState();
}

class _MuhendisBasvurulariEkraniState
    extends State<MuhendisBasvurulariEkrani> {

  final _apiServisi = AdminApiServisi();

  List<MuhendisBasvurusu> _basvurular = [];

  String? _secilenDurum = 'bekliyor';
  String? _hataMesaji;

  bool _yukleniyor = true;
  bool _islemYapiliyor = false;

  static const _uyariRengi = Color(0xFFD5A34F);
  static const _hataRengi = Color(0xFFC94C4C);

  @override
  void initState() {
    super.initState();
    _basvurulariGetir();
  }

  // ============================================
  // BASVURULARI GETIR
  // ============================================

  Future<void> _basvurulariGetir() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final sonuc =
          await _apiServisi.muhendisBasvurulariniGetir(
        onayDurumu: _secilenDurum,
      );

      if (!mounted) return;

      setState(() {
        _basvurular = sonuc;
      });

    } on KimlikApiHatasi catch (hata) {

      if (!mounted) return;

      setState(() {
        _hataMesaji = hata.mesaj;
      });

    } catch (_) {

      if (!mounted) return;

      setState(() {
        _hataMesaji = 'Başvurular yüklenemedi.';
      });

    } finally {

      if (mounted) {
        setState(() {
          _yukleniyor = false;
        });
      }
    }
  }

  // ============================================
  // ONAYLAMA ISLEMI
  // ============================================

  Future<void> _onayla(
    MuhendisBasvurusu basvuru,
  ) async {

    if (_islemYapiliyor || _yukleniyor) return;

    final onay = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.verified_user_outlined,
            size: 48,
            color: UygulamaRenkleri.anaRenk,
          ),

          title: const Text('Başvuruyu Onayla'),

          content: Text(
            '${basvuru.tamAd} isimli mühendisin '
            'başvurusunu onaylamak istiyor musunuz?\n\n'
            'Onaylanan mühendis sisteme giriş yapabilecektir.',
          ),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Vazgeç'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Onayla'),
            ),
          ],
        );
      },
    );

    if (!mounted || onay != true) return;

    await _islemiGerceklestir(
      () => _apiServisi.muhendisOnayla(
        basvuru.kullaniciId,
      ),
    );
  }

  // ============================================
  // REDDETME ISLEMI
  // ============================================

  Future<void> _reddet(
    MuhendisBasvurusu basvuru,
  ) async {

    if (_islemYapiliyor || _yukleniyor) return;

    final redNedeni = await showDialog<String>(
      context: context,
      builder: (_) => _RetNedeniPenceresi(
        muhendisAdi: basvuru.tamAd,
      ),
    );

    if (!mounted || redNedeni == null) return;

    await _islemiGerceklestir(
      () => _apiServisi.muhendisReddet(
        muhendisId: basvuru.kullaniciId,
        redNedeni: redNedeni,
      ),
    );
  }

  // ============================================
  // ORTAK ISLEM YONETIMI
  // ============================================

  Future<void> _islemiGerceklestir(
    Future<String> Function() islem,
  ) async {

    if (_islemYapiliyor) return;

    setState(() {
      _islemYapiliyor = true;
    });

    try {
      final mesaj = await islem();

      if (!mounted) return;

      _mesajGoster(mesaj);

      await _basvurulariGetir();

    } on KimlikApiHatasi catch (hata) {

      if (!mounted) return;

      _mesajGoster(
        hata.mesaj,
        hataMi: true,
      );

    } catch (_) {

      if (!mounted) return;

      _mesajGoster(
        'İşlem gerçekleştirilemedi.',
        hataMi: true,
      );

    } finally {

      if (mounted) {
        setState(() {
          _islemYapiliyor = false;
        });
      }
    }
  }

  void _mesajGoster(
    String mesaj, {
    bool hataMi = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mesaj),
        backgroundColor: hataMi
            ? _hataRengi
            : UygulamaRenkleri.anaRenk,
      ),
    );
  }

  // ============================================
  // ANA EKRAN
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,

      appBar: AppBar(
        title: const Text('Mühendis Başvuruları'),

        actions: [
          IconButton(
            onPressed: _yukleniyor || _islemYapiliyor
                ? null
                : _basvurulariGetir,
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: SafeArea(
        top: false,

        child: Column(
          children: [
            _baslikKarti(),

            _filtreAlani(),

            if (_islemYapiliyor)
              const LinearProgressIndicator(),

            Expanded(
              child: _icerigiGetir(),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // BASLIK KARTI
  // ============================================

  Widget _baslikKarti() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF205B39),
            Color(0xFF4F8758),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),

      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            Icons.fact_check_outlined,
            size: 42,
            color: Colors.white,
          ),

          SizedBox(height: 12),

          Text(
            'Başvuru Yönetimi',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Ziraat mühendisi başvurularını inceleyin '
            've uygun hesapların erişimini onaylayın.',
            style: TextStyle(
              color: Colors.white,
              height: 1.5,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // FILTRELER
  // ============================================

  Widget _filtreAlani() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,

            child: Row(
              children: [
                _filtreButonu('Bekleyen', 'bekliyor'),
                const SizedBox(width: 8),

                _filtreButonu('Onaylanan', 'onaylandi'),
                const SizedBox(width: 8),

                _filtreButonu('Reddedilen', 'reddedildi'),
                const SizedBox(width: 8),

                _filtreButonu('Tümü', null),
              ],
            ),
          ),

          const SizedBox(height: 14),

          if (!_yukleniyor && _hataMesaji == null)
            Text(
              '${_basvurular.length} başvuru bulundu',
              style: const TextStyle(
                color: Color(0xFF68766A),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  Widget _filtreButonu(
    String baslik,
    String? durum,
  ) {
    return ChoiceChip(
      label: Text(baslik),
      selected: _secilenDurum == durum,

      selectedColor: const Color(0xFFE5EFDE),
      backgroundColor: Colors.white,

      onSelected: _yukleniyor || _islemYapiliyor
          ? null
          : (_) {
              if (_secilenDurum == durum) return;

              setState(() {
                _secilenDurum = durum;
              });

              _basvurulariGetir();
            },
    );
  }

  // ============================================
  // ICERIK KONTROLU
  // ============================================

  Widget _icerigiGetir() {
    if (_yukleniyor) {
      return const Center(
        child: CircularProgressIndicator(
          color: UygulamaRenkleri.anaRenk,
        ),
      );
    }

    if (_hataMesaji != null) {
      return _hataEkrani();
    }

    if (_basvurular.isEmpty) {
      return _bosEkran();
    }

    return RefreshIndicator(
      onRefresh: () async {
        if (!_islemYapiliyor) {
          await _basvurulariGetir();
        }
      },

      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),

        physics: const AlwaysScrollableScrollPhysics(),

        itemCount: _basvurular.length,

        separatorBuilder: (_, _) =>
            const SizedBox(height: 14),

        itemBuilder: (context, index) {
          return _basvuruKarti(
            _basvurular[index],
          );
        },
      ),
    );
  }

  // ============================================
  // BASVURU KARTI
  // ============================================

  Widget _basvuruKarti(
    MuhendisBasvurusu basvuru,
  ) {

    final durumRengi = _durumRengi(
      basvuru.onayDurumu,
    );

    return Container(
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Container(
                width: 52,
                height: 52,

                decoration: BoxDecoration(
                  color: const Color(0xFFE5EFDE),
                  borderRadius: BorderRadius.circular(16),
                ),

                child: const Icon(
                  Icons.person_outline,
                  size: 30,
                  color: UygulamaRenkleri.anaRenk,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      basvuru.tamAd,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: UygulamaRenkleri.yaziRengi,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Ziraat Mühendisi',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF68766A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 7,
            ),

            decoration: BoxDecoration(
              color: durumRengi.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),

            child: Text(
              basvuru.durumMetni,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: durumRengi,
              ),
            ),
          ),

          const SizedBox(height: 12),

          const Divider(),

          _bilgiSatiri(
            Icons.email_outlined,
            'E-posta',
            basvuru.eposta,
          ),

          _bilgiSatiri(
            Icons.phone_outlined,
            'Telefon',
            basvuru.telefon,
          ),

          _bilgiSatiri(
            Icons.agriculture_outlined,
            'Uzmanlık Alanı',
            basvuru.uzmanlikAlani,
          ),

          _bilgiSatiri(
            Icons.description_outlined,
            'Diploma Numarası',
            basvuru.diplomaNumarasi,
          ),

          _bilgiSatiri(
            Icons.calendar_today_outlined,
            'Başvuru Tarihi',
            _tarihBicimlendir(
              basvuru.olusturmaTarihi,
            ),
          ),

          if (basvuru.onayTarihi != null)
            _bilgiSatiri(
              Icons.event_available_outlined,
              'Değerlendirme Tarihi',
              _tarihBicimlendir(
                basvuru.onayTarihi!,
              ),
            ),

          if (basvuru.redNedeni != null)
            _bilgiSatiri(
              Icons.info_outline,
              'Ret Nedeni',
              basvuru.redNedeni!,
            ),

          if (basvuru.bekliyorMu) ...[
            const SizedBox(height: 14),

            const Divider(),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _islemYapiliyor
                        ? null
                        : () => _reddet(basvuru),

                    icon: const Icon(
                      Icons.close_rounded,
                      size: 18,
                    ),

                    label: const Text('Reddet'),

                    style: OutlinedButton.styleFrom(
                      foregroundColor: _hataRengi,
                      side: const BorderSide(
                        color: _hataRengi,
                      ),
                      minimumSize: const Size(0, 48),
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _islemYapiliyor
                        ? null
                        : () => _onayla(basvuru),

                    icon: const Icon(
                      Icons.check_rounded,
                      size: 18,
                    ),

                    label: const Text('Onayla'),

                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                      backgroundColor:
                          UygulamaRenkleri.anaRenk,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ============================================
  // BILGI SATIRI
  // ============================================

  Widget _bilgiSatiri(
    IconData ikon,
    String baslik,
    String deger,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Icon(
            ikon,
            size: 20,
            color: UygulamaRenkleri.anaRenk,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [
                Text(
                  baslik,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF68766A),
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  deger,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: UygulamaRenkleri.yaziRengi,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _durumRengi(String durum) {
    switch (durum) {
      case 'onaylandi':
        return UygulamaRenkleri.anaRenk;

      case 'reddedildi':
        return _hataRengi;

      default:
        return _uyariRengi;
    }
  }

  String _tarihBicimlendir(DateTime tarih) {
    final gun = tarih.day.toString().padLeft(2, '0');
    final ay = tarih.month.toString().padLeft(2, '0');
    final saat = tarih.hour.toString().padLeft(2, '0');
    final dakika = tarih.minute.toString().padLeft(2, '0');

    return '$gun.$ay.${tarih.year} - $saat:$dakika';
  }

  // ============================================
  // BOS LISTE
  // ============================================

  Widget _bosEkran() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.inbox_outlined,
              size: 78,
              color: UygulamaRenkleri.anaRenk,
            ),

            const SizedBox(height: 18),

            const Text(
              'Başvuru Bulunamadı',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Seçilen filtreye uygun mühendis '
              'başvurusu bulunmuyor.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF68766A),
              ),
            ),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: _basvurulariGetir,
              icon: const Icon(Icons.refresh),
              label: const Text('Yenile'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================
  // HATA EKRANI
  // ============================================

  Widget _hataEkrani() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.error_outline,
              color: _hataRengi,
              size: 70,
            ),

            const SizedBox(height: 16),

            Text(
              _hataMesaji!,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _basvurulariGetir,
              icon: const Icon(Icons.refresh),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================
// RET NEDENI PENCERESI
// ============================================

class _RetNedeniPenceresi extends StatefulWidget {
  final String muhendisAdi;

  const _RetNedeniPenceresi({
    required this.muhendisAdi,
  });

  @override
  State<_RetNedeniPenceresi> createState() =>
      _RetNedeniPenceresiState();
}

class _RetNedeniPenceresiState
    extends State<_RetNedeniPenceresi> {

  final _formKey = GlobalKey<FormState>();

  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,

      icon: const Icon(
        Icons.cancel_outlined,
        color: Color(0xFFC94C4C),
        size: 48,
      ),

      title: const Text('Başvuruyu Reddet'),

      content: Form(
        key: _formKey,

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            Text(
              '${widget.muhendisAdi} isimli mühendisin '
              'başvurusunu reddetme nedeninizi belirtin.',
            ),

            const SizedBox(height: 18),

            TextFormField(
              controller: _controller,
              minLines: 3,
              maxLines: 5,
              maxLength: 500,

              decoration: const InputDecoration(
                labelText: 'Ret Nedeni',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),

              validator: (deger) {
                final metin = deger?.trim() ?? '';

                if (metin.length < 5 ||
                    metin.length > 500) {
                  return 'Ret nedeni 5-500 karakter olmalıdır.';
                }

                return null;
              },
            ),
          ],
        ),
      ),

      actions: [
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: const Text('Vazgeç'),
        ),

        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.pop(
                context,
                _controller.text.trim(),
              );
            }
          },

          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFC94C4C),
            foregroundColor: Colors.white,
          ),

          child: const Text('Reddet'),
        ),
      ],
    );
  }
}