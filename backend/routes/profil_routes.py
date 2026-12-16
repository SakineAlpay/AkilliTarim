from flask import Blueprint, request, jsonify, g

from services.profil_servisi import ProfilServisi

from middleware.yetkilendirme import yetki_gerekli


def profil_routes_olustur(limiter):

    profil_bp = Blueprint(
        "profil",
        __name__,
        url_prefix="/api/profil"
    )

    profil_servisi = ProfilServisi()

    # ============================================
    # PROFIL GORUNTULEME
    # ============================================

    @profil_bp.route("", methods=["GET"])
    @yetki_gerekli()
    def profil_getir():

        yanit, durum_kodu = profil_servisi.profil_getir(
            g.kullanici_id
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # PROFIL GUNCELLEME
    # ============================================

    @profil_bp.route("", methods=["PATCH"])
    @yetki_gerekli()
    def profil_guncelle():

        veri = request.get_json(silent=True)

        yanit, durum_kodu = profil_servisi.profil_guncelle(
            kullanici_id=g.kullanici_id,
            rol=g.aktif_kullanici["rol"],
            veri=veri
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # SIFRE DEGISTIRME
    # ============================================

    @profil_bp.route("/sifre", methods=["PATCH"])
    @yetki_gerekli()
    @limiter.limit(
        "3 per minute",
        key_func=lambda: str(g.kullanici_id)
    )
    def sifre_degistir():

        veri = request.get_json(silent=True)

        yanit, durum_kodu = profil_servisi.sifre_degistir(
            kullanici_id=g.kullanici_id,
            veri=veri
        )

        return jsonify(yanit), durum_kodu

    return profil_bp