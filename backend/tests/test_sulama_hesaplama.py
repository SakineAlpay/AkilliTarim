import pytest
from services.sulama_hesaplama import sulama_hesapla


def hesap(**kw):
    v = dict(alan_dekar=2, toprak_nemi=20, tarla_kapasitesi=30,
             solma_noktasi=10, kok_derinligi_cm=40, izinli_tuketim_orani=0.5)
    return sulama_hesapla(**{**v, **kw})


def test_esik():
    r = hesap()
    assert r["esik_mm"] == r["su_acigi_mm"] == 40
    assert r["sulama_gerekli"] and r["onerilen_su_litre"] == "80000.00"


@pytest.mark.parametrize("nem", [20.01, 30, 36])
def test_yeterli(nem):
    r = hesap(toprak_nemi=nem)
    assert not r["sulama_gerekli"] and r["onerilen_su_litre"] == "0.00"
    assert r["su_acigi_mm"] >= 0


def test_yagis():
    assert hesap(beklenen_yagis=60)["onerilen_su_litre"] == "80000.00"
    assert "tahmini yok" in hesap()["oneri_metni"]


def test_solma():
    assert "solma" in hesap(toprak_nemi=9)["oneri_metni"]


def test_kesir():
    assert hesap(alan_dekar="0.01",toprak_nemi=19.55)["onerilen_su_litre"] == "418.00"


@pytest.mark.parametrize("alan", [
    {"toprak_nemi":None}, {"toprak_nemi":101}, {"toprak_nemi":-1},
    {"alan_dekar":0}, {"alan_dekar":9999999999}, {"solma_noktasi":30},
    {"tarla_kapasitesi":9}, {"izinli_tuketim_orani":0}, {"izinli_tuketim_orani":1.1},
    {"kok_derinligi_cm":0}, {"beklenen_yagis":-1}, {"toprak_nemi":True},
    {"toprak_nemi":"NaN"}, {"alan_dekar":"Infinity"}])
def test_gecersiz(alan):
    with pytest.raises(ValueError):
        hesap(**alan)
