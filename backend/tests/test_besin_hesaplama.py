import pytest
from services.besin_hesaplama import besin_degerlendir

GIRDI = dict(toplam_azot_yuzde=0.12, olsen_p_mg_kg=15, degisebilir_k_mg_kg=200)


@pytest.mark.parametrize("alan,ad,degerler", [
    ("toplam_azot_yuzde","azot",[0.089,0.09,0.17,0.171]),
    ("olsen_p_mg_kg","fosfor",[7.99,8,25,25.01]),
    ("degisebilir_k_mg_kg","potasyum",[139,140,370,371])
])
@pytest.mark.parametrize("i,durum",list(enumerate(["dusuk","yeterli","yeterli","yuksek"])))
def test_sinir(alan,ad,degerler,i,durum):
    r=besin_degerlendir(**{**GIRDI,alan:degerler[i]})
    assert r[ad+"_durumu"]==durum
    assert r[ad]==degerler[i]


@pytest.mark.parametrize("x",[None,True,-1,"0.1",float("nan"),float("inf"),101])
def test_gecersiz(x):
    with pytest.raises(ValueError):
        besin_degerlendir(**dict(GIRDI,toplam_azot_yuzde=x))


def test_karisik():
    r=besin_degerlendir(toplam_azot_yuzde=0.06,olsen_p_mg_kg=15,degisebilir_k_mg_kg=420)
    assert [r[k+"_durumu"] for k in ("azot","fosfor","potasyum")]==["dusuk","yeterli","yuksek"]
    assert "mg/kg" in r["oneri_metni"]

