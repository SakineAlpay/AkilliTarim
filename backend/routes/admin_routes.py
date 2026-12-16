from flask import Blueprint, request, jsonify, g

from services.admin_servisi import AdminServisi

from middleware.yetkilendirme import yetki_gerekli


def admin_routes_olustur():

    admin_bp = Blueprint(
        "admin",
        __name__,
        url_prefix="/api/admin"
    )

    admin_servisi = AdminServisi()

    # ============================================
    # MUHENDIS BASVURULARINI LISTELEME
    # ============================================

    @admin_bp.route(
        "/muhendis-basvurulari",
        methods=["GET"]
    )
    @yetki_gerekli("ADMIN")
    def muhendis_basvurulari():

        onay_durumu = request.args.get("onay_durumu")

        yanit, durum_kodu = (
            admin_servisi.muhendis_basvurularini_getir(
                onay_durumu
            )
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # MUHENDIS BASVURUSUNU ONAYLAMA
    # ============================================

    @admin_bp.route(
        "/muhendis-basvurulari/<int:muhendis_id>/onayla",
        methods=["PATCH"]
    )
    @yetki_gerekli("ADMIN")
    def muhendis_onayla(muhendis_id):

        yanit, durum_kodu = admin_servisi.muhendis_onayla(
            muhendis_id=muhendis_id,
            admin_id=g.kullanici_id
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # MUHENDIS BASVURUSUNU REDDETME
    # ============================================

    @admin_bp.route(
        "/muhendis-basvurulari/<int:muhendis_id>/reddet",
        methods=["PATCH"]
    )
    @yetki_gerekli("ADMIN")
    def muhendis_reddet(muhendis_id):

        veri = request.get_json(silent=True)

        yanit, durum_kodu = admin_servisi.muhendis_reddet(
            muhendis_id=muhendis_id,
            admin_id=g.kullanici_id,
            veri=veri
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # KULLANICILARI LISTELEME
    # ============================================

    @admin_bp.route(
        "/kullanicilar",
        methods=["GET"]
    )
    @yetki_gerekli("ADMIN")
    def kullanicilari_getir():

        rol = request.args.get("rol")
        aktif = request.args.get("aktif")
        arama = request.args.get("arama")

        yanit, durum_kodu = (
            admin_servisi.kullanicilari_getir(
                rol=rol,
                aktif=aktif,
                arama=arama
            )
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # KULLANICI DURUMUNU GUNCELLEME
    # ============================================

    @admin_bp.route(
        "/kullanicilar/<int:kullanici_id>/durum",
        methods=["PATCH"]
    )
    @yetki_gerekli("ADMIN")
    def kullanici_durumunu_guncelle(kullanici_id):

        veri = request.get_json(silent=True)

        yanit, durum_kodu = (
            admin_servisi.kullanici_durumunu_guncelle(
                kullanici_id=kullanici_id,
                admin_id=g.kullanici_id,
                veri=veri
            )
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # SISTEM ISTATISTIKLERI
    # ============================================

    @admin_bp.route(
        "/istatistikler",
        methods=["GET"]
    )
    @yetki_gerekli("ADMIN")
    def istatistikleri_getir():

        yanit, durum_kodu = (
            admin_servisi.istatistikleri_getir()
        )

        return jsonify(yanit), durum_kodu

    return admin_bp