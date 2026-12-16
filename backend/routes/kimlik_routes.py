from flask import Blueprint, request, jsonify, g

from flask_jwt_extended import get_jwt

from services.kimlik_servisi import KimlikServisi

from middleware.yetkilendirme import yetki_gerekli


def kimlik_routes_olustur(limiter):

    kimlik_bp = Blueprint(
        "kimlik",
        __name__,
        url_prefix="/api/kimlik"
    )

    kimlik_servisi = KimlikServisi()

    # ============================================
    # KULLANICI KAYDI
    # ============================================

    @kimlik_bp.route("/kayit", methods=["POST"])
    @limiter.limit("3 per minute")
    def kayit():

        veri = request.get_json(silent=True)

        yanit, durum_kodu = kimlik_servisi.kayit_ol(
            veri
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # KULLANICI GIRISI
    # ============================================

    @kimlik_bp.route("/giris", methods=["POST"])
    @limiter.limit("5 per minute")
    def giris():

        veri = request.get_json(silent=True)

        yanit, durum_kodu = kimlik_servisi.giris_yap(
            veri
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # OTURUM KONTROLU
    # ============================================

    @kimlik_bp.route("/oturum", methods=["GET"])
    @yetki_gerekli()
    def oturum():

        yanit, durum_kodu = kimlik_servisi.oturumu_getir(
            g.aktif_kullanici
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # OTURUM KAPATMA
    # ============================================

    @kimlik_bp.route("/cikis", methods=["POST"])
    @yetki_gerekli()
    def cikis():

        jwt_bilgileri = get_jwt()

        yanit, durum_kodu = kimlik_servisi.cikis_yap(
            kullanici_id=g.kullanici_id,
            jwt_bilgileri=jwt_bilgileri
        )

        return jsonify(yanit), durum_kodu

    return kimlik_bp