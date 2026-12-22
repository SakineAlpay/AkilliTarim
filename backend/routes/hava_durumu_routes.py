from flask import Blueprint, request, jsonify, g

from services.hava_durumu_servisi import hava_durumu_getir
from services.hava_uyari_servisi import hava_uyarilari_olustur
from services.tarla_servisi import TarlaServisi

from middleware.yetkilendirme import yetki_gerekli


def hava_durumu_routes_olustur():

    hava_bp = Blueprint(
        "hava_durumu",
        __name__,
        url_prefix="/api/hava-durumu"
    )

    tarla_servisi = TarlaServisi()

    # ============================================
    # HAVA DURUMU VE UYARILAR
    # ============================================

    def hava_yaniti_olustur(il, ilce=None):

        try:

            veri = hava_durumu_getir(il, ilce)

            veri["uyarilar"] = hava_uyarilari_olustur(
                veri["haftalik_tahmin"]
            )

            return jsonify({
                "basarili": True,
                "mesaj": "Hava durumu getirildi.",
                "veri": veri
            }), 200

        except ValueError as hata:

            return jsonify({
                "basarili": False,
                "mesaj": str(hata),
                "hata_kodu": "HAVA_VERISI_HATASI"
            }), 422

        except ConnectionError as hata:

            return jsonify({
                "basarili": False,
                "mesaj": str(hata),
                "hata_kodu": "HAVA_SERVISI_HATASI"
            }), 503

    # ============================================
    # MANUEL KONUM ILE HAVA DURUMU
    # ============================================

    @hava_bp.route("", methods=["GET"])
    @yetki_gerekli("CIFTCI")
    def manuel_hava_durumu():

        il = request.args.get("il", "").strip()
        ilce = request.args.get("ilce", "").strip()

        if not il:

            return jsonify({
                "basarili": False,
                "mesaj": "İl bilgisi zorunludur.",
                "hata_kodu": "IL_ZORUNLU"
            }), 400

        if len(il) > 100 or len(ilce) > 100:

            return jsonify({
                "basarili": False,
                "mesaj": "Konum bilgisi çok uzun.",
                "hata_kodu": "GECERSIZ_KONUM"
            }), 400

        return hava_yaniti_olustur(
            il,
            ilce or None
        )

    # ============================================
    # TARLAYA GORE HAVA DURUMU
    # ============================================

    @hava_bp.route(
        "/tarla/<int:tarla_id>",
        methods=["GET"]
    )
    @yetki_gerekli("CIFTCI")
    def tarla_hava_durumu(tarla_id):

        yanit, durum_kodu = tarla_servisi.tarla_getir(
            tarla_id,
            g.kullanici_id
        )

        if durum_kodu != 200:
            return jsonify(yanit), durum_kodu

        tarla = yanit["veri"]

        return hava_yaniti_olustur(
            tarla["il"],
            tarla.get("ilce")
        )

    return hava_bp