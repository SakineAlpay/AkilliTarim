import pytest
from unittest.mock import create_autospec
from repositories.besin_repository import BesinRepository
from services.besin_servisi import BesinServisi

V=dict(tarla_id=3,mahsul_id=4,toplam_azot_yuzde=0.06,olsen_p_mg_kg=15,degisebilir_k_mg_kg=420)

@pytest.fixture
def s():
    return BesinServisi(create_autospec(BesinRepository,instance=True))

def test_kayit(s):
    s.repo.kaydet.return_value={"degerlendirme_id":9}
    y,k=s.degerlendir(7,V)
    assert k==201 and y["veri"]["degerlendirme_id"]==9
    args=s.repo.kaydet.call_args.args
    assert args[:3]==(7,3,4)
    assert [args[3][x+"_durumu"] for x in ("azot","fosfor","potasyum")]==["dusuk","yeterli","yuksek"]

@pytest.mark.parametrize("v",[None,{},[],dict(V,kullanici_id=8),dict(V,tarla_id=True),
    dict(V,mahsul_id=None),dict(V,azot_durumu="yeterli"),dict(V,toplam_azot_yuzde=101),
    dict(V,olsen_p_mg_kg=-1),dict(V,degisebilir_k_mg_kg=None)])
def test_hata(s,v):
    assert s.degerlendir(7,v)[1]==400
    s.repo.kaydet.assert_not_called()

def test_eslesme(s):
    s.repo.kaydet.return_value=None
    assert s.degerlendir(7,V)[1]==404

@pytest.mark.parametrize("t",["",0,-1,"3.5",False])
def test_filtre(s,t):
    assert s.gecmis(7,t)[1]==400
    s.repo.gecmis.assert_not_called()

def test_liste(s):
    s.repo.gecmis.return_value=[]
    assert s.gecmis(7,"3")[0]["veri"]==[]
    s.repo.gecmis.assert_called_once_with(7,3)

def test_detay(s):
    s.repo.detay.return_value=None
    assert s.detay(7,9)[1]==404
    s.repo.detay.assert_called_once_with(7,9)
