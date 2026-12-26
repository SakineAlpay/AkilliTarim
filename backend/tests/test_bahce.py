import pytest
from services.besin_hesaplama import bahce_karsilastir

@pytest.mark.parametrize("p,k,etiket",[(9,119,"düşük"),(10,120,"ara bölgede"),
 (15,150,"uygun aralıkta"),(40,250,"uygun aralıkta"),(50,300,"ara bölgede"),(51,301,"yüksek")])
def test_bahce(p,k,etiket):
    for kod in ("apple","apricot"):
        metin=bahce_karsilastir(kod,dict(fosfor=p,potasyum=k))
        assert metin.count(etiket)==2

def test_yeni_urun():
    assert "Yalnızca genel" in bahce_karsilastir("bilinmeyen",{})
