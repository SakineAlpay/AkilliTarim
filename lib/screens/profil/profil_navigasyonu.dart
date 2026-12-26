import 'package:material_ui/material_ui.dart';

import '../../config/api_config.dart';
import '../../services/profil/profil_api_servisi.dart';

import 'profil_ekrani.dart';
import 'profil_duzenleme_ekrani.dart';
import 'sifre_degistirme_ekrani.dart';
import 'bildirim_ayarlari_ekrani.dart';

enum ProfilHedefi {
  profil,
  sifre,
  duzenleme,
  bildirim,
}

Future<void> profilNavigasyonu(
  BuildContext context, {
  required Future<void> Function() cikisYap,
  required Future<void> Function() profilYenile,
  required Future<void> Function() yenidenGiris,
  ProfilHedefi hedef = ProfilHedefi.profil,
}) async {
  final navigator = Navigator.of(context);

  final api = ProfilApiServisi(
    baseUrl: ApiConfig.temelAdres,
  );

  bool oturumSonlandiriliyor = false;

  Future<void> oturumuSonlandir({
    required bool sifreDegisti,
  }) async {
    oturumSonlandiriliyor = true;

    if (navigator.mounted) {
      navigator.popUntil(
        (route) => route.isFirst,
      );
    }

    if (sifreDegisti) {
      await yenidenGiris();
    } else {
      await cikisYap();
    }
  }

  try {
    switch (hedef) {
      // Profil ekranı
      case ProfilHedefi.profil:
        await navigator.push<void>(
          MaterialPageRoute(
            builder: (_) => ProfilEkrani(
              cikisYap: () => oturumuSonlandir(
                sifreDegisti: false,
              ),

              yenidenGiris: () => oturumuSonlandir(
                sifreDegisti: true,
              ),
            ),
          ),
        );

        break;

      // Şifre değiştirme ekranı
      case ProfilHedefi.sifre:
        final sonuc = await navigator.push<bool>(
          MaterialPageRoute(
            builder: (_) => SifreDegistirmeEkrani(
              apiServisi: api,
            ),
          ),
        );

        if (sonuc == true) {
          await oturumuSonlandir(
            sifreDegisti: true,
          );
        }

        break;

      // Profil düzenleme ekranı
      case ProfilHedefi.duzenleme:
        final profil = await api.profilGetir();

        if (!context.mounted) return;

        await navigator.push<bool>(
          MaterialPageRoute(
            builder: (_) => ProfilDuzenlemeEkrani(
              profil: profil,
              apiServisi: api,
            ),
          ),
        );

        break;

      // Bildirim ayarları ekranı
      case ProfilHedefi.bildirim:
        await navigator.push<void>(
          MaterialPageRoute(
            builder: (_) => BildirimAyarlariEkrani(
              apiServisi: api,
            ),
          ),
        );

        break;
    }

    if (!oturumSonlandiriliyor && context.mounted) {
      await profilYenile();
    }
  } catch (hata) {
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(hata.toString()),
        backgroundColor: Colors.red,
      ),
    );
  }
}