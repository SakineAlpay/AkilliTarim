from unittest.mock import Mock, create_autospec
import pytest
from flask_jwt_extended import create_access_token
from app import app, TokenRepository
from middleware import yetkilendirme as auth
from repositories.bolge_repository import BolgeRepository
from routes import bolge_routes

URL="/api/bolge-uyarilari"
V=dict(il="Malatya",ilce="Hekimhan",seviye="orta",baslik="Deneme",mesaj="Test",bitis="2099-01-01")

@pytest.fixture
def ortam(monkeypatch):
    db=create_autospec(BolgeRepository,instance=True)
    monkeypatch.setattr(bolge_routes,"BolgeRepository",lambda:db)
    monkeypatch.setattr(TokenRepository,"token_iptal_edilmis_mi",Mock(return_value=False))
    roller={7:"CIFTCI",9:"MUHENDIS",15:"ADMIN"}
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

@pytest.mark.parametrize("k,metot,yol",[(7,"POST",""),(9,"GET",""),(7,"PUT","/1"),(7,"DELETE","/1/1"),(9,"POST",""),(15,"PATCH","/1/1/oku")])
def test_yetki(ortam,k,metot,yol):
    gir,db=ortam
    assert gir(k).open(URL+yol,method=metot,json=V).status_code==403
    assert not db.mock_calls

@pytest.mark.parametrize("v",[dict(il="x"),dict(ilce="Gölbaşı"),dict(il=[]),dict(baslik=" "),dict(mesaj="x"*1501),dict(seviye="var"),dict(bitis="2001-01-01"),dict(bitis=None)])
def test_gecersiz(ortam,v):
    gir,db=ortam
    assert gir(15).post(URL,json=V|v).status_code==400
    db.kaydet.assert_not_called()

def test_admin(ortam):
    gir,db=ortam
    c=gir(15)
    db.kaydet.return_value=3
    assert c.post(URL,json=V|dict(ilce=None)).json["veri"]==3
    assert db.kaydet.call_args.args[0]==15
    assert c.put(URL+"/3",json=V|dict(surum=1)).status_code==200
    db.sil.return_value=False
    assert c.delete(URL+"/3/1").status_code==409
    db.sil.return_value=True
    assert c.delete(URL+"/3/2").status_code==200
    db.liste.return_value=[]
    assert c.get(URL).status_code==200
    db.liste.assert_called_once_with(None)

def test_ciftci(ortam):
    gir,db=ortam
    c=gir(7)
    db.liste.return_value=[]
    assert c.get(URL+"?kullanici_id=15").status_code==200
    db.liste.assert_called_once_with(7)
    db.oku.return_value=True
    assert c.patch(URL+"/3/1/oku").status_code==200
    db.oku.assert_called_once_with(7,3,1)
