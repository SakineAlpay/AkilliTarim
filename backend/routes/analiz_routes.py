from flask import Blueprint, request, jsonify, g

from services.analiz_servisi import AnalizServisi

from middleware.yetkilendirme import yetki_gerekli


def analiz_routes_olustur(
    tahmin_servisi,
    uyari_servisi
):

    analiz_bp = Blueprint(
        "analiz",
        __name__,
        url_prefix="/api/analizler"
    )

    analiz_servisi = AnalizServisi(
        tahmin_servisi,
        uyari_servisi
    )

    # ============================================
    # TOPRAK ANALIZI
    # ============================================

    @analiz_bp.route(
        "/toprak",
        methods=["POST"]
    )
    @yetki_gerekli("CIFTCI")
    def toprak_analizi():

        veri = request.get_json(silent=True)

        yanit, durum_kodu = (
            analiz_servisi.toprak_analizi_yap(
                g.kullanici_id,
                veri
            )
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # MAHSUL KONTROLU
    # ============================================

    @analiz_bp.route(
        "/mahsul-kontrolu",
        methods=["POST"]
    )
    @yetki_gerekli("CIFTCI")
    def mahsul_kontrolu():

        veri = request.get_json(silent=True)

        yanit, durum_kodu = (
            analiz_servisi.mahsul_kontrolu_yap(
                g.kullanici_id,
                veri
            )
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # ANALIZ GECMISI
    # ============================================

    @analiz_bp.route(
        "",
        methods=["GET"]
    )
    @yetki_gerekli("CIFTCI")
    def analizleri_getir():

        tarla_id = request.args.get("tarla_id")

        yanit, durum_kodu = (
            analiz_servisi.analizleri_getir(
                g.kullanici_id,
                tarla_id
            )
        )

        return jsonify(yanit), durum_kodu

    # ============================================
    # ANALIZ DETAYI
    # ============================================

    @analiz_bp.route(
        "/<int:analiz_id>",
        methods=["GET"]
    )
    @yetki_gerekli("CIFTCI")
    def analiz_getir(analiz_id):

        yanit, durum_kodu = (
            analiz_servisi.analiz_getir(
                analiz_id,
                g.kullanici_id
            )
        )

        return jsonify(yanit), durum_kodu

    return analiz_bp