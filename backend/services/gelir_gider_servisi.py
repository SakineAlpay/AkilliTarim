from datetime import date
from calendar import monthrange
from psycopg2.errors import CheckViolation
from repositories.gelir_gider_repository import GelirGiderRepository, GecersizTarlaHatasi, para


def basari(veri, mesaj="İşlem başarılı.", kod=200):
    return {"basarili": True, "mesaj": mesaj, "veri": veri}, kod


def hata(mesaj, tur="GECERSIZ_VERI", kod=400):
    return {"basarili": False, "mesaj": str(mesaj), "hata_kodu": tur}, kod


def yok():
    return hata("Kayıt bulunamadı.", "KAYIT_BULUNAMADI", 404)


def sayi(x, ad, ust=2147483647):
    if isinstance(x, str) and x.isascii() and x.isdigit() and len(x) <= 10:
        x = int(x)
    if type(x) is not int or not 1 <= x <= ust:
        raise ValueError(f"{ad} geçersiz.")
    return x


class GelirGiderServisi:
    KATEGORILER = {
        "gelir": ("mahsul_satisi", "devlet_destegi", "diger_gelir"),
        "gider": ("tohum", "gubre", "ilac", "sulama", "yakit", "iscilik", "ekipman", "diger_gider")
    }
    ALANLAR = {"tarla_id", "islem_turu", "kategori", "tutar", "aciklama", "islem_tarihi"}

    def __init__(self, repository=None):
        self.repository = repository if repository is not None else GelirGiderRepository()

    def dogrula(self, veri, eski=None):
        if not isinstance(veri, dict) or not veri or veri.keys() - self.ALANLAR:
            raise ValueError("Boş veya geçersiz işlem alanı.")
        v = {**(eski or {}), **veri}
        tur = v.get("islem_turu")
        if tur not in ("gelir", "gider") or v.get("kategori") not in self.KATEGORILER[tur]:
            raise ValueError("İşlem türüne uygun bir kategori seçin.")
        sonuc = veri.copy()
        tutar = v.get("tutar")
        if isinstance(tutar, str):
            tutar = tutar.strip().replace(",", ".")
            if not tutar.isascii() or not all(k.isdigit() for k in tutar.split(".")) or tutar.count(".") > 1:
                raise ValueError("Tutarı binlik ayırıcı kullanmadan girin.")
        miktar = para(tutar)
        if "tutar" in veri:
            sonuc["tutar"] = miktar
        try:
            gun = date.fromisoformat(v.get("islem_tarihi"))
            if gun.isoformat() != v["islem_tarihi"]:
                raise ValueError
        except (TypeError, ValueError):
            raise ValueError("Geçerli bir işlem tarihi girin (YYYY-AA-GG).") from None
        if "islem_tarihi" in veri:
            sonuc["islem_tarihi"] = gun
        if veri.get("tarla_id") is not None:
            sonuc["tarla_id"] = sayi(veri["tarla_id"], "Tarla")
        aciklama = veri.get("aciklama")
        if aciklama is not None:
            if not isinstance(aciklama, str) or "\x00" in aciklama:
                raise ValueError("Açıklama metin olmalıdır.")
            sonuc["aciklama"] = aciklama.strip() or None
        return sonuc

    def kayitlari_getir(self, kullanici_id, yil=None, ay=None, tarla_id=None):
        ilk = son = None
        try:
            if ay is not None and yil is None:
                raise ValueError("Ay filtresi için yıl seçin.")
            if yil is not None:
                y = sayi(yil, "Yıl", 9999)
                m = sayi(ay, "Ay", 12) if ay is not None else None
                ilk = date(y, m or 1, 1)
                son = date(y, m or 12, monthrange(y, m or 12)[1])
            if tarla_id is not None:
                tarla_id = sayi(tarla_id, "Tarla")
        except ValueError as e:
            return hata(e)
        liste = self.repository.kayitlari_getir(kullanici_id, ilk, son, tarla_id)
        return basari({"kayitlar": liste, "ozet": GelirGiderRepository.ozet(liste)})

    def kayit_getir(self, kayit_id, kullanici_id):
        veri = self.repository.kayit_getir(kayit_id, kullanici_id)
        return yok() if veri is None else basari(veri)

    def kayit_ekle(self, kullanici_id, veri):
        try:
            no = self.repository.kayit_ekle(kullanici_id, self.dogrula(veri))
        except GecersizTarlaHatasi as e:
            return hata(e, "GECERSIZ_TARLA")
        except ValueError as e:
            return hata(e)
        return basari({"kayit_id": no}, "Kayıt eklendi.", 201)

    def kayit_guncelle(self, kayit_id, kullanici_id, veri):
        eski = self.repository.kayit_getir(kayit_id, kullanici_id)
        if eski is None:
            return yok()
        try:
            alanlar = self.dogrula(veri, eski)
            ok = self.repository.kayit_guncelle(kayit_id, kullanici_id, alanlar)
        except GecersizTarlaHatasi as e:
            return hata(e, "GECERSIZ_TARLA")
        except ValueError as e:
            return hata(e)
        except CheckViolation:
            return hata("Kaydı yenileyip tekrar deneyin.", "KAYIT_CAKISMASI", 409)
        return basari(None, "Kayıt güncellendi.") if ok else yok()

    def kayit_sil(self, kayit_id, kullanici_id):
        if not self.repository.kayit_sil(kayit_id, kullanici_id):
            return yok()
        return basari(None, "Kayıt silindi.")
