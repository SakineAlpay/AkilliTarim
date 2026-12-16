from functools import wraps

from flask import jsonify, g

from flask_jwt_extended import (
    verify_jwt_in_request,
    get_jwt_identity,
    get_jwt
)

from repositories.kullanici_repository import (
    KullaniciRepository
)

from services.kimlik_servisi import KimlikServisi


kullanici_repository = KullaniciRepository()
kimlik_servisi = KimlikServisi()


def hata_yaniti(mesaj, hata_kodu, durum_kodu):

    return jsonify({
        "basarili": False,
        "mesaj": mesaj,
        "hata_kodu": hata_kodu
    }), durum_kodu


def yetki_gerekli(*izinli_roller):

    def dekorator(fonksiyon):

        @wraps(fonksiyon)
        def sarmalayici(*args, **kwargs):

            # JWT tokenini dogrula.
            verify_jwt_in_request()

            jwt_bilgileri = get_jwt()

            # Token icindeki kullanici kimligini al.
            try:
                kullanici_id = int(get_jwt_identity())

                if kullanici_id <= 0:
                    raise ValueError()

            except (TypeError, ValueError):

                return hata_yaniti(
                    "Gecersiz kullanici kimligi.",
                    "TOKEN_GECERSIZ",
                    401
                )

            # Kullanicinin guncel bilgilerini getir.
            kullanici = kullanici_repository.id_ile_bul(
                kullanici_id
            )

            if kullanici is None:

                return hata_yaniti(
                    "Oturum gecersiz.",
                    "TOKEN_GECERSIZ",
                    401
                )

            # Hesap aktifligi ve muhendis onay kontrolu.
            hesap_hatasi = (
                kimlik_servisi.hesap_durumunu_kontrol_et(
                    kullanici
                )
            )

            if hesap_hatasi:

                yanit, durum_kodu = hesap_hatasi

                return jsonify(yanit), durum_kodu

            # Token surumu kontrolu.
            token_surumu = jwt_bilgileri.get(
                "token_surumu"
            )

            if (
                type(token_surumu) is not int
                or token_surumu != kullanici["token_surumu"]
            ):

                return hata_yaniti(
                    "Oturumunuz gecersiz. Yeniden giris yapiniz.",
                    "TOKEN_GECERSIZ",
                    401
                )

            # Rol bazli yetkilendirme.
            if (
                izinli_roller
                and kullanici["rol"] not in izinli_roller
            ):

                return hata_yaniti(
                    "Bu islemi yapma yetkiniz bulunmuyor.",
                    "YETKISIZ_ISLEM",
                    403
                )

            # Guvenli kullanici bilgilerini istek boyunca sakla.
            g.aktif_kullanici = {
                anahtar: deger
                for anahtar, deger in kullanici.items()
                if anahtar != "sifre_hash"
            }

            g.kullanici_id = kullanici_id

            return fonksiyon(*args, **kwargs)

        return sarmalayici

    return dekorator


def veri_sahibi_mi(sahip_id):

    return (
        hasattr(g, "kullanici_id")
        and g.kullanici_id == sahip_id
    )