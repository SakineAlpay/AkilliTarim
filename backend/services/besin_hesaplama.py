"""Genel toprak analizi sınıfları. Ürüne özgü gübre dozu hesaplamaz.

Kaynak: https://nek.istanbul.edu.tr/ekos/TEZ/ET004393.pdf Tablo 2.1.
Çok az ve az -> dusuk, fazla ve çok fazla -> yuksek.
Sınır değerleri yeterli aralığına dahil edilmiştir.
"""
from math import isfinite

REFERANS = {
    "azot": ("Toplam azot", "%", 0.09, 0.17),
    "fosfor": ("Olsen fosforu (P)", "mg/kg", 8, 25),
    "potasyum": ("Değişebilir potasyum (K)", "mg/kg", 140, 370),
}
ETIKET = {"dusuk": "düşük", "yeterli": "yeterli", "yuksek": "yüksek"}


def besin_degerlendir(*, toplam_azot_yuzde, olsen_p_mg_kg, degisebilir_k_mg_kg):
    """Yalnızca belirtilen yöntem ve birimlerde sayısal laboratuvar sonuçları."""
    girdiler = {"azot": toplam_azot_yuzde, "fosfor": olsen_p_mg_kg,
                "potasyum": degisebilir_k_mg_kg}
    sonuc = {}
    metin = []
    for alan, (ad, birim, alt, ust) in REFERANS.items():
        x = girdiler[alan]
        sinir = 100 if alan == "azot" else 1_000_000
        if type(x) not in (float, int) or not 0 <= x <= sinir or not isfinite(x):
            raise ValueError(f"{ad} için geçerli bir değer girin ({birim}).")
        durum = "dusuk" if x < alt else "yuksek" if x > ust else "yeterli"
        sonuc[alan] = float(x)
        sonuc[alan + "_durumu"] = durum
        metin.append(f"{ad} ({birim}) {ETIKET[durum]}.")
    metin.append("Bu sınıflar genel toprak referanslarına göredir. "
                 "Gübreleme kararını mahsul ve laboratuvar raporuyla birlikte değerlendirin.")
    sonuc["oneri_metni"] = " ".join(metin)
    return sonuc


# WSU Production Guide, Table 1. https://cpg.treefruit.wsu.edu/nutrients/applications
def bahce_karsilastir(kod, sonuc):
    if kod not in {"apple", "apricot", "peach", "cherry", "pear"}:
        return "Bu mahsul için ayrıca doğrulanmış bir aralık yok. Yalnızca genel toprak sınıfları gösterildi."

    def sinif(x, dusuk, alt, ust, fazla):
        if x < dusuk:
            return "düşük"
        if x > fazla:
            return "yüksek"
        if alt <= x <= ust:
            return "uygun aralıkta"
        return "ara bölgede (kesin sınıf yok)"

    p = sinif(sonuc["fosfor"], 10, 15, 40, 50)
    k = sinif(sonuc["potasyum"], 120, 150, 250, 300)
    return (f"Olsen P {p} (uygun 15–40 mg/kg). "
            f"Potasyum yalnızca amonyum asetat yöntemi kullanıldıysa {k} "
            "(uygun 150–250 mg/kg). Farklı yöntemde bu karşılaştırmayı kullanmayın. "
            "Azot için yalnızca genel sınıf gösterildi. Kaynak WSU, Washington meyve bahçeleri, "
            "Tablo 1. Yerel kalibrasyon veya gübre dozu değildir.")
