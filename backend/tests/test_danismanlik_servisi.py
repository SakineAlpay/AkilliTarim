from unittest.mock import create_autospec
import pytest
from repositories.danismanlik_repository import DanismanlikRepository
from services.danismanlik_servisi import DanismanlikServisi

C, M = "CIFTCI", "MUHENDIS"
V = dict(muhendis_id=9, baslik=" Sulama ", aciklama=" Sorum ")
Y = dict(baslik="Öneri", tavsiye_metni="Test")


@pytest.fixture
def s():
    return DanismanlikServisi(create_autospec(DanismanlikRepository, instance=True))


@pytest.mark.parametrize("a", [None, 5])
def test_olustur(s,a):
    s.repo.olustur.return_value=12
    y,k=s.olustur(7,C,dict(V,analiz_id=a))
    assert k==201 and y["veri"]["talep_id"]==12
    s.repo.olustur.assert_called_once_with(7,9,"Sulama","Sorum",a)


@pytest.mark.parametrize("v",[None,[],{},dict(V,ciftci_id=8),dict(V,durum="tamamlandi"),
    dict(V,analiz_id=True),dict(V,muhendis_id=0),dict(V,baslik="a"*151),
    dict(V,aciklama="  "),dict(V,baslik="\x00")])
def test_gecersiz(s,v):
    assert s.olustur(7,C,v)[1]==400
    s.repo.olustur.assert_not_called()


@pytest.mark.parametrize("ad,args",[
    ("muhendisler",(M,)),("olustur",(9,M,V)),("iptal",(9,M,3)),
    ("analiz",(7,C,3)),("karar",(7,C,3,{"kabul":True})),("yanitla",(7,C,3,Y)),
    ("liste",(1,"ADMIN")),("detay",(1,"ADMIN",3))])
def test_rol(s,ad,args):
    assert getattr(s,ad)(*args)[1]==403
    assert not s.repo.method_calls


@pytest.mark.parametrize("v",[{},None,{"kabul":1},{"kabul":False},
    {"kabul":False,"red_nedeni":" "},{"kabul":True,"red_nedeni":"X"}])
def test_gecersiz_karar(s,v):
    assert s.karar(9,M,3,v)[1]==400
    s.repo.karar.assert_not_called()


@pytest.mark.parametrize("k,n",[(True,None),(False,"Uzmanlık dışı")])
def test_karar(s,k,n):
    assert s.karar(9,M,3,dict(kabul=k,red_nedeni=n))[1]==200
    s.repo.karar.assert_called_once_with(9,3,k,n)


@pytest.mark.parametrize("rol",[C,M])
def test_erisim(s,rol):
    s.repo.liste.return_value=[]
    assert s.detay(7,rol,3)[1]==404
    s.repo.liste.assert_called_once_with(7,rol,3)
    assert s.liste(7,rol)[0]["veri"]==[]
    s.repo.liste.assert_called_with(7,rol)


def test_analiz(s):
    s.repo.analiz.return_value=None
    assert s.analiz(9,M,3)[1]==404
    s.repo.analiz.assert_called_once_with(9,3)
    s.repo.olustur.side_effect=ValueError("Analiz bulunamadı.")
    assert s.olustur(7,C,dict(V,analiz_id=11))[1]==400


def test_yanit(s):
    assert s.yanitla(9,M,3,dict(Y,tavsiye_metni=" "))[1]==400
    assert s.yanitla(9,M,3,Y)[1]==200
    s.repo.yanitla.assert_called_once_with(9,3,"Öneri","Test")
    s.repo.yanitla.return_value=False
    assert s.yanitla(9,M,3,Y)[1]==404


def test_iptal(s):
    assert s.iptal(7,C,3)[1]==200
    s.repo.iptal.assert_called_once_with(7,3)
    s.repo.iptal.return_value=False
    assert s.iptal(7,C,3)[1]==404
