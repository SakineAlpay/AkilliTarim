from flask import Blueprint, g, request

from middleware.yetkilendirme import yetki_gerekli
from services.gelir_gider_servisi import GelirGiderServisi


def gelir_gider_routes_olustur():
    bp = Blueprint("gelir_gider", __name__, url_prefix="/api/gelir-gider")
    servis = GelirGiderServisi()

    @bp.get("")
    @yetki_gerekli("CIFTCI")
    def liste():
        return servis.kayitlari_getir(
            g.kullanici_id, request.args.get("yil"), request.args.get("ay"),
            request.args.get("tarla_id")
        )

    @bp.post("")
    @yetki_gerekli("CIFTCI")
    def ekle():
        return servis.kayit_ekle(g.kullanici_id, request.get_json(silent=True))

    @bp.get("/<int:kayit_id>")
    @yetki_gerekli("CIFTCI")
    def detay(kayit_id):
        return servis.kayit_getir(kayit_id, g.kullanici_id)

    @bp.patch("/<int:kayit_id>")
    @yetki_gerekli("CIFTCI")
    def guncelle(kayit_id):
        return servis.kayit_guncelle(
            kayit_id, g.kullanici_id, request.get_json(silent=True)
        )

    @bp.delete("/<int:kayit_id>")
    @yetki_gerekli("CIFTCI")
    def sil(kayit_id):
        return servis.kayit_sil(kayit_id, g.kullanici_id)

    return bp

