import pytest
from unittest.mock import Mock
from flask_jwt_extended import create_access_token
from app import app, TokenRepository
from middleware import yetkilendirme as auth
from routes import hava_durumu_routes as rota

URL = "/api/hava-durumu"


@pytest.fixture
def ortam(monkeypatch):
    monkeypatch.setattr(TokenRepository, "token_iptal_edilmis_mi", Mock(return_value=False))
    kullanici = {"rol": "CIFTCI", "token_surumu": 1}
    monkeypatch.setattr(auth.kullanici_repository, "id_ile_bul",
                        Mock(return_value=kullanici))
    monkeypatch.setattr(auth.kimlik_servisi, "hesap_durumunu_kontrol_et",
                        Mock(return_value=None))
    hava = Mock(return_value={"haftalik_tahmin": [
        {"tarih": "2026-12-21", "minimum_sicaklik": -2}
    ]})
    monkeypatch.setattr(rota, "hava_durumu_getir", hava)
    with app.app_context():
        token = create_access_token(identity="7",
                                    additional_claims={"token_surumu": 1})
    client = app.test_client()
    client.environ_base["HTTP_AUTHORIZATION"] = "Bearer " + token
    return client, kullanici, hava


def test_manuel_konum_ve_don(ortam):
    client, _, hava = ortam
    cevap = client.get(URL + "?il=Malatya&ilce=Darende")
    assert cevap.status_code == 200
    hava.assert_called_once_with("Malatya", "Darende")
    assert cevap.json["veri"]["uyarilar"][0]["tur"] == "DON"


@pytest.mark.parametrize("il", ["", "   ", "a" * 101])
def test_gecersiz_il(ortam, il):
    client, _, hava = ortam
    assert client.get(URL, query_string={"il": il}).status_code == 400
    hava.assert_not_called()


@pytest.mark.parametrize("yol", [URL, URL + "/tarla/5"])
def test_oturumsuz(yol):
    assert app.test_client().get(yol).status_code == 401


def test_yetkisiz_rol(ortam):
    client, kullanici, hava = ortam
    kullanici["rol"] = "ADMIN"
    assert client.get(URL + "?il=Ankara").status_code == 403
    hava.assert_not_called()


def test_kayitli_tarla(ortam, monkeypatch):
    client, _, hava = ortam
    tarla = Mock(return_value=({"veri": {"il": "Konya", "ilce": "Ereğli"}}, 200))
    monkeypatch.setattr(rota.TarlaServisi, "tarla_getir", tarla)
    assert client.get(URL + "/tarla/5").status_code == 200
    tarla.assert_called_once_with(5, 7)
    hava.assert_called_once_with("Konya", "Ereğli")


def test_tarla_bulunamadi(ortam, monkeypatch):
    client, _, hava = ortam
    monkeypatch.setattr(rota.TarlaServisi, "tarla_getir",
                        Mock(return_value=({"basarili": False}, 404)))
    assert client.get(URL + "/tarla/5").status_code == 404
    hava.assert_not_called()


@pytest.mark.parametrize("hata, kod", [(ConnectionError, 503), (ValueError, 422)])
def test_servis_hatasi(ortam, hata, kod):
    client, _, hava = ortam
    hava.side_effect = hata("Test hatası")
    assert client.get(URL + "?il=Ankara").status_code == kod

