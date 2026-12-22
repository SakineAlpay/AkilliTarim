from datetime import date, datetime
from psycopg2.errors import CheckViolation
from repositories.takvim_repository import TakvimRepository, GecersizTarlaHatasi


def basari(mesaj, veri=None, kod=200):
    return {"basarili": True, "mesaj": mesaj, "veri": veri}, kod


def hata(mesaj, tur="GECERSIZ_VERI", kod=400):
    return {"basarili": False, "mesaj": mesaj, "hata_kodu": tur}, kod


def bulunamadi():
    return hata("Etkinlik bulunamadı.", "ETKINLIK_BULUNAMADI", 404)


def tarih(deger):
    try:
        gun = date.fromisoformat(deger)
        if gun.isoformat() == deger:
            return gun
    except (ValueError, TypeError):
        pass
    raise ValueError("Tarih YYYY-AA-GG biçiminde olmalıdır.")


class TakvimServisi:
    TURLER = {"ekim", "sulama", "gubreleme", "ilaclama", "hasat", "bakim", "diger"}
    ALANLAR = {"baslik", "etkinlik_turu", "tarla_id", "aciklama",
               "baslangic_tarihi", "bitis_tarihi", "hatirlatma_aktif", "hatirlatma_zamani"}

    def __init__(self, repository=None):
        self.repository = repository if repository is not None else TakvimRepository()

    def verileri_dogrula(self, veri, eski=None):
        if not isinstance(veri, dict) or not veri or veri.keys() - self.ALANLAR:
            raise ValueError("Boş veya geçersiz etkinlik alanı.")
        # Kısmi güncellemede mevcut değerleri doğrula, sadece değişenleri yaz.
        v = {**(eski or {}), **veri}
        sonuc = veri.copy()
        baslik = v.get("baslik")
        if not isinstance(baslik, str) or not 1 <= len(baslik.strip()) <= 150 or "\x00" in baslik:
            raise ValueError("Başlık 1 ile 150 karakter arasında olmalıdır.")
        if "baslik" in veri:
            sonuc["baslik"] = baslik.strip()
        tur = v.get("etkinlik_turu")
        if not isinstance(tur, str) or tur not in self.TURLER:
            raise ValueError("Geçersiz etkinlik türü.")
        tarla = v.get("tarla_id")
        if tarla is not None and (type(tarla) is not int or not 1 <= tarla <= 2147483647):
            raise ValueError("Geçersiz tarla numarası.")
        aciklama = v.get("aciklama")
        if aciklama is not None and (not isinstance(aciklama, str) or "\x00" in aciklama):
            raise ValueError("Açıklama metin olmalıdır.")
        ilk = tarih(v.get("baslangic_tarihi"))
        if v.get("bitis_tarihi") is not None and tarih(v["bitis_tarihi"]) < ilk:
            raise ValueError("Bitiş tarihi başlangıçtan önce olamaz.")
        aktif = v.get("hatirlatma_aktif", False)
        if type(aktif) is not bool:
            raise ValueError("Hatırlatma durumu true veya false olmalıdır.")
        zaman = v.get("hatirlatma_zamani")
        if aktif:
            try:
                an = datetime.fromisoformat(zaman)
                if an.tzinfo is None:
                    raise ValueError()
            except (TypeError, ValueError):
                raise ValueError("Hatırlatma için saat dilimi içeren tarih ve saat girin.") from None
            if "hatirlatma_zamani" in veri:
                sonuc["hatirlatma_zamani"] = an
        elif veri.get("hatirlatma_zamani") is not None:
            raise ValueError("Hatırlatma kapalıyken saat girilemez.")
        elif "hatirlatma_aktif" in veri:
            sonuc["hatirlatma_zamani"] = None
        return sonuc

    def etkinlikleri_getir(self, kullanici_id, baslangic=None, bitis=None):
        try:
            ilk = tarih(baslangic) if baslangic is not None else None
            son = tarih(bitis) if bitis is not None else None
        except ValueError as e:
            return hata(str(e))
        if ilk and son and son < ilk:
            return hata("Geçersiz tarih aralığı.")
        liste = self.repository.etkinlikleri_getir(kullanici_id, ilk, son)
        return basari("Etkinlikler getirildi.", liste)

    def etkinlik_getir(self, etkinlik_id, kullanici_id):
        kayit = self.repository.etkinlik_getir(etkinlik_id, kullanici_id)
        return bulunamadi() if kayit is None else basari("Etkinlik getirildi.", kayit)

    def etkinlik_ekle(self, kullanici_id, veri):
        try:
            alanlar = self.verileri_dogrula(veri)
            no = self.repository.etkinlik_ekle(kullanici_id, alanlar)
        except GecersizTarlaHatasi as e:
            return hata(str(e), "GECERSIZ_TARLA")
        except ValueError as e:
            return hata(str(e))
        return basari("Etkinlik eklendi.", {"etkinlik_id": no}, 201)

    def etkinlik_guncelle(self, etkinlik_id, kullanici_id, veri):
        eski = self.repository.etkinlik_getir(etkinlik_id, kullanici_id)
        if eski is None:
            return bulunamadi()
        try:
            alanlar = self.verileri_dogrula(veri, eski)
            ok = self.repository.etkinlik_guncelle(etkinlik_id, kullanici_id, alanlar)
        except GecersizTarlaHatasi as e:
            return hata(str(e), "GECERSIZ_TARLA")
        except ValueError as e:
            return hata(str(e))
        except CheckViolation:
            return hata("Etkinliği yenileyip tekrar deneyin.", "KAYIT_CAKISMASI", 409)
        return basari("Etkinlik güncellendi.") if ok else bulunamadi()

    def durum_guncelle(self, etkinlik_id, kullanici_id, veri):
        if (not isinstance(veri, dict) or set(veri) != {"tamamlandi"}
                or type(veri["tamamlandi"]) is not bool):
            return hata("Tamamlanma durumu true veya false olmalıdır.")
        ok = self.repository.durum_guncelle(etkinlik_id, kullanici_id, veri["tamamlandi"])
        return basari("Durum güncellendi.") if ok else bulunamadi()

    def etkinlik_sil(self, etkinlik_id, kullanici_id):
        if not self.repository.etkinlik_sil(etkinlik_id, kullanici_id):
            return bulunamadi()
        return basari("Etkinlik silindi.")
