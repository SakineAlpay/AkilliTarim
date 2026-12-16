import 'package:flutter/material.dart';

import '../../models/admin/sistem_istatistikleri.dart';
import '../../services/admin/admin_api_servisi.dart';
import '../../services/kimlik/kimlik_api_servisi.dart';
import '../../utils/renkler.dart';

class SistemIstatistikleriEkrani extends StatefulWidget {
  const SistemIstatistikleriEkrani({super.key});

  @override
  State<SistemIstatistikleriEkrani> createState() =>
      _SistemIstatistikleriEkraniState();
}

class _SistemIstatistikleriEkraniState
    extends State<SistemIstatistikleriEkrani> {

  final _apiServisi = AdminApiServisi();

  SistemIstatistikleri? _istatistikler;

  bool _yukleniyor = true;

  String? _hataMesaji;

  DateTime? _sonGuncelleme;

  static const _maviRenk = Color(0xFF4B8FB8);
  static const _uyariRengi = Color(0xFFD5A34F);
  static const _hataRengi = Color(0xFFC94C4C);
  static const _morRenk = Color(0xFF8976B5);
  static const _griRenk = Color(0xFF68766A);
  static const _acikYesil = Color(0xFF81AD68);

  @override
  void initState() {
    super.initState();
    _istatistikleriGetir();
  }

  // ============================================
  // ISTATISTIKLERI GETIR
  // ============================================

  Future<void> _istatistikleriGetir() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final sonuc = await _apiServisi.istatistikleriGetir();

      if (!mounted) return;

      setState(() {
        _istatistikler = sonuc;
        _sonGuncelleme = DateTime.now();
      });

    } on KimlikApiHatasi catch (hata) {

      if (!mounted) return;

      setState(() {
        _hataMesaji = hata.mesaj;
      });

    } catch (_) {

      if (!mounted) return;

      setState(() {
        _hataMesaji = 'Sistem istatistikleri yüklenemedi.';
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
  // ANA EKRAN
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,

      appBar: AppBar(
        title: const Text('Sistem İstatistikleri'),

        actions: [
          IconButton(
            onPressed: _yukleniyor
                ? null
                : _istatistikleriGetir,
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: SafeArea(
        top: false,
        child: _icerigiGetir(),
      ),
    );
  }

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

    if (_istatistikler == null) {
      return const Center(
        child: Text('İstatistik bilgisi bulunamadı.'),
      );
    }

    final veri = _istatistikler!;

    return RefreshIndicator(
      onRefresh: _istatistikleriGetir,

      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(16),

        children: [
          _genelDurumKarti(veri),

          const SizedBox(height: 24),

          _bolumBasligi(
            'Kullanıcı İstatistikleri',
            Icons.groups_outlined,
          ),

          const SizedBox(height: 14),

          _kartIzgarasi([
            _istatistikKarti(
              'Toplam Kullanıcı',
              veri.toplamKullanici,
              Icons.people_outline,
              UygulamaRenkleri.anaRenk,
            ),

            _istatistikKarti(
              'Aktif Hesap',
              veri.aktifKullanici,
              Icons.check_circle_outline,
              _acikYesil,
            ),

            _istatistikKarti(
              'Pasif Hesap',
              veri.pasifKullanici,
              Icons.block_outlined,
              _hataRengi,
            ),

            _istatistikKarti(
              'Çiftçi',
              veri.toplamCiftci,
              Icons.agriculture_outlined,
              UygulamaRenkleri.anaRenk,
            ),

            _istatistikKarti(
              'Ziraat Mühendisi',
              veri.toplamMuhendis,
              Icons.school_outlined,
              _maviRenk,
            ),
          ]),

          const SizedBox(height: 26),

          _bolumBasligi(
            'Mühendis Başvuruları',
            Icons.fact_check_outlined,
          ),

          const SizedBox(height: 14),

          _kartIzgarasi([
            _istatistikKarti(
              'Onay Bekleyen',
              veri.bekleyenBasvuru,
              Icons.hourglass_empty_rounded,
              _uyariRengi,
            ),

            _istatistikKarti(
              'Onaylanan',
              veri.onaylananMuhendis,
              Icons.verified_outlined,
              UygulamaRenkleri.anaRenk,
            ),

            _istatistikKarti(
              'Reddedilen',
              veri.reddedilenBasvuru,
              Icons.cancel_outlined,
              _hataRengi,
            ),
          ]),

          const SizedBox(height: 16),

          _basvuruDagilimi(veri),

          const SizedBox(height: 26),

          _bolumBasligi(
            'Tarımsal Faaliyetler',
            Icons.eco_outlined,
          ),

          const SizedBox(height: 14),

          _kartIzgarasi([
            _istatistikKarti(
              'Kayıtlı Tarla',
              veri.toplamTarla,
              Icons.landscape_outlined,
              UygulamaRenkleri.anaRenk,
            ),

            _istatistikKarti(
              'Toprak Analizi',
              veri.toplamAnaliz,
              Icons.science_outlined,
              _maviRenk,
            ),

            _istatistikKarti(
              'Mahsul Çeşidi',
              veri.toplamMahsul,
              Icons.grass_rounded,
              _acikYesil,
            ),

            _istatistikKarti(
              'Danışmanlık Talebi',
              veri.toplamDanismanlik,
              Icons.question_answer_outlined,
              _morRenk,
            ),
          ]),

          const SizedBox(height: 24),

          _sonGuncellemeAlani(),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  // ============================================
  // GENEL DURUM KARTI
  // ============================================

  Widget _genelDurumKarti(
    SistemIstatistikleri veri,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF163D29),
            Color(0xFF4F8758),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),

        borderRadius: BorderRadius.circular(24),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(
            Icons.analytics_outlined,
            size: 46,
            color: Colors.white,
          ),

          const SizedBox(height: 16),

          const Text(
            'Sisteme Genel Bakış',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Akıllı Tarım platformunun güncel '
            'kullanıcı ve faaliyet istatistikleri.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 24),

          Text(
            '${veri.toplamKullanici}',
            style: const TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const Text(
            'Toplam kayıtlı kullanıcı',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Aktif hesap oranı',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ),

              Text(
                '%${veri.aktifKullaniciOrani.toStringAsFixed(1)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          ClipRRect(
            borderRadius: BorderRadius.circular(10),

            child: LinearProgressIndicator(
              value: veri.aktifKullaniciOrani / 100,
              minHeight: 10,
              backgroundColor: Colors.white24,
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFFB9DF9F),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // BOLUM BASLIGI
  // ============================================

  Widget _bolumBasligi(
    String baslik,
    IconData ikon,
  ) {
    return Row(
      children: [
        Icon(
          ikon,
          color: UygulamaRenkleri.anaRenk,
          size: 26,
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Text(
            baslik,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: UygulamaRenkleri.yaziRengi,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================
  // RESPONSIVE KART IZGARASI
  // ============================================

  Widget _kartIzgarasi(List<Widget> kartlar) {
    return LayoutBuilder(
      builder: (context, constraints) {

        final genislik = constraints.maxWidth;

        final int sutunSayisi;

        if (genislik >= 900) {
          sutunSayisi = 4;
        } else if (genislik >= 600) {
          sutunSayisi = 3;
        } else if (genislik >= 280) {
          sutunSayisi = 2;
        } else {
          sutunSayisi = 1;
        }

        return GridView.count(
          crossAxisCount: sutunSayisi,

          shrinkWrap: true,

          physics: const NeverScrollableScrollPhysics(),

          crossAxisSpacing: 12,
          mainAxisSpacing: 12,

          mainAxisExtent: 165,

          children: kartlar,
        );
      },
    );
  }

  // ============================================
  // ISTATISTIK KARTI
  // ============================================

  Widget _istatistikKarti(
    String baslik,
    int deger,
    IconData ikon,
    Color renk,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(18),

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
          Container(
            width: 46,
            height: 46,

            decoration: BoxDecoration(
              color: renk.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),

            child: Icon(
              ikon,
              color: renk,
              size: 26,
            ),
          ),

          const Spacer(),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,

            child: Text(
              '$deger',

              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: UygulamaRenkleri.yaziRengi,
              ),
            ),
          ),

          const SizedBox(height: 5),

          Text(
            baslik,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,

            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: _griRenk,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // BASVURU DAGILIMI
  // ============================================

  Widget _basvuruDagilimi(
    SistemIstatistikleri veri,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Başvuru Durumu Dağılımı',

            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: UygulamaRenkleri.yaziRengi,
            ),
          ),

          const SizedBox(height: 20),

          if (veri.toplamMuhendis == 0)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Henüz mühendis başvurusu bulunmuyor.',
                style: TextStyle(color: _griRenk),
              ),
            )
          else ...[
            _oranSatiri(
              'Onaylanan',
              veri.onaylananMuhendis,
              veri.toplamMuhendis,
              UygulamaRenkleri.anaRenk,
            ),

            const SizedBox(height: 18),

            _oranSatiri(
              'Bekleyen',
              veri.bekleyenBasvuru,
              veri.toplamMuhendis,
              _uyariRengi,
            ),

            const SizedBox(height: 18),

            _oranSatiri(
              'Reddedilen',
              veri.reddedilenBasvuru,
              veri.toplamMuhendis,
              _hataRengi,
            ),
          ],
        ],
      ),
    );
  }

  Widget _oranSatiri(
    String baslik,
    int deger,
    int toplam,
    Color renk,
  ) {
    final double oran = toplam == 0
        ? 0.0
        : deger / toplam;

    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 10,
              height: 10,

              decoration: BoxDecoration(
                color: renk,
                shape: BoxShape.circle,
              ),
            ),

            const SizedBox(width: 8),

            Expanded(
              child: Text(
                baslik,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            Text(
              '$deger • %${(oran * 100).toStringAsFixed(1)}',

              style: TextStyle(
                color: renk,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        ClipRRect(
          borderRadius: BorderRadius.circular(10),

          child: LinearProgressIndicator(
            value: oran,
            minHeight: 9,
            backgroundColor: renk.withValues(alpha: 0.10),
            valueColor: AlwaysStoppedAnimation<Color>(renk),
          ),
        ),
      ],
    );
  }

  // ============================================
  // SON GUNCELLEME
  // ============================================

  Widget _sonGuncellemeAlani() {
    final tarih = _sonGuncelleme;

    if (tarih == null) {
      return const SizedBox.shrink();
    }

    final gun = tarih.day.toString().padLeft(2, '0');
    final ay = tarih.month.toString().padLeft(2, '0');
    final saat = tarih.hour.toString().padLeft(2, '0');
    final dakika = tarih.minute.toString().padLeft(2, '0');

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,

      children: [
        const Icon(
          Icons.update_rounded,
          size: 18,
          color: _griRenk,
        ),

        const SizedBox(width: 6),

        Flexible(
          child: Text(
            'Son güncelleme: '
            '$gun.$ay.${tarih.year} - $saat:$dakika',

            style: const TextStyle(
              fontSize: 12,
              color: _griRenk,
            ),
          ),
        ),
      ],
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
              size: 72,
              color: _hataRengi,
            ),

            const SizedBox(height: 18),

            const Text(
              'İstatistikler Yüklenemedi',

              textAlign: TextAlign.center,

              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              _hataMesaji!,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 22),

            ElevatedButton.icon(
              onPressed: _istatistikleriGetir,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }
}