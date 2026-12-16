from repositories.admin_repository import AdminRepository

from services.kimlik_servisi import KimlikServisi

from utils.validasyon import metin_gecerli_mi


class AdminServisi:

    def __init__(self):
        self.admin_repository = AdminRepository()

    # ============================================
    # MUHENDIS BASVURULARINI LISTELEME
    # ============================================

    def muhendis_basvurularini_getir(self, onay_durumu=None):

        izinli_durumlar = (
            "bekliyor",
            "onaylandi",
            "reddedildi"
        )

        if (
            onay_durumu is not None
            and onay_durumu not in izinli_durumlar
        ):

            return KimlikServisi.hata_yaniti(
                "Gecersiz basvuru durumu.",
                "GECERSIZ_VERI",
                400
            )

        basvurular = (
            self.admin_repository.muhendis_basvurularini_getir(
                onay_durumu
            )
        )

        return KimlikServisi.basarili_yanit(
            "Muhendis basvurulari getirildi.",
            {
                "toplam": len(basvurular),
                "basvurular": basvurular
            }
        )

    # ============================================
    # MUHENDIS BASVURUSUNU ONAYLAMA
    # ============================================

    def muhendis_onayla(self, muhendis_id, admin_id):

        if muhendis_id <= 0:

            return KimlikServisi.hata_yaniti(
                "Gecersiz muhendis kimligi.",
                "GECERSIZ_VERI",
                400
            )

        sonuc = self.admin_repository.muhendis_onayla(
            muhendis_id,
            admin_id
        )

        if not sonuc:

            return KimlikServisi.hata_yaniti(
                "Onaylanabilir basvuru bulunamadi.",
                "BASVURU_BULUNAMADI",
                404
            )

        return KimlikServisi.basarili_yanit(
            "Muhendis basvurusu onaylandi.",
            {
                "kullanici_id": muhendis_id,
                "onay_durumu": "onaylandi"
            }
        )

    # ============================================
    # MUHENDIS BASVURUSUNU REDDETME
    # ============================================

    def muhendis_reddet(
        self,
        muhendis_id,
        admin_id,
        veri
    ):

        if muhendis_id <= 0:

            return KimlikServisi.hata_yaniti(
                "Gecersiz muhendis kimligi.",
                "GECERSIZ_VERI",
                400
            )

        if (
            not isinstance(veri, dict)
            or set(veri) != {"red_nedeni"}
        ):

            return KimlikServisi.hata_yaniti(
                "Gecersiz ret bilgileri.",
                "GECERSIZ_VERI",
                400
            )

        red_nedeni = veri.get("red_nedeni")

        if not metin_gecerli_mi(red_nedeni, 5, 500):

            return KimlikServisi.hata_yaniti(
                "Ret nedeni 5-500 karakter olmalidir.",
                "GECERSIZ_VERI",
                400
            )

        sonuc = self.admin_repository.muhendis_reddet(
            muhendis_id,
            admin_id,
            red_nedeni
        )

        if not sonuc:

            return KimlikServisi.hata_yaniti(
                "Reddedilebilir basvuru bulunamadi.",
                "BASVURU_BULUNAMADI",
                404
            )

        return KimlikServisi.basarili_yanit(
            "Muhendis basvurusu reddedildi.",
            {
                "kullanici_id": muhendis_id,
                "onay_durumu": "reddedildi"
            }
        )

    # ============================================
    # KULLANICILARI LISTELEME
    # ============================================

    def kullanicilari_getir(
        self,
        rol=None,
        aktif=None,
        arama=None
    ):

        if (
            rol is not None
            and rol not in ("CIFTCI", "MUHENDIS")
        ):

            return KimlikServisi.hata_yaniti(
                "Gecersiz kullanici rolu.",
                "GECERSIZ_ROL",
                400
            )

        aktif_degeri = None

        if aktif is not None:

            if aktif == "true":
                aktif_degeri = True

            elif aktif == "false":
                aktif_degeri = False

            else:

                return KimlikServisi.hata_yaniti(
                    "Aktif degeri true veya false olmalidir.",
                    "GECERSIZ_VERI",
                    400
                )

        if arama is not None:

            if (
                not isinstance(arama, str)
                or len(arama.strip()) > 150
            ):

                return KimlikServisi.hata_yaniti(
                    "Gecersiz arama metni.",
                    "GECERSIZ_VERI",
                    400
                )

            arama = arama.strip()

        kullanicilar = (
            self.admin_repository.kullanicilari_getir(
                rol=rol,
                aktif=aktif_degeri,
                arama=arama
            )
        )

        return KimlikServisi.basarili_yanit(
            "Kullanicilar getirildi.",
            {
                "toplam": len(kullanicilar),
                "kullanicilar": kullanicilar
            }
        )

    # ============================================
    # KULLANICI AKTIFLIK DURUMUNU DEGISTIRME
    # ============================================

    def kullanici_durumunu_guncelle(
        self,
        kullanici_id,
        admin_id,
        veri
    ):

        if kullanici_id <= 0:

            return KimlikServisi.hata_yaniti(
                "Gecersiz kullanici kimligi.",
                "GECERSIZ_VERI",
                400
            )

        if kullanici_id == admin_id:

            return KimlikServisi.hata_yaniti(
                "Kendi hesabinizin durumunu degistiremezsiniz.",
                "YETKISIZ_ISLEM",
                403
            )

        if (
            not isinstance(veri, dict)
            or set(veri) != {"aktif"}
            or type(veri["aktif"]) is not bool
        ):

            return KimlikServisi.hata_yaniti(
                "Aktif degeri true veya false olmalidir.",
                "GECERSIZ_VERI",
                400
            )

        aktif = veri["aktif"]

        sonuc = (
            self.admin_repository.kullanici_durumunu_guncelle(
                kullanici_id,
                aktif
            )
        )

        if not sonuc:

            return KimlikServisi.hata_yaniti(
                "Yonetilebilir kullanici bulunamadi.",
                "KULLANICI_BULUNAMADI",
                404
            )

        if aktif:
            mesaj = "Kullanici hesabi aktiflestirildi."
        else:
            mesaj = "Kullanici hesabi pasiflestirildi."

        return KimlikServisi.basarili_yanit(
            mesaj,
            {
                "kullanici_id": kullanici_id,
                "aktif": aktif
            }
        )

    # ============================================
    # SISTEM ISTATISTIKLERI
    # ============================================

    def istatistikleri_getir(self):

        istatistikler = (
            self.admin_repository.istatistikleri_getir()
        )

        return KimlikServisi.basarili_yanit(
            "Sistem istatistikleri getirildi.",
            istatistikler
        )