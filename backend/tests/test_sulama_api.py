from datetime import datetime
from unittest.mock import Mock, create_autospec
import pytest
from flask_jwt_extended import create_access_token
from app import app, TokenRepository
from middleware import yetkilendirme as auth
from repositories.sulama_repository import SulamaRepository
from services.sulama_servisi import SulamaServisi, TR
from routes import sulama_routes

URL = "/api/sulama"
YOLLAR = [("GET",""), ("POST",""), ("PATCH","/5/durum")]
V = dict(tarla_id=3, toprak_nemi=20, tarla_kapasitesi=30, solma_noktasi=10,
         kok_derinligi_cm=40, izinli_tuketim_orani=0.5)


@pytest.fixture
def ortam(monkeypatch):
    kisi = {"rol":"CIFTCI", "token_surumu":1}
    monkeypatch.setattr(TokenRepository, "token_iptal_edilmis_mi", Mock(return_value=False))
    monkeypatch.setattr(auth.kullanici_repository, "id_ile_bul", Mock(return_value=kisi))
    monkeypatch.setattr(auth.kimlik_servisi, "hesap_durumunu_kontrol_et", Mock(return_value=None))
    db = create_autospec(SulamaRepository, instance=True)
    db.tarla.return_value = dict(tarla_id=3,mahsul_id=4,alan_dekar=2,il="Malatya",ilce="Darende")
    db.ekle.return_value = dict(plan_id=5,durum="planlandi",planlanan_tarih="2026-12-22")
    hava = Mock(return_value={"anlik_hava_durumu":{"zaman":"2026-12-22T10:00","sicaklik":9},
                            "haftalik_tahmin":[{"tarih":"2026-12-22","yagis_miktari":3}]})
    servis = SulamaServisi(db,hava,lambda:datetime(2026,12,22,10,10,tzinfo=TR))
    monkeypatch.setattr(sulama_routes,"SulamaServisi",lambda:servis)
    with app.app_context():
        token = create_access_token(identity="7",additional_claims={"token_surumu":1})
    c = app.test_client()
    c.environ_base["HTTP_AUTHORIZATION"] = "Bearer " + token
    return c,kisi,db,hava


@pytest.mark.parametrize("metot,yol",YOLLAR)
def test_oturumsuz(metot,yol):
    assert app.test_client().open(URL+yol,method=metot).status_code == 401


@pytest.mark.parametrize("metot,yol",YOLLAR)
def test_rol(ortam,metot,yol):
    c,k,db,_ = ortam
    k["rol"]="ADMIN"
    assert c.open(URL+yol,method=metot).status_code == 403
    assert not db.method_calls


def test_gecmis(ortam):
    c,_,db,_ = ortam
    db.liste.return_value=[{"plan_id":5}]
    r=c.get(URL)
    assert r.status_code==200 and r.json["veri"]==[{"plan_id":5}]
    db.liste.assert_called_once_with(7)


def test_plan(ortam):
    c,_,db,hava=ortam
    r=c.post(URL,json=V)
    assert r.status_code==201 and r.json["veri"]["onerilen_su_litre"]=="80000.00"
    assert r.json["veri"]["plan_id"]==5
    db.tarla.assert_called_once_with(7,3)
    hava.assert_called_once_with("Malatya","Darende")
    assert db.ekle.call_args.args[0]==7


def test_nem_yeterli(ortam):
    c,_,db,_=ortam
    r=c.post(URL,json=dict(V,toprak_nemi=30))
    assert r.status_code==200 and r.json["veri"]["plan_id"] is None
    db.ekle.assert_not_called()


@pytest.mark.parametrize("veri",[{},dict(V,kullanici_id=8),dict(V,toprak_nemi=-1)])
def test_gecersiz(ortam,veri):
    c,_,db,hava=ortam
    assert c.post(URL,json=veri).status_code==400
    hava.assert_not_called()
    db.ekle.assert_not_called()


def test_baska_tarla(ortam):
    c,_,db,hava=ortam
    db.tarla.return_value=None
    assert c.post(URL,json=V).status_code==404
    hava.assert_not_called()


def test_hava_yok(ortam):
    c,_,db,hava=ortam
    hava.side_effect=ConnectionError()
    assert c.post(URL,json=V).status_code==503
    db.ekle.assert_not_called()


@pytest.mark.parametrize("durum",["tamamlandi","iptal_edildi"])
def test_durum(ortam,durum):
    c,_,db,_=ortam
    db.durum.return_value={"durum":durum}
    r=c.patch(URL+"/5/durum",json={"durum":durum})
    assert r.status_code==200 and r.json["veri"]["durum"]==durum
    db.durum.assert_called_once_with(7,5,durum)


@pytest.mark.parametrize("veri",[{},{"durum":"planlandi"},{"durum":"tamamlandi","kullanici_id":8}])
def test_gecersiz_durum(ortam,veri):
    c,_,db,_=ortam
    assert c.patch(URL+"/5/durum",json=veri).status_code==400
    db.durum.assert_not_called()


def test_kapali_plan(ortam):
    c,_,db,_=ortam
    db.durum.return_value=None
    assert c.patch(URL+"/5/durum",json={"durum":"iptal_edildi"}).status_code==404
