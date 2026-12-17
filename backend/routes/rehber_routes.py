from flask import Blueprint, request, jsonify, g

from middleware.yetkilendirme import yetki_gerekli

from repositories.rehber_repository import RehberHatasi

from services.rehber_servisi import RehberServisi


def rehber_routes_olustur():

    rehber_bp = Blueprint(
        "rehber",
        __name__,
        url_prefix="/api/rehberler"
    )

    rehber_servisi = RehberServisi()

    def yanit_olustur(sonuc):

        yanit, durum_kodu = sonuc

        return jsonify(yanit), durum_kodu

    # ============================================
    # HATA YONETIMI
    # ============================================

    @rehber_bp.errorhandler(RehberHatasi)
    def rehber_hatasini_yakala(hata):

        return jsonify({
            "basarili": False,
            "mesaj": hata.mesaj,
            "hata_kodu": hata.hata_kodu
        }), hata.durum_kodu

    # ============================================
    # MAHSULLERI LISTELE
    # ============================================

    @rehber_bp.route("/mahsuller", methods=["GET"])
    @yetki_gerekli("CIFTCI", "MUHENDIS", "ADMIN")
    def mahsulleri_listele():

        return yanit_olustur(
            rehber_servisi.mahsulleri_listele()
        )

    # ============================================
    # REHBERLERI LISTELE
    # ============================================

    @rehber_bp.route("", methods=["GET"])
    @yetki_gerekli("CIFTCI", "MUHENDIS", "ADMIN")
    def rehberleri_listele():

        return yanit_olustur(
            rehber_servisi.rehberleri_listele(
                kullanici_id=g.kullanici_id,
                rol=g.aktif_kullanici["rol"],
                kapsam=request.args.get("kapsam"),
                durum=request.args.get("durum"),
                arama=request.args.get("arama")
            )
        )

    # ============================================
    # REHBER DETAYI
    # ============================================

    @rehber_bp.route("/<int:rehber_id>", methods=["GET"])
    @yetki_gerekli("CIFTCI", "MUHENDIS", "ADMIN")
    def rehber_getir(rehber_id):

        return yanit_olustur(
            rehber_servisi.rehber_getir(
                rehber_id,
                g.kullanici_id,
                g.aktif_kullanici["rol"]
            )
        )

    # ============================================
    # REHBER OLUSTURMA
    # ============================================

    @rehber_bp.route("", methods=["POST"])
    @yetki_gerekli("MUHENDIS")
    def rehber_olustur():

        veri = request.get_json(silent=True)

        return yanit_olustur(
            rehber_servisi.rehber_olustur(
                g.kullanici_id,
                veri
            )
        )

    # ============================================
    # REHBER GUNCELLEME
    # ============================================

    @rehber_bp.route("/<int:rehber_id>", methods=["PUT"])
    @yetki_gerekli("MUHENDIS")
    def rehber_guncelle(rehber_id):

        veri = request.get_json(silent=True)

        return yanit_olustur(
            rehber_servisi.rehber_guncelle(
                rehber_id,
                g.kullanici_id,
                veri
            )
        )

    # ============================================
    # REHBER SILME
    # ============================================

    @rehber_bp.route("/<int:rehber_id>", methods=["DELETE"])
    @yetki_gerekli("MUHENDIS")
    def rehber_sil(rehber_id):

        return yanit_olustur(
            rehber_servisi.rehber_sil(
                rehber_id,
                g.kullanici_id
            )
        )

    # ============================================
    # ONAYA GONDERME
    # ============================================

    @rehber_bp.route(
        "/<int:rehber_id>/onaya-gonder",
        methods=["PATCH"]
    )
    @yetki_gerekli("MUHENDIS")
    def onaya_gonder(rehber_id):

        return yanit_olustur(
            rehber_servisi.onaya_gonder(
                rehber_id,
                g.kullanici_id
            )
        )

    # ============================================
    # ADMIN REHBER ONAYLAMA
    # ============================================

    @rehber_bp.route(
        "/<int:rehber_id>/onayla",
        methods=["PATCH"]
    )
    @yetki_gerekli("ADMIN")
    def rehber_onayla(rehber_id):

        return yanit_olustur(
            rehber_servisi.rehber_onayla(
                rehber_id,
                g.kullanici_id
            )
        )

    # ============================================
    # ADMIN REHBER REDDETME
    # ============================================

    @rehber_bp.route(
        "/<int:rehber_id>/reddet",
        methods=["PATCH"]
    )
    @yetki_gerekli("ADMIN")
    def rehber_reddet(rehber_id):

        veri = request.get_json(silent=True)

        return yanit_olustur(
            rehber_servisi.rehber_reddet(
                rehber_id,
                g.kullanici_id,
                veri
            )
        )

    return rehber_bp