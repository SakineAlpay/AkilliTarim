import os
from datetime import timedelta
from pathlib import Path

from dotenv import load_dotenv

from flask import Flask, jsonify

from flask_jwt_extended import JWTManager

from flask_limiter import Limiter
from flask_limiter.util import get_remote_address

from services.mahsul_tahmin_servisi import (
    MahsulTahminServisi
)

from services.mahsul_uyari_servisi import (
    MahsulUyariServisi
)

from routes.mahsul_routes import (
    mahsul_routes_olustur
)

from routes.kimlik_routes import (
    kimlik_routes_olustur
)

from routes.profil_routes import (
    profil_routes_olustur
)

from routes.admin_routes import (
    admin_routes_olustur
)

from repositories.token_repository import (
    TokenRepository
)
from routes.tarla_routes import (
    tarla_routes_olustur
)
from routes.analiz_routes import (
    analiz_routes_olustur
)
from routes.rehber_routes import (
    rehber_routes_olustur
)
from routes.takvim_routes import takvim_routes_olustur
from routes.gelir_gider_routes import gelir_gider_routes_olustur
from routes.sulama_routes import sulama_routes_olustur
from routes.besin_routes import besin_routes_olustur
from routes.bolge_routes import bolge_bp
from routes.danismanlik_routes import danismanlik_routes_olustur
from routes.hava_durumu_routes import (
    hava_durumu_routes_olustur
)


# Ortam degiskenlerini yukle
BACKEND_KLASORU = Path(__file__).resolve().parent

load_dotenv(BACKEND_KLASORU / ".env")


def uygulama_olustur():

    app = Flask(__name__)

    # ============================================
    # JWT YAPILANDIRMASI
    # ============================================

    jwt_anahtari = os.environ.get("JWT_SECRET_KEY")

    if not jwt_anahtari or len(jwt_anahtari) < 32:
        raise RuntimeError(
            "JWT_SECRET_KEY eksik veya yetersiz."
        )


    app.config["JWT_SECRET_KEY"] = jwt_anahtari

    app.config["JWT_ACCESS_TOKEN_EXPIRES"] = timedelta(
        seconds=int(
            os.environ.get(
                "JWT_ACCESS_TOKEN_EXPIRES",
                "3600"
            )
        )
    )
    # Tarla yonetimi API'leri
    app.register_blueprint(
             tarla_routes_olustur()
        )
    

    app.config["JWT_TOKEN_LOCATION"] = ["headers"]

    jwt = JWTManager(app)

    token_repository = TokenRepository()

    # ============================================
    # ISTEK SINIRLANDIRMA
    # ============================================

    app.config["RATELIMIT_STORAGE_URI"] = (
        os.environ.get(
            "RATELIMIT_STORAGE_URI",
            "memory://"
        )
    )

    limiter = Limiter(
        key_func=get_remote_address,
        app=app,
        default_limits=[]
    )

    # ============================================
    # JWT HATA YONETIMI
    # ============================================

    @jwt.unauthorized_loader
    def token_eksik(hata):

        return jsonify({
            "basarili": False,
            "mesaj": "Oturum acmaniz gerekiyor.",
            "hata_kodu": "TOKEN_EKSIK"
        }), 401

    @jwt.invalid_token_loader
    def gecersiz_token(hata):

        return jsonify({
            "basarili": False,
            "mesaj": "Gecersiz oturum bilgisi.",
            "hata_kodu": "TOKEN_GECERSIZ"
        }), 401

    @jwt.expired_token_loader
    def suresi_dolan_token(jwt_header, jwt_payload):

        return jsonify({
            "basarili": False,
            "mesaj": (
                "Oturum suresi doldu. "
                "Yeniden giris yapiniz."
            ),
            "hata_kodu": "TOKEN_SURESI_DOLDU"
        }), 401

    @jwt.revoked_token_loader
    def iptal_edilen_token(jwt_header, jwt_payload):

        return jsonify({
            "basarili": False,
            "mesaj": "Oturumunuz kapatilmis.",
            "hata_kodu": "TOKEN_IPTAL_EDILDI"
        }), 401

    # ============================================
    # TOKEN IPTAL KONTROLU
    # ============================================

    @jwt.token_in_blocklist_loader
    def token_iptal_kontrolu(jwt_header, jwt_payload):

        jti = jwt_payload["jti"]

        return token_repository.token_iptal_edilmis_mi(
            jti
        )

    # ============================================
    # ISTEK SINIRI HATASI
    # ============================================

    @app.errorhandler(429)
    def istek_siniri_hatasi(hata):

        return jsonify({
            "basarili": False,
            "mesaj": (
                "Cok fazla istek gonderdiniz. "
                "Daha sonra tekrar deneyiniz."
            ),
            "hata_kodu": "COK_FAZLA_ISTEK"
        }), 429

    # ============================================
    # SUNUCU HATASI
    # ============================================

    @app.errorhandler(500)
    def sunucu_hatasi(hata):

        return jsonify({
            "basarili": False,
            "mesaj": (
                "Beklenmeyen bir sunucu hatasi olustu."
            ),
            "hata_kodu": "SUNUCU_HATASI"
        }), 500

    # ============================================
    # MAKINE OGRENMESI SERVISLERI
    # ============================================

    tahmin_servisi = MahsulTahminServisi()

    uyari_servisi = MahsulUyariServisi(
        tahmin_servisi
    )

    # ============================================
    # BLUEPRINT KAYITLARI
    # ============================================

    # Mahsul tahmin ve uyari API'leri
    app.register_blueprint(
        mahsul_routes_olustur(
            tahmin_servisi,
            uyari_servisi
        )
    )

    # Kimlik dogrulama API'leri
    app.register_blueprint(
        kimlik_routes_olustur(limiter)
    )

    # Profil yonetimi API'leri
    app.register_blueprint(
        profil_routes_olustur(limiter)
    )

    # Admin yonetim API'leri
    app.register_blueprint(
        admin_routes_olustur()
    )
    # Analiz yönetimi API'leri
    app.register_blueprint(
    analiz_routes_olustur(
        tahmin_servisi,
        uyari_servisi
     )
    )
    # Mahsul rehberi API'leri
    app.register_blueprint(
        rehber_routes_olustur()
    )
        # Hava durumu API'leri
    app.register_blueprint(
        hava_durumu_routes_olustur()
    )

    # ============================================
    # ANA API ADRESI
    # ============================================

    @app.route("/", methods=["GET"])
    def ana_sayfa():

        return jsonify({
            "uygulama": "Akilli Tarim",
            "versiyon": "1.0.0",
            "durum": "aktif",
            "mesaj": "Akilli Tarim API sistemine hos geldiniz."
        }), 200

    # ============================================
    # SUNUCU DURUM KONTROLU
    # ============================================

    @app.route("/api/saglik", methods=["GET"])
    def saglik_kontrolu():

        return jsonify({
            "basarili": True,
            "sunucu": "calisiyor",
            "model": tahmin_servisi.model_adi,
            "model_durumu": "hazir",
            "uyari_servisi": "hazir",
            "mesaj": "Backend baglantisi basarili."
        }), 200

    app.register_blueprint(takvim_routes_olustur())
    app.register_blueprint(gelir_gider_routes_olustur())
    app.register_blueprint(sulama_routes_olustur())
    app.register_blueprint(besin_routes_olustur())
    app.register_blueprint(danismanlik_routes_olustur())
    from routes.katalog import katalog_olustur
    app.register_blueprint(katalog_olustur(tahmin_servisi.model.classes_))
    app.register_blueprint(bolge_bp)
    return app


app = uygulama_olustur()


if __name__ == "__main__":

    app.run(
        host="127.0.0.1",
        port=5000,
        debug=False,
        use_reloader=False
    )