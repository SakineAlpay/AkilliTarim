import re


def metin_gecerli_mi(deger, minimum, maksimum):
    return (
        isinstance(deger, str)
        and minimum <= len(deger.strip()) <= maksimum
    )


def eposta_gecerli_mi(eposta):
    if not isinstance(eposta, str):
        return False

    eposta = eposta.strip().lower()

    return (
        len(eposta) <= 150
        and re.fullmatch(
            r"[^@\s]+@[^@\s]+\.[^@\s]+",
            eposta
        ) is not None
    )


def telefon_gecerli_mi(telefon):
    return (
        isinstance(telefon, str)
        and re.fullmatch(
            r"[0-9]{10,15}",
            telefon.strip()
        ) is not None
    )


def sifre_gecerli_mi(sifre):
    return (
        isinstance(sifre, str)
        and 8 <= len(sifre) <= 128
    )


def kayit_verilerini_dogrula(veri):

    if not isinstance(veri, dict):
        return "GECERSIZ_VERI", "Gecersiz kayit bilgileri."

    rol = veri.get("rol")

    if rol not in ("CIFTCI", "MUHENDIS"):
        return "GECERSIZ_ROL", "Gecersiz kullanici rolu."

    ortak_alanlar = {
        "ad", "soyad", "eposta", "telefon",
        "rol", "sifre", "sifre_tekrar"
    }

    if rol == "CIFTCI":
        izinli_alanlar = ortak_alanlar | {"il", "ilce"}
    else:
        izinli_alanlar = ortak_alanlar | {
            "uzmanlik_alani", "diploma_numarasi"
        }

    if set(veri) - izinli_alanlar:
        return "GECERSIZ_VERI", "Izinsiz form alanlari."

    if not metin_gecerli_mi(veri.get("ad"), 2, 50):
        return "GECERSIZ_VERI", "Ad 2-50 karakter olmalidir."

    if not metin_gecerli_mi(veri.get("soyad"), 2, 50):
        return "GECERSIZ_VERI", "Soyad 2-50 karakter olmalidir."

    if not eposta_gecerli_mi(veri.get("eposta")):
        return "GECERSIZ_VERI", "Gecersiz e-posta adresi."

    if not telefon_gecerli_mi(veri.get("telefon")):
        return "GECERSIZ_VERI", "Telefon 10-15 rakam olmalidir."

    if not sifre_gecerli_mi(veri.get("sifre")):
        return "GECERSIZ_VERI", "Sifre 8-128 karakter olmalidir."

    if veri.get("sifre") != veri.get("sifre_tekrar"):
        return "SIFRE_ESLESMIYOR", "Sifreler eslesmiyor."

    # Ciftciye ozel alanlar
    if rol == "CIFTCI":

        if not metin_gecerli_mi(veri.get("il"), 1, 50):
            return "GECERSIZ_VERI", "Il bilgisi gecersiz."

        if not metin_gecerli_mi(veri.get("ilce"), 1, 50):
            return "GECERSIZ_VERI", "Ilce bilgisi gecersiz."

    # Muhendise ozel alanlar
    elif rol == "MUHENDIS":

        if not metin_gecerli_mi(
            veri.get("uzmanlik_alani"), 1, 150
        ):
            return "GECERSIZ_VERI", "Uzmanlik alani gecersiz."

        if not metin_gecerli_mi(
            veri.get("diploma_numarasi"), 1, 50
        ):
            return "GECERSIZ_VERI", "Diploma numarasi gecersiz."

    return None


def giris_verilerini_dogrula(veri):

    if not isinstance(veri, dict):
        return "GECERSIZ_VERI", "Gecersiz giris bilgileri."

    if set(veri) - {"eposta", "sifre"}:
        return "GECERSIZ_VERI", "Izinsiz form alanlari."

    if not eposta_gecerli_mi(veri.get("eposta")):
        return "GECERSIZ_VERI", "Gecersiz e-posta adresi."

    if not sifre_gecerli_mi(veri.get("sifre")):
        return "GECERSIZ_VERI", "Gecersiz sifre."

    return None


def sifre_degisimini_dogrula(veri):

    if not isinstance(veri, dict):
        return "GECERSIZ_VERI", "Gecersiz istek."

    izinli_alanlar = {
        "mevcut_sifre",
        "yeni_sifre",
        "yeni_sifre_tekrar"
    }

    if set(veri) - izinli_alanlar:
        return "GECERSIZ_VERI", "Izinsiz form alanlari."

    if not sifre_gecerli_mi(veri.get("mevcut_sifre")):
        return "GECERSIZ_VERI", "Mevcut sifre gecersiz."

    if not sifre_gecerli_mi(veri.get("yeni_sifre")):
        return "GECERSIZ_VERI", "Yeni sifre 8-128 karakter olmalidir."

    if veri.get("yeni_sifre") != veri.get("yeni_sifre_tekrar"):
        return "SIFRE_ESLESMIYOR", "Yeni sifreler eslesmiyor."

    if veri.get("mevcut_sifre") == veri.get("yeni_sifre"):
        return "GECERSIZ_VERI", "Yeni sifre eskisinden farkli olmalidir."

    return None