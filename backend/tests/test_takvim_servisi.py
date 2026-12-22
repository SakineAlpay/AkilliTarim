from unittest.mock import create_autospec
import pytest
from services.takvim_servisi import TakvimServisi
from repositories.takvim_repository import TakvimRepository, GecersizTarlaHatasi

V = dict(baslik=" Ekim ", etkinlik_turu="ekim", baslangic_tarihi="2026-12-24")
Z = "2026-12-24T07:00:00+03:00"

@pytest.fixture
def s():
    return TakvimServisi(create_autospec(TakvimRepository, instance=True))

@pytest.mark.parametrize("alan", [
    {"baslik":" "}, {"baslik":"a"*151}, {"etkinlik_turu":[]}, {"etkinlik_turu":"x"},
    {"tarla_id": True}, {"tarla_id": -1}, {"kullanici_id":22}, {"tamamlandi":True},
    {"baslangic_tarihi":"2026-02-29"}, {"bitis_tarihi":"2026-12-23"},
    {"hatirlatma_aktif":1}, {"hatirlatma_aktif":True}, {"hatirlatma_zamani":Z},
    {"hatirlatma_aktif":True, "hatirlatma_zamani":"2026-12-24T07:00"}
])
def test_gecersiz(s,alan):
    assert s.etkinlik_ekle(7,{**V,**alan})[1]==400
    s.repository.etkinlik_ekle.assert_not_called()

def test_ekle(s):
    s.repository.etkinlik_ekle.return_value=12
    y,k=s.etkinlik_ekle(7,dict(V,hatirlatma_aktif=True,hatirlatma_zamani=Z))
    assert k==201 and y["veri"]["etkinlik_id"]==12
    assert s.repository.etkinlik_ekle.call_args.args[1]["baslik"]=="Ekim"

def test_tarla(s):
    s.repository.etkinlik_ekle.side_effect=GecersizTarlaHatasi("Tarla bulunamadı")
    assert s.etkinlik_ekle(7,dict(V,tarla_id=3))[0]["hata_kodu"]=="GECERSIZ_TARLA"

def test_guncelle(s):
    s.repository.etkinlik_getir.return_value=dict(V,hatirlatma_aktif=True,hatirlatma_zamani=Z)
    assert s.etkinlik_guncelle(8,7,{"hatirlatma_aktif":False})[1]==200
    s.repository.etkinlik_guncelle.assert_called_once_with(8,7,{"hatirlatma_aktif":False,"hatirlatma_zamani":None})

def test_tarih(s):
    s.repository.etkinlik_getir.return_value=V
    assert s.etkinlik_guncelle(8,7,{"bitis_tarihi":"2026-12-20"})[1]==400
    assert s.etkinlikleri_getir(7,"2026-12-30","2026-12-01")[1]==400

def test_bulunamadi(s):
    s.repository.etkinlik_getir.return_value=None
    s.repository.etkinlik_sil.return_value=False
    assert s.etkinlik_getir(9,7)[1]==404
    assert s.etkinlik_guncelle(9,7,V)[1]==404
    assert s.etkinlik_sil(9,7)[1]==404

def test_durum(s):
    assert s.durum_guncelle(8,7,{"tamamlandi":1})[1]==400
    assert s.durum_guncelle(8,7,{"tamamlandi":True})[1]==200
    s.repository.durum_guncelle.assert_called_once_with(8,7,True)
