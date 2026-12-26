import pytest
from unittest.mock import Mock
from app import app, TokenRepository
from middleware import yetkilendirme as auth
from routes import katalog
from psycopg2.errors import UniqueViolation

URL = "/api/admin/mahsuller"
V = dict(mahsul_adi="Kayısı", mahsul_kodu="apricot")


@pytest.fixture
def istemci(monkeypatch):
    monkeypatch.setattr(TokenRepository, "token_iptal_edilmis_mi", Mock(return_value=False))
    def bul(k):
        return dict(kullanici_id=k, rol={7:"CIFTCI",9:"MUHENDIS",15:"ADMIN"}[k],
                    token_surumu=1, aktif=True, onay_durumu="onaylandi")
    monkeypatch.setattr(auth.kullanici_repository, "id_ile_bul", bul)
    db = Mock()
    monkeypatch.setattr(katalog, "kaydet", db)
    def gir(k=15):
        from flask_jwt_extended import create_access_token
        with app.app_context():
            token = create_access_token(identity=str(k), additional_claims={"token_surumu":1})
        c = app.test_client()
        c.environ_base["HTTP_AUTHORIZATION"] = "Bearer " + token
        return c
    return gir, db


@pytest.mark.parametrize("k", [7,9])
@pytest.mark.parametrize("metot", ["GET","POST","PUT"])
def test_yetki(istemci,k,metot):
    gir, db = istemci
    assert gir(k).open(URL + ("/1" if metot=="PUT" else ""),method=metot,json=V).status_code == 403
    db.assert_not_called()


@pytest.mark.parametrize("veri", [{}, [], dict(V,mahsul_adi=" "),dict(V,aktif=True),
    dict(V,mahsul_kodu="a-b"),dict(V,aciklama="a"*2001),dict(V,mahsul_adi=1)])
def test_gecersiz(istemci,veri):
    gir, db = istemci
    assert gir().post(URL,json=veri).status_code == 400
    db.assert_not_called()


def test_filtre(istemci):
    gir, db = istemci
    db.return_value = [V,dict(mahsul_adi="Pirinç",mahsul_kodu="rice")],200
    assert gir().get(URL+"?q=KAYISI&model=0").json["mahsuller"] == [dict(V,model_destegi=False)]
    assert gir().get(URL+"?model=1").json["mahsuller"][0]["mahsul_kodu"] == "rice"


def test_ekle(istemci):
    gir, db = istemci
    db.return_value = V,201
    r = gir().post(URL,json=dict(V,mahsul_kodu=" APRICOT "))
    assert r.status_code == 201 and not r.json["mahsul"]["model_destegi"]
    db.assert_called_once_with(None,dict(V,aciklama=""))


def test_duzenle(istemci):
    gir, db = istemci
    assert gir().put(URL+"/2",json=V).status_code == 400
    db.return_value = V,200
    assert gir().put(URL+"/2",json={"mahsul_adi":"Kayısı"}).status_code == 200
    db.assert_called_once_with(2,dict(mahsul_adi="Kayısı",aciklama=""))


def test_cakisma(istemci):
    gir, db = istemci
    db.side_effect = UniqueViolation()
    assert gir().post(URL,json=V).status_code == 409


def test_postgres_gecici_tablo(monkeypatch):
    import os
    from contextlib import closing
    monkeypatch.setenv("DB_NAME", "akilli_tarim_test")
    baglan = katalog.baglanti_olustur
    def gecici():
        db = baglan()
        try:
            with db.cursor() as c:
                c.execute("SELECT current_database()")
                assert c.fetchone()[0] == "akilli_tarim_test"
                c.execute("CREATE TEMP TABLE mahsuller (LIKE public.mahsuller INCLUDING ALL)")
                c.execute("SET search_path TO pg_temp")
            return db
        except Exception:
            db.close()
            raise
    with closing(gecici()) as db:
        class Vekil:
            def __enter__(self):
                return db.__enter__()
            def __exit__(self, *args):
                return db.__exit__(*args)
            def close(self):
                pass
            def cursor(self, **kw):
                return db.cursor(**kw)
        monkeypatch.setattr(katalog, "baglanti_olustur", Vekil)
        r, durum = katalog.kaydet(None, dict(V,aciklama="Deneme"))
        assert durum == 201
        assert katalog.kaydet(None, dict(V,mahsul_kodu="ikinci",aciklama=""))[1] == 409
        yeni, durum = katalog.kaydet(r["mahsul_id"],dict(mahsul_adi="Kayısı",aciklama="Yeni"))
        assert durum == 200 and yeni["mahsul_kodu"] == "apricot"
        assert katalog.kaydet(None,None)[0] == [yeni]


def test_fotograf(istemci, tmp_path, monkeypatch):
    from PIL import Image
    from io import BytesIO
    from base64 import b64encode
    gir, db = istemci
    monkeypatch.setattr(app, "static_folder", str(tmp_path))
    c = gir()
    for v in ["bozuk", "YWJj", 123]:
        assert c.post(URL,json=dict(V,fotograf=v)).status_code == 400
    assert c.post(URL,json=dict(V,gorsel_yolu="../x")).status_code == 400
    db.assert_not_called()
    ham = BytesIO()
    Image.new("RGB",(1500,600),"orange").save(ham,"PNG")
    foto = b64encode(ham.getvalue()).decode()
    db.side_effect = lambda k,v: (v,201) if k is None else (dict(V,**{"gorsel_yolu":v["gorsel_yolu"]}),200)
    for cevap in [c.post(URL,json=dict(V,fotograf=foto)),c.put(URL+"/1",json={"mahsul_adi":"Kayısı","fotograf":foto})]:
        assert cevap.status_code in (200,201)
        yol = cevap.json["mahsul"]["gorsel_yolu"]
        assert yol.startswith("/static/mahsuller/")
        with Image.open(tmp_path/"mahsuller"/yol.split("/")[-1]) as im:
            assert im.format=="JPEG" and im.width==1200
    db.side_effect=UniqueViolation()
    assert c.post(URL,json=dict(V,fotograf=foto)).status_code==409
    assert len(list(tmp_path.rglob("*.jpg")))==2
