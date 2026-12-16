import pandas as pd
from pathlib import Path
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import StandardScaler


# Veri setinin dosya yolu
PROJE_DIZINI = Path(__file__).resolve().parents[2]

VERI_YOLU = PROJE_DIZINI / "assets" / "Crop_recommendation.csv"


# Modelin kullanacagi girdi sutunlari
OZNITELIKLER = [
    "N",
    "P",
    "K",
    "temperature",
    "humidity",
    "ph",
    "rainfall"
]


def verileri_hazirla():

    # Veri setini oku.
    veriler = pd.read_csv(VERI_YOLU)

    # Girdi degiskenleri
    X = veriler[OZNITELIKLER]

    # Hedef degisken
    y = veriler["label"]

    # Egitim ve test verilerini ayir.
    X_egitim, X_test, y_egitim, y_test = train_test_split(
        X,
        y,
        test_size=0.20,
        random_state=42,
        shuffle=True,
        stratify=y
    )

    return X_egitim, X_test, y_egitim, y_test


def verileri_olceklendir(X_egitim, X_test):

    olceklendirici = StandardScaler()

    # Sadece egitim verisinden olcek degerlerini ogren.
    X_egitim_olcekli = olceklendirici.fit_transform(
        X_egitim
    )

    # Test verisine ayni olceklendirmeyi uygula.
    X_test_olcekli = olceklendirici.transform(
        X_test
    )

    return (
        X_egitim_olcekli,
        X_test_olcekli,
        olceklendirici
    )


if __name__ == "__main__":

    X_egitim, X_test, y_egitim, y_test = verileri_hazirla()

    print("\n" + "=" * 55)
    print("AKILLI TARIM - VERI ON ISLEME")
    print("=" * 55)

    print("\n1. EGITIM VERILERI")
    print("Kayit sayisi:", len(X_egitim))
    print("Ozellik sayisi:", X_egitim.shape[1])

    print("\n2. TEST VERILERI")
    print("Kayit sayisi:", len(X_test))
    print("Ozellik sayisi:", X_test.shape[1])

    print("\n3. EGITIM SINIF DAGILIMI")
    print(y_egitim.value_counts())

    print("\n4. TEST SINIF DAGILIMI")
    print(y_test.value_counts())

    (
        X_egitim_olcekli,
        X_test_olcekli,
        olceklendirici
    ) = verileri_olceklendir(
        X_egitim,
        X_test
    )

    print("\n5. OLCEKLENDIRME ONCESI")
    print(X_egitim.head())

    print("\n6. OLCEKLENDIRME SONRASI")

    olcekli_veriler = pd.DataFrame(
        X_egitim_olcekli,
        columns=OZNITELIKLER
    )

    print(olcekli_veriler.head().round(4))

    print("\n7. OLCEKLENDIRME SONRASI ORTALAMALAR")
    print(olcekli_veriler.mean().round(4))

    print("\n8. OLCEKLENDIRME SONRASI STANDART SAPMALAR")
    print(olcekli_veriler.std(ddof=0).round(4))

    print("\n" + "=" * 55)
    print("VERI ON ISLEME BASARIYLA TAMAMLANDI")
    print("=" * 55)