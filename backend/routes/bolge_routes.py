from flask import Blueprint, request, g
from repositories.bolge_repository import BolgeRepository
from services.bolge_servisi import dogrula, numara

from middleware.yetkilendirme import yetki_gerekli

bolge_bp=Blueprint("bolge",__name__,url_prefix="/api/bolge-uyarilari")


def sonuc(veri):
    if veri is None or veri is False:
        return {"basarili":False,"mesaj":"Uyarı değişti veya kaldırıldı. Listeyi yenileyin."},409
    return {"basarili":True,"veri":veri}


@bolge_bp.get("")
@yetki_gerekli("ADMIN","CIFTCI")
def liste():
    k=None if g.aktif_kullanici["rol"]=="ADMIN" else g.kullanici_id
    return sonuc(BolgeRepository().liste(k))


@bolge_bp.post("")
@bolge_bp.put("/<int:no>")
@yetki_gerekli("ADMIN")
def kaydet(no=None):
    v=request.get_json(silent=True)
    try:
        data=dogrula(v)
        if no is not None:
            numara(no)
            data["surum"]=numara(v.get("surum"))
    except ValueError as e:
        return {"basarili":False,"mesaj":str(e)},400
    return sonuc(BolgeRepository().kaydet(g.kullanici_id,data,no))


@bolge_bp.delete("/<int:no>/<int:surum>")
@yetki_gerekli("ADMIN")
def sil(no,surum):
    return sonuc(BolgeRepository().sil(no,surum))


@bolge_bp.patch("/<int:no>/<int:surum>/oku")
@yetki_gerekli("CIFTCI")
def oku(no,surum):
    return sonuc(BolgeRepository().oku(g.kullanici_id,no,surum))
