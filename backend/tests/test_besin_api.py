from unittest.mock import Mock, create_autospec
import pytest
from flask_jwt_extended import create_access_token
from app import app, TokenRepository
from middleware import yetkilendirme as auth
from repositories.besin_repository import BesinRepository
from services.besin_servisi import BesinServisi
from routes import besin_routes

URL = "/api/besin"
YOLLAR = [("GET",""), ("POST",""), ("GET","/5")]
V = dict(tarla_id=3, mahsul_id=4, toplam_azot_yuzde=0.06,
         olsen_p_mg_kg=15, degisebilir_k_mg_kg=420)
@pytest.fixture
def ortam(monkeypatch):
    kisi = {"rol":"CIFTCI", "token_surumu":1}
    monkeypatch.setattr(TokenRepository, "token_iptal_edilmis_mi", Mock(return_value=False))
    monkeypatch.setattr(auth.kullanici_repository, "id_ile_bul", Mock(return_value=kisi))
    monkeypatch.setattr(auth.kimlik_servisi, "hesap_durumunu_kontrol_et", Mock(return_value=None))
    db = create_autospec(BesinRepository, instance=True)
    monkeypatch.setattr(besin_routes, "BesinServisi", lambda: BesinServisi(db))
    with app.app_context():
        token = create_access_token(identity="7",additional_claims={"token_surumu":1})
    c = app.test_client()
    c.environ_base["HTTP_AUTHORIZATION"] = "Bearer " + token
    return c,kisi,db


@pytest.mark.parametrize("metot,yol",YOLLAR)
def test_oturumsuz(metot,yol):
    assert app.test_client().open(URL+yol,method=metot).status_code == 401


@pytest.mark.parametrize("metot,yol",YOLLAR)
def test_rol(ortam,metot,yol):
    c,k,db = ortam
    k["rol"]="ADMIN"
    assert c.open(URL+yol,method=metot).status_code == 403
    assert not db.method_calls


def test_kaydet(ortam):
    c,_,db=ortam
    db.kaydet.side_effect=lambda k,t,m,v:dict(v,degerlendirme_id=5)
    r=c.post(URL,json=V)
    assert r.status_code==201 and r.json["basarili"]
    assert db.kaydet.call_args.args[:3]==(7,3,4)
    veri=r.json["veri"]
    assert [veri[a+"_durumu"] for a in ("azot","fosfor","potasyum")]==["dusuk","yeterli","yuksek"]


@pytest.mark.parametrize("v",[{},dict(V,kullanici_id=8),dict(V,azot_durumu="yuksek"),
                               dict(V,olsen_p_mg_kg=-1),dict(V,tarla_id=True)])
def test_gecersiz(ortam,v):
    c,_,db=ortam
    assert c.post(URL,json=v).status_code==400
    db.kaydet.assert_not_called()


def test_bozuk_json(ortam):
    c,_,db=ortam
    assert c.post(URL,data="{",content_type="application/json").status_code==400
    db.kaydet.assert_not_called()


def test_tarla_yok(ortam):
    c,_,db=ortam
    db.kaydet.return_value=None
    assert c.post(URL,json=V).status_code==404


@pytest.mark.parametrize("yol,t",[("",None),("?tarla_id=3",3)])
def test_gecmis(ortam,yol,t):
    c,_,db=ortam
    db.gecmis.return_value=[]
    r=c.get(URL+yol)
    assert r.status_code==200 and r.json["veri"]==[]
    db.gecmis.assert_called_once_with(7,t)


@pytest.mark.parametrize("q",["tarla_id=0","tarla_id=3&tarla_id=4","kullanici_id=8"])
def test_filtre(ortam,q):
    c,_,db=ortam
    assert c.get(URL+"?"+q).status_code==400
    db.gecmis.assert_not_called()


@pytest.mark.parametrize("veri,kod",[(None,404),({"degerlendirme_id":5},200)])
def test_detay(ortam,veri,kod):
    c,_,db=ortam
    db.detay.return_value=veri
    r=c.get(URL+"/5")
    assert r.status_code==kod
    db.detay.assert_called_once_with(7,5)
