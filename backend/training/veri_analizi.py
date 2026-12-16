import pandas as pd
from pathlib import Path


# Veri setinin dosya yolunu belirle.
PROJE_DIZINI = Path(__file__).resolve().parents[2]

VERI_YOLU = PROJE_DIZINI / "assets" / "Crop_recommendation.csv"


def veri_analizi():

    # Veri setini oku.
    veriler = pd.read_csv(VERI_YOLU)

    print("\n" + "=" * 55)
    print("AKILLI TARIM - VERI SETI ANALIZI")
    print("=" * 55)

    # 1. Veri setinin boyutu
    print("\n1. VERI SETININ BOYUTU")
    print("Toplam kayit sayisi:", veriler.shape[0])
    print("Toplam sutun sayisi:", veriler.shape[1])

    # 2. Sutun isimleri
    print("\n2. SUTUN ISIMLERI")
    print(veriler.columns.tolist())

    # 3. Ilk bes kayit
    print("\n3. ILK BES KAYIT")
    print(veriler.head())

    # 4. Veri tipleri
    print("\n4. VERI TIPLERI")
    print(veriler.dtypes)

    # 5. Eksik veri kontrolu
    print("\n5. EKSIK VERI KONTROLU")
    print(veriler.isnull().sum())

    print(
        "Toplam eksik veri:",
        veriler.isnull().sum().sum()
    )

    # 6. Tekrar eden kayitlar
    print("\n6. TEKRAR EDEN KAYITLAR")
    print(
        "Tekrar eden kayit sayisi:",
        veriler.duplicated().sum()
    )

    # 7. Mahsul siniflari
    print("\n7. MAHSUL SINIFLARI")
    print(
        "Toplam mahsul cesidi:",
        veriler["label"].nunique()
    )

    # 8. Sinif dagilimi
    print("\n8. MAHSUL SINIFLARININ DAGILIMI")

    sinif_dagilimi = veriler["label"].value_counts()

    print(sinif_dagilimi)

    # 9. Sinif dengesi kontrolu
    print("\n9. SINIF DENGESI")

    en_az = sinif_dagilimi.min()
    en_fazla = sinif_dagilimi.max()

    print("En az kayda sahip sinif:", en_az)
    print("En fazla kayda sahip sinif:", en_fazla)

    if en_az == en_fazla:
        print("Veri seti dengelidir.")
        print("SMOTE uygulanmasina gerek yoktur.")
    else:
        print("Siniflarin kayit sayilari farklidir.")
        print("Sinif dengesizligi ayrica incelenmelidir.")

    # 10. Istatistiksel analiz
    print("\n10. ISTATISTIKSEL ANALIZ")
    print(veriler.describe().round(2).to_string())

    print("\n" + "=" * 55)
    print("VERI SETI ANALIZI TAMAMLANDI")
    print("=" * 55)


if __name__ == "__main__":
    veri_analizi()