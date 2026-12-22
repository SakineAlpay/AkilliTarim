from datetime import date
from unittest.mock import Mock
import pytest
from flask_jwt_extended import create_access_token
from app import app, TokenRepository
from middleware import yetkilendirme as auth
from repositories.takvim_repository import TakvimRepository

URL = "/api/takvim"
VERI = {"baslik": "Sulama", "etkinlik_turu": "sulama", "baslangic_tarihi": "2026-12-25"}
YOLLAR = [("GET",""), ("POST",""), ("GET","/5"), ("PATCH","/5"),
          ("PATCH","/5/durum"), ("DELETE","/5")]


@pytest.fixture
def ortam(monkeypatch):
    kisi = {"rol":"CIFTCI", "token_surumu":1}
    monkeypatch.setattr(TokenRepository, "token_iptal_edilmis_mi", Mock(return_value=False))
    monkeypatch.setattr(auth.kullanici_repository, "id_ile_bul", Mock(return_value=kisi))
    monkeypatch.setattr(auth.kimlik_servisi, "hesap_durumunu_kontrol_et", Mock(return_value=None))
    db = {}
    for ad, sonuc in {"etkinlikleri_getir":[VERI], "etkinlik_getir":VERI,
                      "etkinlik_ekle":5, "etkinlik_guncelle":True,
                      "durum_guncelle":True, "etkinlik_sil":True}.items():
        db[ad] = Mock(return_value=sonuc)
        monkeypatch.setattr(TakvimRepository, ad, db[ad])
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
    r = c.get(URL+"?baslangic=2026-12-01&bitis=2026-12-31")
    assert r.status_code == 200 and r.json["veri"] == [VERI]
    db["etkinlikleri_getir"].assert_called_once_with(7,date(2026,12,1),date(2026,12,31))


def test_ekle(ortam):
    c,_,db = ortam
    r = c.post(URL,json=VERI)
    assert r.status_code == 201 and r.json["veri"]["etkinlik_id"] == 5
    db["etkinlik_ekle"].assert_called_once_with(7,VERI)


def test_sahip_degistirilemez(ortam):
    c,_,db = ortam
    assert c.post(URL,json=dict(VERI,kullanici_id=8)).status_code == 400
    db["etkinlik_ekle"].assert_not_called()


def test_detay(ortam):
    c,_,db = ortam
    assert c.get(URL+"/5").json["veri"] == VERI
    db["etkinlik_getir"].assert_called_once_with(5,7)


def test_duzenle(ortam):
    c,_,db = ortam
    v = {"baslik":"Sabah sulaması"}
    assert c.patch(URL+"/5",json=v).status_code == 200
    db["etkinlik_guncelle"].assert_called_once_with(5,7,v)


def test_durum(ortam):
    c,_,db = ortam
    assert c.patch(URL+"/5/durum",json={"tamamlandi":True}).status_code == 200
    db["durum_guncelle"].assert_called_once_with(5,7,True)


def test_sil(ortam):
    c,_,db = ortam
    assert c.delete(URL+"/5").status_code == 200
    db["etkinlik_sil"].assert_called_once_with(5,7)


def test_bulunamadi(ortam):
    c,_,db = ortam
    db["etkinlik_getir"].return_value = None
    assert c.get(URL+"/5").status_code == 404
