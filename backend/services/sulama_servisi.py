from datetime import datetime, timezone, timedelta
from math import isfinite
from repositories.sulama_repository import SulamaRepository
from services.hava_durumu_servisi import hava_durumu_getir
from services.sulama_hesaplama import sulama_hesapla

TR = timezone(timedelta(hours=3))


def hata(mesaj, kod=400):
    return {"basarili":False, "mesaj":str(mesaj)}, kod


class SulamaServisi:
    ALANLAR = {"tarla_id","toprak_nemi","tarla_kapasitesi","solma_noktasi",
               "kok_derinligi_cm","izinli_tuketim_orani"}

    def __init__(self, repo=None, hava=hava_durumu_getir, saat=None):
        self.repo = repo if repo is not None else SulamaRepository()
        self.hava = hava
        self.saat = saat or (lambda: datetime.now(TR))

    def olustur(self,k,veri):
        if not isinstance(veri,dict) or set(veri)!=self.ALANLAR:
            return hata("Tarla ve tüm ölçüm alanlarını kontrol edin.")
        t = veri["tarla_id"]
        if type(t) is not int or not 0<t<=2147483647:
            return hata("Geçersiz tarla.")
        tarla = self.repo.tarla(k,t)
        if not tarla:
            return hata("Aktif tarla bulunamadı.",404)
        if not tarla["mahsul_id"]:
            return hata("Önce tarlaya mahsul ekleyin.")
        giris = {a:veri[a] for a in self.ALANLAR if a!="tarla_id"}
        giris["alan_dekar"] = tarla["alan_dekar"]
        try:
            sulama_hesapla(**giris)
        except ValueError as e:
            return hata(e)
        try:
            h = self.hava(tarla["il"],tarla["ilce"])
            simdi = self.saat()
            gun = simdi.date()
            an = h["anlik_hava_durumu"]
            zaman = datetime.fromisoformat(an["zaman"])
            if zaman.tzinfo is None:
                zaman = zaman.replace(tzinfo=TR)
            if not -900 <= (simdi-zaman).total_seconds() <= 7200:
                return hata("Hava verisi güncel değil. Plan kaydedilmedi.",503)
            tahmin = next(x for x in h["haftalik_tahmin"] if x["tarih"]==gun.isoformat())
            sic, yagis = an["sicaklik"], tahmin["yagis_miktari"]
            if not all(type(x) in (float,int) and isfinite(x) for x in (sic,yagis)) or not 0<=yagis<=10000:
                raise ValueError()
        except (ConnectionError,KeyError,TypeError,ValueError,StopIteration,OverflowError):
            return hata("Bugünün hava verisi doğrulanamadı. Plan kaydedilmedi.",503)
        sonuc = sulama_hesapla(**giris,beklenen_yagis=yagis)
        sonuc.update(toprak_nemi=float(veri["toprak_nemi"]),sicaklik=sic,
                     beklenen_yagis=yagis,planlanan_tarih=gun)
        if not sonuc["sulama_gerekli"]:
            return {"basarili":True,"veri":{**sonuc,"planlanan_tarih":gun.isoformat(),
                    "plan_id":None},"mesaj":"Sulama gerekmiyor. Plan oluşturulmadı."},200
        # Uygulama kuralı: soğukta hesap gösterilir, otomatik plan açılmaz.
        dusuk = tahmin.get("minimum_sicaklik")
        risk = type(dusuk) in (int, float) and isfinite(dusuk) and dusuk <= 0
        if sic <= 3 or risk:
            neden = (f"Anlık sıcaklık {sic:g} °C." if sic <= 3
                     else f"Bugünün tahmini en düşük sıcaklığı {dusuk:g} °C.")
            mesaj = neden + " Düşük sıcaklık nedeniyle otomatik plan oluşturulmadı."
            sonuc.update(plan_id=None, durum="sicaklik_uyarisi",
                         planlanan_tarih=gun.isoformat(),
                         oneri_metni=mesaj + " " + sonuc["oneri_metni"])
            return {"basarili": True, "veri": sonuc, "mesaj": mesaj}, 200
        plan = self.repo.ekle(k,tarla,sonuc)
        if plan is None:
            return hata("Tarla değişti. Tekrar deneyin.",409)
        return {"basarili":True,"veri":{**sonuc,**plan},"mesaj":"Sulama planı kaydedildi."},201
