from werkzeug.security import (
    generate_password_hash,
    check_password_hash
)

from repositories.kullanici_repository import (
    KullaniciRepository
)

from services.kimlik_servisi import KimlikServisi

from utils.validasyon import (
    metin_gecerli_mi,
    telefon_gecerli_mi,
    sifre_degisimini_dogrula
)


class ProfilServisi:

    def __init__(self):
        self.kullanici_repository = KullaniciRepository()

    # ============================================
    # PROFIL GORUNTULEME
    # ============================================

    def profil_getir(self, kullanici_id):

        profil = self.kullanici_repository.profil_getir(
            kullanici_id
        )

        if profil is None:

            return KimlikServisi.hata_yaniti(
                "Kullanici bulunamadi.",
                "TOKEN_GECERSIZ",
                401
            )

        return KimlikServisi.basarili_yanit(
            "Profil bilgileri getirildi.",
            profil
        )

    # ============================================
    # PROFIL VALIDASYONU
    # ============================================

    def profil_verilerini_dogrula(self, rol, veri):

        if not isinstance(veri, dict) or not veri:

            return (
                "GECERSIZ_VERI",
                "Guncellenecek profil bilgileri bulunamadi."
            )

        izinli_alanlar = {
            "ad",
            "soyad",
            "telefon",
            "bildirim_izni"
        }

        if rol == "CIFTCI":

            izinli_alanlar.update({
                "il",
                "ilce"
            })

        elif rol == "MUHENDIS":

            izinli_alanlar.add("uzmanlik_alani")

        if set(veri) - izinli_alanlar:

            return (
                "GECERSIZ_VERI",
                "Guncellenmesine izin verilmeyen alanlar var."
            )

        if "ad" in veri:

            if not metin_gecerli_mi(veri["ad"], 2, 50):

                return (
                    "GECERSIZ_VERI",
                    "Ad 2-50 karakter olmalidir."
                )

        if "soyad" in veri:

            if not metin_gecerli_mi(veri["soyad"], 2, 50):

                return (
                    "GECERSIZ_VERI",
                    "Soyad 2-50 karakter olmalidir."
                )

        if "telefon" in veri:

            if not telefon_gecerli_mi(veri["telefon"]):

                return (
                    "GECERSIZ_VERI",
                    "Telefon 10-15 rakam olmalidir."
                )

        if "bildirim_izni" in veri:

            if type(veri["bildirim_izni"]) is not bool:

                return (
                    "GECERSIZ_VERI",
                    "Bildirim izni true veya false olmalidir."
                )

        if "il" in veri:

            if not metin_gecerli_mi(veri["il"], 1, 50):

                return (
                    "GECERSIZ_VERI",
                    "Il bilgisi gecersiz."
                )

        if "ilce" in veri:

            if not metin_gecerli_mi(veri["ilce"], 1, 50):

                return (
                    "GECERSIZ_VERI",
                    "Ilce bilgisi gecersiz."
                )

        if "uzmanlik_alani" in veri:

            if not metin_gecerli_mi(
                veri["uzmanlik_alani"], 1, 150
            ):

                return (
                    "GECERSIZ_VERI",
                    "Uzmanlik alani gecersiz."
                )

        return None

    # ============================================
    # PROFIL GUNCELLEME
    # ============================================

    def profil_guncelle(self, kullanici_id, rol, veri):

        validasyon_hatasi = (
            self.profil_verilerini_dogrula(rol, veri)
        )

        if validasyon_hatasi:

            hata_kodu, mesaj = validasyon_hatasi

            return KimlikServisi.hata_yaniti(
                mesaj,
                hata_kodu,
                400
            )

        self.kullanici_repository.profil_guncelle(
            kullanici_id,
            rol,
            veri
        )

        return KimlikServisi.basarili_yanit(
            "Profil guncellendi.",
            {}
        )

    # ============================================
    # SIFRE DEGISTIRME
    # ============================================

    def sifre_degistir(self, kullanici_id, veri):

        validasyon_hatasi = (
            sifre_degisimini_dogrula(veri)
        )

        if validasyon_hatasi:

            hata_kodu, mesaj = validasyon_hatasi

            return KimlikServisi.hata_yaniti(
                mesaj,
                hata_kodu,
                400
            )

        kullanici = self.kullanici_repository.id_ile_bul(
            kullanici_id
        )

        if kullanici is None:

            return KimlikServisi.hata_yaniti(
                "Kullanici bulunamadi.",
                "TOKEN_GECERSIZ",
                401
            )

        hesap_hatasi = (
            KimlikServisi().hesap_durumunu_kontrol_et(
                kullanici
            )
        )

        if hesap_hatasi:
            return hesap_hatasi

        mevcut_sifre_dogru = check_password_hash(
            kullanici["sifre_hash"],
            veri["mevcut_sifre"]
        )

        if not mevcut_sifre_dogru:

            return KimlikServisi.hata_yaniti(
                "Mevcut sifreniz hatali.",
                "HATALI_GIRIS",
                401
            )

        yeni_sifre_hash = generate_password_hash(
            veri["yeni_sifre"],
            method="scrypt"
        )

        yeni_token_surumu = (
            self.kullanici_repository.sifre_guncelle(
                kullanici_id,
                kullanici["sifre_hash"],
                yeni_sifre_hash
            )
        )

        if yeni_token_surumu is None:

            return KimlikServisi.hata_yaniti(
                "Oturumunuz gecersiz. Yeniden giris yapiniz.",
                "TOKEN_GECERSIZ",
                401
            )

        return KimlikServisi.basarili_yanit(
            "Sifre degistirildi. Yeniden giris yapiniz.",
            {
                "yeniden_giris_gerekli": True
            }
        )