from flask import Blueprint, g, request
from middleware.yetkilendirme import yetki_gerekli
from services.sulama_servisi import SulamaServisi, hata


def sulama_routes_olustur():
    bp = Blueprint("sulama", __name__, url_prefix="/api/sulama")

    @bp.get("")
    @yetki_gerekli("CIFTCI")
    def gecmis():
        planlar = SulamaServisi().repo.liste(g.kullanici_id)
        return {"basarili": True, "veri": planlar, "mesaj": "Planlar getirildi."}, 200

    @bp.post("")
    @yetki_gerekli("CIFTCI")
    def olustur():
        return SulamaServisi().olustur(g.kullanici_id, request.get_json(silent=True))

    @bp.patch("/<int:plan_id>/durum")
    @yetki_gerekli("CIFTCI")
    def durum_degistir(plan_id):
        veri = request.get_json(silent=True)
        if not 1 <= plan_id <= 2147483647:
            return hata("Geçersiz plan numarası.")
        if (not isinstance(veri, dict) or set(veri) != {"durum"}
                or veri["durum"] not in ("tamamlandi", "iptal_edildi")):
            return hata("Geçersiz plan durumu.")
        plan = SulamaServisi().repo.durum(g.kullanici_id, plan_id, veri["durum"])
        if plan is None:
            return hata("Güncellenebilir plan bulunamadı.", 404)
        return {"basarili": True, "veri": plan, "mesaj": "Plan güncellendi."}, 200

    return bp
