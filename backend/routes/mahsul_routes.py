from flask import Blueprint, request, jsonify, current_app

from services.mahsul_tahmin_servisi import (
    MahsulTahminServisi
)

from services.mahsul_uyari_servisi import (
    MahsulUyariServisi
)


def mahsul_routes_olustur(
    tahmin_servisi: MahsulTahminServisi,
    uyari_servisi: MahsulUyariServisi
):

    mahsul_routes = Blueprint(
        "mahsul",
        __name__,
        url_prefix="/api/mahsul"
    )

    # Mahsul tahmin API adresi
    @mahsul_routes.route("/tahmin", methods=["POST"])
    def mahsul_tahmini():

        try:

            veriler = request.get_json(silent=True)

            if not isinstance(veriler, dict):

                return jsonify({
                    "basarili": False,
                    "mesaj": "Gecerli JSON verisi gonderilmelidir."
                }), 400

            sonuc = tahmin_servisi.tahmin_yap(veriler)

            return jsonify(sonuc), 200

        except ValueError as hata:

            return jsonify({
                "basarili": False,
                "mesaj": str(hata)
            }), 400

        except Exception:

            current_app.logger.exception(
                "Mahsul tahmini sirasinda hata olustu."
            )

            return jsonify({
                "basarili": False,
                "mesaj": "Mahsul tahmini sirasinda sunucu hatasi olustu."
            }), 500

    # Akilli mahsul degerlendirme API adresi
    @mahsul_routes.route("/degerlendir", methods=["POST"])
    def mahsul_degerlendirme():

        try:

            veriler = request.get_json(silent=True)

            if not isinstance(veriler, dict):

                return jsonify({
                    "basarili": False,
                    "mesaj": "Gecerli JSON verisi gonderilmelidir."
                }), 400

            sonuc = uyari_servisi.mahsul_degerlendir(
                veriler
            )

            return jsonify(sonuc), 200

        except ValueError as hata:

            return jsonify({
                "basarili": False,
                "mesaj": str(hata)
            }), 400

        except Exception:

            current_app.logger.exception(
                "Mahsul degerlendirmesi sirasinda hata olustu."
            )

            return jsonify({
                "basarili": False,
                "mesaj": "Mahsul degerlendirmesi sirasinda sunucu hatasi olustu."
            }), 500

    return mahsul_routes