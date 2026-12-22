from repositories.besin_repository import BesinRepository
from services.besin_hesaplama import besin_degerlendir


def hata(mesaj,kod=400):
    return {"basarili":False,"mesaj":str(mesaj)},kod


def gecerli(no):
    return type(no) is int and 1 <= no <= 2147483647


class BesinServisi:
    OLCU = {"toplam_azot_yuzde","olsen_p_mg_kg","degisebilir_k_mg_kg"}

    def __init__(self,repo=None):
        self.repo=repo if repo is not None else BesinRepository()

    def degerlendir(self,kullanici_id,veri):
        if not isinstance(veri,dict) or set(veri)!=self.OLCU | {"tarla_id","mahsul_id"}:
            return hata("Tarla, mahsul ve üç laboratuvar ölçümünü kontrol edin.")
        t,m=veri["tarla_id"],veri["mahsul_id"]
        if not gecerli(t) or not gecerli(m):
            return hata("Geçerli bir tarla ve mahsul seçin.")
        try:
            sonuc=besin_degerlendir(**{a:veri[a] for a in self.OLCU})
        except ValueError as e:
            return hata(e)
        kayit=self.repo.kaydet(kullanici_id,t,m,sonuc)
        if kayit is None:
            return hata("Seçilen mahsule ait aktif tarla bulunamadı. Tarlalarınızı kontrol edin.",404)
        return {"basarili":True,"veri":kayit,"mesaj":"Değerlendirme kaydedildi."},201

    def gecmis(self,kullanici_id,tarla_id=None):
        if tarla_id is not None:
            if isinstance(tarla_id,str) and tarla_id.isascii() and tarla_id.isdigit() and len(tarla_id)<=10:
                tarla_id=int(tarla_id)
            if not gecerli(tarla_id):
                return hata("Geçersiz tarla numarası.")
        return {"basarili":True,"veri":self.repo.gecmis(kullanici_id,tarla_id)},200

    def detay(self,kullanici_id,no):
        if not gecerli(no):
            return hata("Geçersiz değerlendirme numarası.")
        row=self.repo.detay(kullanici_id,no)
        if row is None:
            return hata("Değerlendirme bulunamadı.",404)
        return {"basarili":True,"veri":row},200
