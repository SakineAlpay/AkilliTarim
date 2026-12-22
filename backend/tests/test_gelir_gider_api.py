from datetime import date
from unittest.mock import Mock
import pytest
from flask_jwt_extended import create_access_token
from app import app, TokenRepository
from middleware import yetkilendirme as auth
from repositories.gelir_gider_repository import GelirGiderRepository

URL = "/api/gelir-gider"
VERI = {"islem_turu":"gelir", "kategori":"mahsul_satisi", "tutar":"120.10",
        "islem_tarihi":"2026-12-25", "tarla_id":3}
YOLLAR = [("GET",""), ("POST",""), ("GET","/5"), ("PATCH","/5"),
          ("DELETE","/5")]


@pytest.fixture
def ortam(monkeypatch):
    kisi = {"rol":"CIFTCI", "token_surumu":1}
    monkeypatch.setattr(TokenRepository, "token_iptal_edilmis_mi", Mock(return_value=False))
    monkeypatch.setattr(auth.kullanici_repository, "id_ile_bul", Mock(return_value=kisi))
    monkeypatch.setattr(auth.kimlik_servisi, "hesap_durumunu_kontrol_et", Mock(return_value=None))
    db = {}
    for ad, sonuc in {"kayitlari_getir":[VERI], "kayit_getir":VERI,
                      "kayit_ekle":5, "kayit_guncelle":True,
                      "kayit_sil":True}.items():
        db[ad] = Mock(return_value=sonuc)
        monkeypatch.setattr(GelirGiderRepository, ad, db[ad])
    with app.app_context():
        token = create_access_token(identity="7", additional_claims={"token_surumu":1})
    client = app.test_client()
    client.environ_base["HTTP_AUTHORIZATION"] = "Bearer " + token
    return client, kisi, db


@pytest.mark.parametrize("metot,yol", YOLLAR)
def test_oturumsuz(metot,yol):
    assert app.test_client().open(URL+yol, method=metot).status_code == 401


@pytest.mark.parametrize("metot,yol", YOLLAR)
def test_rol(ortam,metot,yol):
    c,k,db = ortam
    k["rol"] = "ADMIN"
    assert c.open(URL+yol, method=metot).status_code == 403
    assert not any(m.called for m in db.values())


def test_liste(ortam):
    c,_,db = ortam
    gider = dict(VERI,islem_turu="gider",kategori="gubre",tutar="20.20")
    db["kayitlari_getir"].return_value = [VERI,gider]
    r = c.get(URL+"?yil=2026&ay=12&tarla_id=3")
    assert r.status_code == 200
    veri = r.json["veri"]
    assert veri["kayitlar"] == [VERI,gider]
    assert veri["ozet"] == {"gelir":"120.10","gider":"20.20","net":"99.90",
                            "kategoriler":{"mahsul_satisi":"120.10","gubre":"20.20"}}
    db["kayitlari_getir"].assert_called_once_with(7,date(2026,12,1),date(2026,12,31),3)


@pytest.mark.parametrize("filtre",["ay=2","yil=2026&ay=13","tarla_id=-1"])
def test_filtre_hatasi(ortam,filtre):
    c,_,db = ortam
    assert c.get(URL+"?"+filtre).status_code == 400
    db["kayitlari_getir"].assert_not_called()


def test_ekle(ortam):
    c,_,db = ortam
    r = c.post(URL,json=dict(VERI,tutar="120,10"))
    assert r.status_code == 201 and r.json["veri"]["kayit_id"] == 5
    k,v = db["kayit_ekle"].call_args.args
    assert k == 7 and str(v["tutar"]) == "120.10" and v["islem_tarihi"] == date(2026,12,25)


def test_bozuk_json(ortam):
    c,_,db = ortam
    assert c.post(URL,data="{",content_type="application/json").status_code == 400
    db["kayit_ekle"].assert_not_called()


def test_sahip_degistirilemez(ortam):
    c,_,db = ortam
    assert c.post(URL,json=dict(VERI,kullanici_id=8)).status_code == 400
    db["kayit_ekle"].assert_not_called()


def test_detay(ortam):
    c,_,db = ortam
    assert c.get(URL+"/5").json["veri"] == VERI
    db["kayit_getir"].assert_called_once_with(5,7)


def test_duzenle(ortam):
    c,_,db = ortam
    v = {"aciklama":"Kayısı satışı"}
    assert c.patch(URL+"/5",json=v).status_code == 200
    db["kayit_guncelle"].assert_called_once_with(5,7,v)


def test_sil(ortam):
    c,_,db = ortam
    assert c.delete(URL+"/5").status_code == 200
    db["kayit_sil"].assert_called_once_with(5,7)


def test_bulunamadi(ortam):
    c,_,db = ortam
    db["kayit_getir"].return_value = None
    assert c.get(URL+"/5").status_code == 404


@pytest.mark.parametrize("metot",["PATCH","DELETE"])
def test_erisim_yok(ortam,metot):
    c,_,db = ortam
    db["kayit_getir"].return_value = None
    db["kayit_sil"].return_value = False
    assert c.open(URL+"/5", method=metot, json={"tutar":"1.00"}).status_code == 404
    db["kayit_guncelle"].assert_not_called()

