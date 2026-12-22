from flask import Blueprint, g, request
from middleware.yetkilendirme import yetki_gerekli
from services.danismanlik_servisi import DanismanlikServisi


def danismanlik_routes_olustur():
    bp = Blueprint("danismanlik", __name__, url_prefix="/api/danismanlik")

    def oturum():
        return g.kullanici_id, g.aktif_kullanici["rol"]

    @bp.get("/muhendisler")
    @yetki_gerekli("CIFTCI")
    def muhendisler():
        return DanismanlikServisi().muhendisler(g.aktif_kullanici["rol"])

    @bp.post("")
    @yetki_gerekli("CIFTCI")
    def olustur():
        return DanismanlikServisi().olustur(*oturum(), request.get_json(silent=True))

    @bp.get("")
    @yetki_gerekli("CIFTCI", "MUHENDIS")
    def liste():
        return DanismanlikServisi().liste(*oturum())

    @bp.get("/<int:no>")
    @yetki_gerekli("CIFTCI", "MUHENDIS")
    def detay(no):
        return DanismanlikServisi().detay(*oturum(), no)

    @bp.get("/<int:no>/analiz")
    @yetki_gerekli("MUHENDIS")
    def analiz(no):
        return DanismanlikServisi().analiz(*oturum(), no)

    @bp.patch("/<int:no>/karar")
    @yetki_gerekli("MUHENDIS")
    def karar(no):
        return DanismanlikServisi().karar(*oturum(), no, request.get_json(silent=True))

    @bp.patch("/<int:no>/iptal")
    @yetki_gerekli("CIFTCI")
    def iptal(no):
        return DanismanlikServisi().iptal(*oturum(), no)

    @bp.post("/<int:no>/tavsiye")
    @yetki_gerekli("MUHENDIS")
    def tavsiye(no):
        return DanismanlikServisi().yanitla(*oturum(), no, request.get_json(silent=True))

    @bp.get("/bildirimler")
    @yetki_gerekli("CIFTCI","MUHENDIS")
    def bildirimler():
        return DanismanlikServisi().bildirimler(g.kullanici_id)

    @bp.patch("/bildirimler/<int:no>/oku")
    @yetki_gerekli("CIFTCI","MUHENDIS")
    def oku(no):
        return DanismanlikServisi().oku(g.kullanici_id,no)

    return bp
