from datetime import date
from decimal import Decimal
from unittest.mock import create_autospec
import pytest
from services.gelir_gider_servisi import GelirGiderServisi
from repositories.gelir_gider_repository import GelirGiderRepository, GecersizTarlaHatasi

V = dict(islem_turu="gelir", kategori="mahsul_satisi", tutar="100.10", islem_tarihi="2028-02-29")

@pytest.fixture
def s():
    return GelirGiderServisi(create_autospec(GelirGiderRepository, instance=True))

@pytest.mark.parametrize("v", [None, {}, [], *[dict(V,tutar=x) for x in
    [0,-1,True,"NaN","Infinity","1.234","1.000,50",None,"1000000000000"]],
    dict(V,kategori="gubre"),dict(V,islem_turu="gider"),dict(V,kullanici_id=5),
    dict(V,tarla_id=True),dict(V,islem_tarihi="2027-02-29"),dict(V,aciklama=5)])
def test_gecersiz(s,v):
    assert s.kayit_ekle(7,v)[1]==400
    s.repository.kayit_ekle.assert_not_called()

def test_ekle(s):
    s.repository.kayit_ekle.return_value=4
    y,k=s.kayit_ekle(7,dict(V,tutar="99,95"))
    assert k==201 and y["veri"]["kayit_id"]==4
    assert s.repository.kayit_ekle.call_args.args[1]["tutar"]==Decimal("99.95")

def test_filtre_ozet(s):
    s.repository.kayitlari_getir.return_value=[V,dict(V,islem_turu="gider",kategori="gubre",tutar="30.20")]
    y,k=s.kayitlari_getir(7,"2028","02","5")
    s.repository.kayitlari_getir.assert_called_once_with(7,date(2028,2,1),date(2028,2,29),5)
    assert k==200 and y["veri"]["ozet"]["net"]=="69.90"

def test_yil(s):
    s.repository.kayitlari_getir.return_value=[]
    assert s.kayitlari_getir(7,2026)[0]["veri"]["ozet"]["net"]=="0.00"
    s.repository.kayitlari_getir.assert_called_once_with(7,date(2026,1,1),date(2026,12,31),None)

@pytest.mark.parametrize("y,m",[(None,1),(2026,13),(2026,0),("abc",1)])
def test_filtre_hata(s,y,m):
    assert s.kayitlari_getir(7,y,m)[1]==400

def test_tarla(s):
    s.repository.kayit_ekle.side_effect=GecersizTarlaHatasi("Tarla yok")
    assert s.kayit_ekle(7,V)[0]["hata_kodu"]=="GECERSIZ_TARLA"

def test_guncelle(s):
    s.repository.kayit_getir.return_value=V
    assert s.kayit_guncelle(4,7,{"islem_turu":"gider"})[1]==400
    assert s.kayit_guncelle(4,7,{"tutar":"12,50"})[1]==200
    s.repository.kayit_guncelle.assert_called_once_with(4,7,{"tutar":Decimal("12.50")})

def test_yok(s):
    s.repository.kayit_getir.return_value=None
    s.repository.kayit_sil.return_value=False
    assert s.kayit_getir(4,7)[1]==404
    assert s.kayit_guncelle(4,7,V)[1]==404
    assert s.kayit_sil(4,7)[1]==404
