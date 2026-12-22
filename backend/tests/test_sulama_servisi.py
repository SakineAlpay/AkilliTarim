from datetime import datetime
from unittest.mock import Mock
import pytest
from services.sulama_servisi import SulamaServisi, TR

V=dict(tarla_id=3,toprak_nemi=20,tarla_kapasitesi=30,solma_noktasi=10,
       kok_derinligi_cm=40,izinli_tuketim_orani=0.5)

@pytest.fixture
def s():
    repo=Mock()
    repo.tarla.return_value=dict(tarla_id=3,mahsul_id=4,alan_dekar=2,il="Malatya",ilce="Darende")
    repo.ekle.return_value={"plan_id":5,"planlanan_tarih":"2026-12-22"}
    hava=Mock(return_value={"anlik_hava_durumu":{"zaman":"2026-12-22T10:00","sicaklik":9},
        "haftalik_tahmin":[{"tarih":"2026-12-21","yagis_miktari":12},
                           {"tarih":"2026-12-22","yagis_miktari":3}]})
    return SulamaServisi(repo,hava,lambda:datetime(2026,12,22,10,10,tzinfo=TR))

def test_bugun(s):
    y,k=s.olustur(7,V)
    s.repo.tarla.assert_called_once_with(7,3)
    s.hava.assert_called_once_with("Malatya","Darende")
    assert k==201 and y["veri"]["onerilen_su_litre"]=="80000.00"
    assert y["veri"]["beklenen_yagis"]==3 and y["veri"]["sicaklik"]==9

@pytest.mark.parametrize("v",[{},None,dict(V,kullanici_id=99),dict(V,tarla_id=True),dict(V,toprak_nemi=101)])
def test_gecersiz(s,v):
    assert s.olustur(7,v)[1]==400
    s.hava.assert_not_called()

@pytest.mark.parametrize("t,k",[(None,404),({"mahsul_id":None},400)])
def test_tarla(s,t,k):
    s.repo.tarla.return_value=t
    assert s.olustur(7,V)[1]==k
    s.hava.assert_not_called()

@pytest.mark.parametrize("durum",["eski","eksik","kesinti","yagis","sicaklik"])
def test_hava(s,durum):
    h=s.hava.return_value
    if durum=="eski": h["anlik_hava_durumu"]["zaman"]="2026-12-22T05:00"
    if durum=="eksik": h["haftalik_tahmin"].pop()
    if durum=="kesinti": s.hava.side_effect=ConnectionError()
    if durum=="yagis": h["haftalik_tahmin"][1]["yagis_miktari"]=None
    if durum=="sicaklik": h["anlik_hava_durumu"]["sicaklik"]=float("nan")
    assert s.olustur(7,V)[1]==503
    s.repo.ekle.assert_not_called()

def test_yeterli(s):
    y,k=s.olustur(7,dict(V,toprak_nemi=30))
    assert k==200 and y["veri"]["plan_id"] is None
    s.repo.ekle.assert_not_called()

def test_degisim(s):
    s.repo.ekle.return_value=None
    assert s.olustur(7,V)[1]==409


@pytest.mark.parametrize("sic,min_sic", [(0.4,-1), (3,1), (9,0), (-2,-4)])
def test_sogukta_sadece_hesap(s,sic,min_sic):
    h=s.hava.return_value
    h["anlik_hava_durumu"]["sicaklik"]=sic
    h["haftalik_tahmin"][1]["minimum_sicaklik"]=min_sic
    y,k=s.olustur(7,V)
    assert k==200 and y["veri"]["durum"]=="sicaklik_uyarisi"
    assert y["veri"]["plan_id"] is None
    assert y["veri"]["onerilen_su_litre"]=="80000.00"
    s.repo.ekle.assert_not_called()


def test_esik_ustu(s):
    h=s.hava.return_value
    h["anlik_hava_durumu"]["sicaklik"]=3.1
    h["haftalik_tahmin"][1]["minimum_sicaklik"]=1
    assert s.olustur(7,V)[1]==201
