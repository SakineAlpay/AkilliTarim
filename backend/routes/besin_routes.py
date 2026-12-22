from flask import Blueprint, g, request
from middleware.yetkilendirme import yetki_gerekli
from services.besin_servisi import BesinServisi, hata


def besin_routes_olustur():
    bp = Blueprint("besin", __name__, url_prefix="/api/besin")

    @bp.post("")
    @yetki_gerekli("CIFTCI")
    def degerlendir():
        return BesinServisi().degerlendir(g.kullanici_id, request.get_json(silent=True))

    @bp.get("")
    @yetki_gerekli("CIFTCI")
    def gecmis():
        if set(request.args) - {"tarla_id"} or len(request.args.getlist("tarla_id")) > 1:
            return hata("Yalnızca bir tarla filtresi kullanabilirsiniz.")
        return BesinServisi().gecmis(g.kullanici_id, request.args.get("tarla_id"))

    @bp.get("/<int:no>")
    @yetki_gerekli("CIFTCI")
    def detay(no):
        return BesinServisi().detay(g.kullanici_id, no)

    return bp
