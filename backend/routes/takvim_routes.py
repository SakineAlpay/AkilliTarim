from flask import Blueprint, g, request

from middleware.yetkilendirme import yetki_gerekli
from services.takvim_servisi import TakvimServisi


def takvim_routes_olustur():
    bp = Blueprint("takvim", __name__, url_prefix="/api/takvim")
    servis = TakvimServisi()

    @bp.get("")
    @yetki_gerekli("CIFTCI")
    def liste():
        return servis.etkinlikleri_getir(
            g.kullanici_id, request.args.get("baslangic"), request.args.get("bitis")
        )

    @bp.post("")
    @yetki_gerekli("CIFTCI")
    def ekle():
        return servis.etkinlik_ekle(g.kullanici_id, request.get_json(silent=True))

    @bp.get("/<int:etkinlik_id>")
    @yetki_gerekli("CIFTCI")
    def detay(etkinlik_id):
        return servis.etkinlik_getir(etkinlik_id, g.kullanici_id)

    @bp.patch("/<int:etkinlik_id>")
    @yetki_gerekli("CIFTCI")
    def guncelle(etkinlik_id):
        return servis.etkinlik_guncelle(
            etkinlik_id, g.kullanici_id, request.get_json(silent=True)
        )

    @bp.patch("/<int:etkinlik_id>/durum")
    @yetki_gerekli("CIFTCI")
    def durum(etkinlik_id):
        return servis.durum_guncelle(
            etkinlik_id, g.kullanici_id, request.get_json(silent=True)
        )

    @bp.delete("/<int:etkinlik_id>")
    @yetki_gerekli("CIFTCI")
    def sil(etkinlik_id):
        return servis.etkinlik_sil(etkinlik_id, g.kullanici_id)

    return bp
