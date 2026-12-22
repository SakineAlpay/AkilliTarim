from unittest.mock import Mock, create_autospec
import pytest
from flask_jwt_extended import create_access_token
from app import app, TokenRepository
from middleware import yetkilendirme as auth
from repositories.danismanlik_repository import DanismanlikRepository
from services.danismanlik_servisi import DanismanlikServisi
from routes import danismanlik_routes

URL = "/api/danismanlik"
C, M = "CIFTCI", "MUHENDIS"
YOLLAR = [("GET","/muhendisler",M), ("POST","",M), ("GET","","ADMIN"),
          ("GET","/5","ADMIN"), ("GET","/5/analiz",C), ("PATCH","/5/karar",C),
          ("PATCH","/5/iptal",M), ("POST","/5/tavsiye",C)]
V = dict(muhendis_id=9,baslik="Sulama",aciklama="Soru",analiz_id=12)
Y = dict(baslik="Yanıt",tavsiye_metni="Test")


@pytest.fixture
def ortam(monkeypatch):
    db = create_autospec(DanismanlikRepository, instance=True)
    monkeypatch.setattr(danismanlik_routes,"DanismanlikServisi",lambda:DanismanlikServisi(db))
    monkeypatch.setattr(TokenRepository,"token_iptal_edilmis_mi",Mock(return_value=False))
    roller = {7:C,9:M,10:M,11:C,15:"ADMIN"}
    def bul(k):
        return dict(kullanici_id=k,rol=roller[k],token_surumu=1,aktif=True,onay_durumu="onaylandi")
    monkeypatch.setattr(auth.kullanici_repository,"id_ile_bul",bul)
    def oturum(k):
        with app.app_context():
            token=create_access_token(identity=str(k),additional_claims={"token_surumu":1})
        c=app.test_client()
        c.environ_base["HTTP_AUTHORIZATION"]="Bearer "+token
        return c
    return oturum,db


@pytest.mark.parametrize("metot,yol,rol",YOLLAR)
def test_oturumsuz(metot,yol,rol):
    assert app.test_client().open(URL+yol,method=metot).status_code==401


@pytest.mark.parametrize("metot,yol,rol",YOLLAR)
def test_rol(ortam,metot,yol,rol):
    oturum,db=ortam
    c=oturum({C:7,M:9,"ADMIN":15}[rol])
    assert c.open(URL+yol,method=metot).status_code==403
    assert not db.method_calls


def test_muhendisler(ortam):
    oturum,db=ortam
    db.muhendisler.return_value=[{"muhendis_id":9}]
    assert oturum(7).get(URL+"/muhendisler").json["veri"]==[{"muhendis_id":9}]


def test_talep(ortam):
    oturum,db=ortam
    db.olustur.return_value=5
    r=oturum(7).post(URL,json=V)
    assert r.status_code==201 and r.json["veri"]["talep_id"]==5
    db.olustur.assert_called_once_with(7,9,"Sulama","Soru",12)


@pytest.mark.parametrize("veri",[{},dict(V,ciftci_id=11),dict(V,analiz_id=True),dict(V,baslik=" ")])
def test_gecersiz(ortam,veri):
    oturum,db=ortam
    assert oturum(7).post(URL,json=veri).status_code==400
    db.olustur.assert_not_called()


@pytest.mark.parametrize("k,rol",[(7,C),(9,M)])
def test_liste(ortam,k,rol):
    oturum,db=ortam
    db.liste.return_value=[]
    assert oturum(k).get(URL+"?kullanici_id=11").json["veri"]==[]
    db.liste.assert_called_once_with(k,rol)


@pytest.mark.parametrize("k,rol,kod",[(7,C,200),(9,M,200),(10,M,404),(11,C,404)])
def test_detay(ortam,k,rol,kod):
    oturum,db=ortam
    db.liste.side_effect=lambda kim,r,no: [{"talep_id":5}] if kim in (7,9) else []
    assert oturum(k).get(URL+"/5").status_code==kod
    db.liste.assert_called_once_with(k,rol,5)


@pytest.mark.parametrize("k,kod",[(9,200),(10,404)])
def test_analiz(ortam,k,kod):
    oturum,db=ortam
    db.analiz.side_effect=lambda kim,no: {"ph":6.5} if kim==9 else None
    assert oturum(k).get(URL+"/5/analiz").status_code==kod
    db.analiz.assert_called_once_with(k,5)


@pytest.mark.parametrize("kabul,neden,kod",[(True,None,200),(False,"Uzmanlık dışı",200),(False,None,400)])
def test_karar(ortam,kabul,neden,kod):
    oturum,db=ortam
    r=oturum(9).patch(URL+"/5/karar",json=dict(kabul=kabul,red_nedeni=neden))
    assert r.status_code==kod
    if kod==200:
        db.karar.assert_called_once_with(9,5,kabul,neden)
    else:
        db.karar.assert_not_called()


@pytest.mark.parametrize("ok,kod",[(True,200),(False,404)])
def test_iptal(ortam,ok,kod):
    oturum,db=ortam
    db.iptal.return_value=ok
    assert oturum(7).patch(URL+"/5/iptal").status_code==kod
    db.iptal.assert_called_once_with(7,5)


@pytest.mark.parametrize("ok,kod",[(True,200),(False,404)])
def test_tavsiye(ortam,ok,kod):
    oturum,db=ortam
    db.yanitla.return_value=ok
    assert oturum(9).post(URL+"/5/tavsiye",json=Y).status_code==kod
    db.yanitla.assert_called_once_with(9,5,"Yanıt","Test")

@pytest.mark.parametrize("k",[7,9])
def test_bildirimler(ortam,k):
    gir,db=ortam
    c=gir(k)
    db.bildirimler.return_value=[dict(bildirim_id=42)]
    url=URL+"/bildirimler"
    assert c.get(url+"?kullanici_id=11").json["veri"]==db.bildirimler.return_value
    db.bildirimler.assert_called_once_with(k)
    db.oku.return_value=True
    assert c.patch(url+"/42/oku",json={"kullanici_id":11}).status_code==200
    db.oku.assert_called_once_with(k,42)
    db.oku.return_value=False
    assert c.patch(url+"/43/oku").status_code==404

def test_bildirim_yetki(ortam):
    gir,db=ortam
    assert gir(15).get(URL+"/bildirimler").status_code==403
    assert gir(15).patch(URL+"/bildirimler/42/oku").status_code==403
    db.oku.assert_not_called()
