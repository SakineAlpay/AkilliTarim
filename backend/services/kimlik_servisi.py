from flask_jwt_extended import create_access_token

from werkzeug.security import (
    generate_password_hash,
    check_password_hash
)

from psycopg2.errors import UniqueViolation

from repositories.kullanici_repository import (
    KullaniciRepository
)

from repositories.token_repository import (
    TokenRepository
)

from utils.validasyon import (
    kayit_verilerini_dogrula,
    giris_verilerini_dogrula
)


class KimlikServisi:

    def __init__(self):
        self.kullanici_repository = KullaniciRepository()
        self.token_repository = TokenRepository()

    @staticmethod
    def basarili_yanit(mesaj, veri, durum_kodu=200):

        return {
            "basarili": True,
            "mesaj": mesaj,
            "veri": veri
        }, durum_kodu

    @staticmethod
    def hata_yaniti(mesaj, hata_kodu, durum_kodu):

        return {
            "basarili": False,
            "mesaj": mesaj,
            "hata_kodu": hata_kodu
        }, durum_kodu

    @staticmethod
    def guvenli_kullanici_bilgileri(kullanici):

        return {
            "kullanici_id": kullanici["kullanici_id"],
            "ad": kullanici["ad"],
            "soyad": kullanici["soyad"],
            "eposta": kullanici["eposta"],
            "rol": kullanici["rol"],
            "aktif": kullanici["aktif"]
        }

    def hesap_durumunu_kontrol_et(self, kullanici):

        if not kullanici["aktif"]:
            return self.hata_yaniti(
                "Kullanici hesabiniz pasif.",
                "HESAP_PASIF",
                403
            )

        if kullanici["rol"] == "MUHENDIS":

            if kullanici["onay_durumu"] == "reddedildi":
                return self.hata_yaniti(
                    "Muhendis basvurunuz reddedildi.",
                    "BASVURU_REDDEDILDI",
                    403
                )

            if kullanici["onay_durumu"] != "onaylandi":
                return self.hata_yaniti(
                    "Hesabiniz admin onayi bekliyor.",
                    "ONAY_BEKLENIYOR",
                    403
                )

        return None

    # ============================================
    # KULLANICI KAYDI
    # ============================================

    def kayit_ol(self, veri):

        validasyon_hatasi = kayit_verilerini_dogrula(veri)

        if validasyon_hatasi:

            hata_kodu, mesaj = validasyon_hatasi

            return self.hata_yaniti(
                mesaj,
                hata_kodu,
                400
            )

        eposta = veri["eposta"].strip().lower()

        # E-posta kontrolu
        mevcut_kullanici = (
            self.kullanici_repository.eposta_ile_bul(eposta)
        )

        if mevcut_kullanici:

            return self.hata_yaniti(
                "Bu e-posta zaten kayitli.",
                "EPOSTA_MEVCUT",
                409
            )

        # Muhendis diploma kontrolu
        if veri["rol"] == "MUHENDIS":

            diploma_mevcut = (
                self.kullanici_repository.diploma_mevcut_mu(
                    veri["diploma_numarasi"]
                )
            )

            if diploma_mevcut:

                return self.hata_yaniti(
                    "Bu diploma numarasi zaten kayitli.",
                    "DIPLOMA_MEVCUT",
                    409
                )

        # Sifreyi guvenli sekilde hashle
        sifre_hash = generate_password_hash(
            veri["sifre"],
            method="scrypt"
        )

        try:

            sonuc = (
                self.kullanici_repository.kullanici_olustur(
                    veri,
                    sifre_hash
                )
            )

        except UniqueViolation as hata:

            kisitlama = hata.diag.constraint_name or ""

            if "diploma" in kisitlama:

                return self.hata_yaniti(
                    "Bu diploma numarasi zaten kayitli.",
                    "DIPLOMA_MEVCUT",
                    409
                )

            if "eposta" in kisitlama:

                return self.hata_yaniti(
                    "Bu e-posta zaten kayitli.",
                    "EPOSTA_MEVCUT",
                    409
                )

            raise

        if veri["rol"] == "MUHENDIS":

            mesaj = (
                "Kaydiniz alindi. Admin onayi bekleniyor."
            )

        else:

            mesaj = "Kayit basarili."

        return self.basarili_yanit(
            mesaj,
            sonuc,
            201
        )

    # ============================================
    # KULLANICI GIRISI
    # ============================================

    def giris_yap(self, veri):

        validasyon_hatasi = giris_verilerini_dogrula(veri)

        if validasyon_hatasi:

            hata_kodu, mesaj = validasyon_hatasi

            return self.hata_yaniti(
                mesaj,
                hata_kodu,
                400
            )

        eposta = veri["eposta"].strip().lower()

        kullanici = (
            self.kullanici_repository.eposta_ile_bul(eposta)
        )

        if kullanici is None:

            return self.hata_yaniti(
                "E-posta veya sifre hatali.",
                "HATALI_GIRIS",
                401
            )

        sifre_dogru = check_password_hash(
            kullanici["sifre_hash"],
            veri["sifre"]
        )

        if not sifre_dogru:

            return self.hata_yaniti(
                "E-posta veya sifre hatali.",
                "HATALI_GIRIS",
                401
            )

        # Hesabin aktiflik ve onay durumunu kontrol et
        hesap_hatasi = (
            self.hesap_durumunu_kontrol_et(kullanici)
        )

        if hesap_hatasi:
            return hesap_hatasi

        # JWT erisim tokeni olustur
        access_token = create_access_token(
            identity=str(kullanici["kullanici_id"]),
            additional_claims={
                "token_surumu": kullanici["token_surumu"]
            }
        )

        return self.basarili_yanit(
            "Giris basarili.",
            {
                "access_token": access_token,
                "token_turu": "Bearer",
                "gecerlilik_suresi": 3600,
                "kullanici": (
                    self.guvenli_kullanici_bilgileri(
                        kullanici
                    )
                )
            }
        )

    # ============================================
    # OTURUM KONTROLU
    # ============================================

    def oturumu_getir(self, kullanici):

        return self.basarili_yanit(
            "Oturum gecerli.",
            self.guvenli_kullanici_bilgileri(kullanici)
        )

    # ============================================
    # OTURUM KAPATMA
    # ============================================

    def cikis_yap(self, kullanici_id, jwt_bilgileri):

        self.token_repository.token_iptal_et(
            kullanici_id=kullanici_id,
            jti=jwt_bilgileri["jti"],
            exp=jwt_bilgileri["exp"],
            neden="cikis"
        )

        return self.basarili_yanit(
            "Oturum kapatildi.",
            {}
        )