from flask import Blueprint, request, jsonify, g

from services.tarla_servisi import TarlaServisi

from middleware.yetkilendirme import yetki_gerekli


def tarla_routes_olustur():

    tarla_bp = Blueprint(
        "tarla",
        __name__,
        url_prefix="/api/tarlalar"
    )

    tarla_servisi = TarlaServisi()

    # ============================================
    # TARLA LISTELEME
    # ============================================

    @tarla_bp.route("", methods=["GET"])
    @yetki_gerekli("CIFTCI")
    def tarlalari_getir():

        yanit, durum_kodu = (
            tarla_servisi.tarlalari_getir(
                g.kullanici_id
            )
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # TARLA DETAYI
    # ============================================

    @tarla_bp.route(
        "/<int:tarla_id>",
        methods=["GET"]
    )
    @yetki_gerekli("CIFTCI")
    def tarla_getir(tarla_id):

        yanit, durum_kodu = tarla_servisi.tarla_getir(
            tarla_id,
            g.kullanici_id
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # TARLA EKLEME
    # ============================================

    @tarla_bp.route("", methods=["POST"])
    @yetki_gerekli("CIFTCI")
    def tarla_ekle():

        veri = request.get_json(silent=True)

        yanit, durum_kodu = tarla_servisi.tarla_ekle(
            g.kullanici_id,
            veri
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # TARLA GUNCELLEME
    # ============================================

    @tarla_bp.route(
        "/<int:tarla_id>",
        methods=["PUT"]
    )
    @yetki_gerekli("CIFTCI")
    def tarla_guncelle(tarla_id):

        veri = request.get_json(silent=True)

        yanit, durum_kodu = (
            tarla_servisi.tarla_guncelle(
                tarla_id,
                g.kullanici_id,
                veri
            )
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # TARLA SILME
    # ============================================

    @tarla_bp.route(
        "/<int:tarla_id>",
        methods=["DELETE"]
    )
    @yetki_gerekli("CIFTCI")
    def tarla_sil(tarla_id):

        yanit, durum_kodu = tarla_servisi.tarla_sil(
            tarla_id,
            g.kullanici_id
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # MAHSUL LISTESI
    # ============================================

    @tarla_bp.route("/mahsuller", methods=["GET"])
    @yetki_gerekli("CIFTCI")
    def mahsulleri_getir():

        yanit, durum_kodu = (
            tarla_servisi.mahsulleri_getir()
        )

        return jsonify(yanit), durum_kodu

    return tarla_bp