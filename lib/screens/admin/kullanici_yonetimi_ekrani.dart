import 'package:flutter/material.dart';

import '../../models/admin/kullanici_kaydi.dart';
import '../../services/admin/admin_api_servisi.dart';
import '../../services/kimlik/kimlik_api_servisi.dart';
import '../../utils/renkler.dart';

class KullaniciYonetimiEkrani extends StatefulWidget {
  const KullaniciYonetimiEkrani({super.key});

  @override
  State<KullaniciYonetimiEkrani> createState() =>
      _KullaniciYonetimiEkraniState();
}

class _KullaniciYonetimiEkraniState
    extends State<KullaniciYonetimiEkrani> {
  final _apiServisi = AdminApiServisi();
  final _aramaController = TextEditingController();

  List<KullaniciKaydi> _kullanicilar = [];

  String? _secilenRol;
  bool? _secilenAktiflik;

  String? _hataMesaji;

  bool _yukleniyor = true;
  bool _islemYapiliyor = false;

  static const _hataRengi = Color(0xFFC94C4C);
  static const _uyariRengi = Color(0xFFD5A34F);
  static const _maviRenk = Color(0xFF4B8FB8);
  static const _griRenk = Color(0xFF68766A);

  @override
  void initState() {
    super.initState();
    _kullanicilariGetir();
  }

  @override
  void dispose() {
    _aramaController.dispose();
    super.dispose();
  }

  // ============================================
  // KULLANICILARI GETIR
  // ============================================

  Future<void> _kullanicilariGetir() async {
    setState(() {
      _yukleniyor = true;
      _hataMesaji = null;
    });

    try {
      final sonuc = await _apiServisi.kullanicilariGetir(
        rol: _secilenRol,
        aktif: _secilenAktiflik,
        arama: _aramaController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        _kullanicilar = sonuc;
      });
    } on KimlikApiHatasi catch (hata) {
      if (!mounted) return;

      setState(() {
        _hataMesaji = hata.mesaj;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _hataMesaji = 'Kullanıcılar yüklenemedi.';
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
  // HESAP DURUMUNU DEGISTIR
  // ============================================

  Future<void> _hesapDurumunuDegistir(
    KullaniciKaydi kullanici,
  ) async {
    if (_islemYapiliyor || _yukleniyor) return;

    final yeniDurum = !kullanici.aktif;

    final onay = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Icon(
            yeniDurum
                ? Icons.check_circle_outline
                : Icons.block_rounded,
            size: 48,
            color: yeniDurum
                ? UygulamaRenkleri.anaRenk
                : _hataRengi,
          ),

          title: Text(
            yeniDurum
                ? 'Hesabı Aktifleştir'
                : 'Hesabı Pasifleştir',
          ),

          content: Text(
            yeniDurum
                ? '${kullanici.tamAd} isimli kullanıcının '
                    'hesabını aktifleştirmek istiyor musunuz? '
                    'Diğer giriş koşulları sağlanıyorsa '
                    'kullanıcı tekrar giriş yapabilecektir.'
                : '${kullanici.tamAd} isimli kullanıcının '
                    'hesabını pasifleştirmek istiyor musunuz?\n\n'
                    'Mevcut oturumları geçersiz kılınacak '
                    've sisteme erişimi engellenecektir.',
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

              style: ElevatedButton.styleFrom(
                backgroundColor: yeniDurum
                    ? UygulamaRenkleri.anaRenk
                    : _hataRengi,
                foregroundColor: Colors.white,
              ),

              child: Text(
                yeniDurum
                    ? 'Aktifleştir'
                    : 'Pasifleştir',
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || onay != true) return;

    setState(() {
      _islemYapiliyor = true;
    });

    try {
      final mesaj =
          await _apiServisi.kullaniciDurumunuGuncelle(
        kullaniciId: kullanici.kullaniciId,
        aktif: yeniDurum,
      );

      if (!mounted) return;

      _mesajGoster(mesaj);

      await _kullanicilariGetir();
    } on KimlikApiHatasi catch (hata) {
      if (!mounted) return;

      _mesajGoster(
        hata.mesaj,
        hataMi: true,
      );
    } catch (_) {
      if (!mounted) return;

      _mesajGoster(
        'Hesap durumu güncellenemedi.',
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
  // FILTRELERI TEMIZLE
  // ============================================

  void _filtreleriTemizle() {
    if (_yukleniyor || _islemYapiliyor) return;

    _aramaController.clear();

    setState(() {
      _secilenRol = null;
      _secilenAktiflik = null;
    });

    _kullanicilariGetir();
  }

  // ============================================
  // ANA EKRAN
  // ============================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: UygulamaRenkleri.arkaPlan,

      appBar: AppBar(
        title: const Text('Kullanıcı Yönetimi'),

        actions: [
          IconButton(
            onPressed: _yukleniyor || _islemYapiliyor
                ? null
                : _kullanicilariGetir,
            tooltip: 'Yenile',
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: SafeArea(
        top: false,

        child: RefreshIndicator(
          onRefresh: () async {
            if (!_yukleniyor && !_islemYapiliyor) {
              await _kullanicilariGetir();
            }
          },

          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),

            slivers: [
              SliverToBoxAdapter(
                child: _baslikKarti(),
              ),

              SliverToBoxAdapter(
                child: _aramaAlani(),
              ),

              SliverToBoxAdapter(
                child: _filtreAlani(),
              ),

              if (_islemYapiliyor)
                const SliverToBoxAdapter(
                  child: LinearProgressIndicator(),
                ),

              if (_yukleniyor)
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_hataMesaji != null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _hataEkrani(),
                )
              else if (_kullanicilar.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _bosEkran(),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(
                    16, 0, 16, 24,
                  ),

                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return _kullaniciKarti(
                          _kullanicilar[index],
                        );
                      },
                      childCount: _kullanicilar.length,
                    ),
                  ),
                ),
            ],
          ),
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
            Icons.manage_accounts_outlined,
            size: 44,
            color: Colors.white,
          ),

          SizedBox(height: 12),

          Text(
            'Hesap Yönetimi',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 8),

          Text(
            'Çiftçi ve mühendis hesaplarını inceleyin, '
            'arayın ve erişim durumlarını yönetin.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // ARAMA ALANI
  // ============================================

  Widget _aramaAlani() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),

      child: TextField(
        controller: _aramaController,

        enabled: !_yukleniyor && !_islemYapiliyor,

        maxLength: 150,

        textInputAction: TextInputAction.search,

        onSubmitted: (_) {
          _kullanicilariGetir();
        },

        decoration: InputDecoration(
          hintText: 'Ad, e-posta veya telefon ara',

          counterText: '',

          prefixIcon: const Icon(
            Icons.search_rounded,
            color: UygulamaRenkleri.anaRenk,
          ),

          suffixIcon: IconButton(
            onPressed: _yukleniyor || _islemYapiliyor
                ? null
                : () {
                    FocusScope.of(context).unfocus();
                    _kullanicilariGetir();
                  },

            icon: const Icon(
              Icons.arrow_forward_rounded,
              color: UygulamaRenkleri.anaRenk,
            ),

            tooltip: 'Ara',
          ),

          filled: true,
          fillColor: Colors.white,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }

  // ============================================
  // FILTRE ALANI
  // ============================================

  Widget _filtreAlani() {
    final pasif = _yukleniyor || _islemYapiliyor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Text(
            'Kullanıcı Rolü',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: UygulamaRenkleri.yaziRengi,
            ),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 6,

            children: [
              _filtreButonu(
                'Tümü',
                _secilenRol == null,
                pasif
                    ? null
                    : () => _rolSec(null),
              ),

              _filtreButonu(
                'Çiftçi',
                _secilenRol == 'CIFTCI',
                pasif
                    ? null
                    : () => _rolSec('CIFTCI'),
              ),

              _filtreButonu(
                'Mühendis',
                _secilenRol == 'MUHENDIS',
                pasif
                    ? null
                    : () => _rolSec('MUHENDIS'),
              ),
            ],
          ),

          const SizedBox(height: 14),

          const Text(
            'Hesap Durumu',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: UygulamaRenkleri.yaziRengi,
            ),
          ),

          const SizedBox(height: 8),

          Wrap(
            spacing: 8,
            runSpacing: 6,

            children: [
              _filtreButonu(
                'Tümü',
                _secilenAktiflik == null,
                pasif
                    ? null
                    : () => _aktiflikSec(null),
              ),

              _filtreButonu(
                'Aktif',
                _secilenAktiflik == true,
                pasif
                    ? null
                    : () => _aktiflikSec(true),
              ),

              _filtreButonu(
                'Pasif',
                _secilenAktiflik == false,
                pasif
                    ? null
                    : () => _aktiflikSec(false),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: Text(
                  _yukleniyor || _hataMesaji != null
                      ? 'Kullanıcı listesi'
                      : '${_kullanicilar.length} kullanıcı bulundu',

                  style: const TextStyle(
                    fontSize: 13,
                    color: _griRenk,
                  ),
                ),
              ),

              TextButton(
                onPressed: pasif
                    ? null
                    : _filtreleriTemizle,
                child: const Text('Filtreleri Temizle'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _filtreButonu(
    String baslik,
    bool secili,
    VoidCallback? tikla,
  ) {
    return ChoiceChip(
      label: Text(baslik),

      selected: secili,

      selectedColor: const Color(0xFFE5EFDE),
      backgroundColor: Colors.white,

      onSelected: tikla == null
          ? null
          : (_) => tikla(),
    );
  }

  void _rolSec(String? rol) {
    setState(() {
      _secilenRol = rol;
    });

    _kullanicilariGetir();
  }

  void _aktiflikSec(bool? aktif) {
    setState(() {
      _secilenAktiflik = aktif;
    });

    _kullanicilariGetir();
  }

  // ============================================
  // KULLANICI KARTI
  // ============================================

  Widget _kullaniciKarti(
    KullaniciKaydi kullanici,
  ) {
    final rolRengi = kullanici.ciftciMi
        ? UygulamaRenkleri.anaRenk
        : _maviRenk;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
            children: [
              Container(
                width: 54,
                height: 54,

                decoration: BoxDecoration(
                  color: rolRengi.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Icon(
                  kullanici.ciftciMi
                      ? Icons.agriculture_outlined
                      : Icons.school_outlined,
                  size: 29,
                  color: rolRengi,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Text(
                      kullanici.tamAd,

                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: UygulamaRenkleri.yaziRengi,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      kullanici.rolMetni,

                      style: TextStyle(
                        color: rolRengi,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 8,

            children: [
              _durumEtiketi(
                kullanici.durumMetni,
                kullanici.aktif
                    ? UygulamaRenkleri.anaRenk
                    : _hataRengi,
              ),

              if (kullanici.muhendisMi)
                _durumEtiketi(
                  kullanici.onayDurumuMetni,
                  _onayRengi(kullanici.onayDurumu),
                ),
            ],
          ),

          const SizedBox(height: 12),

          const Divider(),

          _bilgiSatiri(
            Icons.email_outlined,
            'E-posta',
            kullanici.eposta,
          ),

          _bilgiSatiri(
            Icons.phone_outlined,
            'Telefon',
            kullanici.telefon,
          ),

          if (kullanici.ciftciMi)
            _bilgiSatiri(
              Icons.location_on_outlined,
              'Konum',
              kullanici.konum,
            ),

          _bilgiSatiri(
            Icons.badge_outlined,
            'Kullanıcı Numarası',
            '#${kullanici.kullaniciId}',
          ),

          const SizedBox(height: 12),

          const Divider(),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            height: 48,

            child: OutlinedButton.icon(
              onPressed: _islemYapiliyor || _yukleniyor
                  ? null
                  : () => _hesapDurumunuDegistir(
                        kullanici,
                      ),

              icon: Icon(
                kullanici.aktif
                    ? Icons.block_rounded
                    : Icons.check_circle_outline,
                size: 20,
              ),

              label: Text(
                kullanici.aktif
                    ? 'Hesabı Pasifleştir'
                    : 'Hesabı Aktifleştir',
              ),

              style: OutlinedButton.styleFrom(
                foregroundColor: kullanici.aktif
                    ? _hataRengi
                    : UygulamaRenkleri.anaRenk,

                side: BorderSide(
                  color: kullanici.aktif
                      ? _hataRengi
                      : UygulamaRenkleri.anaRenk,
                ),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================
  // DURUM ETIKETLERI
  // ============================================

  Widget _durumEtiketi(
    String metin,
    Color renk,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),

      decoration: BoxDecoration(
        color: renk.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(
        metin,
        style: TextStyle(
          color: renk,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _onayRengi(String? durum) {
    switch (durum) {
      case 'onaylandi':
        return UygulamaRenkleri.anaRenk;

      case 'reddedildi':
        return _hataRengi;

      default:
        return _uyariRengi;
    }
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
            color: UygulamaRenkleri.anaRenk,
            size: 20,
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
                    color: _griRenk,
                  ),
                ),

                const SizedBox(height: 4),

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

  // ============================================
  // BOS LISTE EKRANI
  // ============================================

  Widget _bosEkran() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.group_off_outlined,
              size: 72,
              color: UygulamaRenkleri.anaRenk,
            ),

            const SizedBox(height: 18),

            const Text(
              'Kullanıcı Bulunamadı',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Aramanıza veya seçtiğiniz filtrelere '
              'uygun kullanıcı bulunamadı.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _griRenk),
            ),

            const SizedBox(height: 20),

            OutlinedButton.icon(
              onPressed: _filtreleriTemizle,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Filtreleri Temizle'),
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
      child: Padding(
        padding: const EdgeInsets.all(24),

        child: Column(
          mainAxisSize: MainAxisSize.min,

          children: [
            const Icon(
              Icons.error_outline,
              size: 70,
              color: _hataRengi,
            ),

            const SizedBox(height: 16),

            Text(
              _hataMesaji!,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: _kullanicilariGetir,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Tekrar Dene'),
            ),
          ],
        ),
      ),
    );
  }
}