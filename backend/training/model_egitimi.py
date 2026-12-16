import time
import pandas as pd

from sklearn.metrics import (
    accuracy_score,
    precision_score,
    recall_score,
    f1_score
)

from sklearn.model_selection import (
    StratifiedKFold,
    cross_val_score
)

from algoritmalar import modelleri_olustur
from veri_on_isleme import verileri_hazirla


def modelleri_egit():

    # Egitim ve test verilerini hazirla.
    X_egitim, X_test, y_egitim, y_test = verileri_hazirla()

    # Alti algoritmayi olustur.
    modeller = modelleri_olustur()

    # Karsilastirma sonuclarini sakla.
    sonuclar = []

    # Capraz dogrulama ayarlari
    capraz_dogrulama = StratifiedKFold(
        n_splits=5,
        shuffle=True,
        random_state=42
    )

    print("\n" + "=" * 65)
    print("AKILLI TARIM - MAKINE OGRENMESI MODEL EGITIMI")
    print("=" * 65)

    print("\nEgitim kayit sayisi:", len(X_egitim))
    print("Test kayit sayisi:", len(X_test))
    print("Algoritma sayisi:", len(modeller))

    for model_adi, model in modeller.items():

        print("\n" + "-" * 65)
        print("Egitilen algoritma:", model_adi)
        print("-" * 65)

        # Sadece egitim verileriyle capraz dogrulama yap.
        cv_sonuclari = cross_val_score(
            model,
            X_egitim,
            y_egitim,
            cv=capraz_dogrulama,
            scoring="accuracy"
        )

        cv_ortalama = cv_sonuclari.mean()
        cv_std = cv_sonuclari.std()

        # Egitim suresini olc.
        egitim_baslangic = time.perf_counter()

        model.fit(X_egitim, y_egitim)

        egitim_suresi = (
            time.perf_counter() - egitim_baslangic
        )

        # Test verileri uzerinde tahmin yap.
        tahmin_baslangic = time.perf_counter()

        y_tahmin = model.predict(X_test)

        tahmin_suresi = (
            time.perf_counter() - tahmin_baslangic
        )

        # Performans metriklerini hesapla.
        accuracy = accuracy_score(y_test, y_tahmin)

        precision = precision_score(
            y_test,
            y_tahmin,
            average="macro",
            zero_division=0
        )

        recall = recall_score(
            y_test,
            y_tahmin,
            average="macro",
            zero_division=0
        )

        f1 = f1_score(
            y_test,
            y_tahmin,
            average="macro",
            zero_division=0
        )

        # Dogru ve yanlis tahmin sayilari
        dogru_tahmin = int(
            (y_test.to_numpy() == y_tahmin).sum()
        )

        yanlis_tahmin = len(y_test) - dogru_tahmin

        # Sonuclari terminale yazdir.
        print(f"CV Accuracy     : %{cv_ortalama * 100:.2f}")
        print(f"CV Std Sapma    : {cv_std * 100:.2f}")
        print(f"Test Accuracy   : %{accuracy * 100:.2f}")
        print(f"Precision       : %{precision * 100:.2f}")
        print(f"Recall          : %{recall * 100:.2f}")
        print(f"F1 Score        : %{f1 * 100:.2f}")

        print("Dogru tahmin    :", dogru_tahmin)
        print("Yanlis tahmin   :", yanlis_tahmin)

        print(f"Egitim suresi   : {egitim_suresi:.4f} saniye")
        print(f"Tahmin suresi   : {tahmin_suresi:.4f} saniye")

        # Sonuclari listeye ekle.
        sonuclar.append({
            "Algoritma": model_adi,
            "CV Accuracy (%)": cv_ortalama * 100,
            "CV Std Sapma": cv_std * 100,
            "Accuracy (%)": accuracy * 100,
            "Precision (%)": precision * 100,
            "Recall (%)": recall * 100,
            "F1 Score (%)": f1 * 100,
            "Dogru Tahmin": dogru_tahmin,
            "Yanlis Tahmin": yanlis_tahmin,
            "Egitim (sn)": egitim_suresi,
            "Tahmin (sn)": tahmin_suresi
        })

    # Karsilastirma tablosunu olustur.
    sonuc_tablosu = pd.DataFrame(sonuclar)

    # Capraz dogrulama basarisina gore sirala.
    sonuc_tablosu = sonuc_tablosu.sort_values(
        by="CV Accuracy (%)",
        ascending=False
    ).reset_index(drop=True)

    print("\n" + "=" * 65)
    print("ALGORITMALARIN KARSILASTIRMA TABLOSU")
    print("=" * 65)

    print(
        sonuc_tablosu.round(4).to_string(index=False)
    )

    print("\n" + "=" * 65)
    print("CAPRAZ DOGRULAMADA EN BASARILI ALGORITMA")
    print("=" * 65)

    en_basarili = sonuc_tablosu.iloc[0]

    print("Algoritma:", en_basarili["Algoritma"])

    print(
        f"CV Accuracy: %{en_basarili['CV Accuracy (%)']:.2f}"
    )

    print(
        f"Test Accuracy: %{en_basarili['Accuracy (%)']:.2f}"
    )

    print("\nMODEL EGITIMI TAMAMLANDI")

    return sonuc_tablosu, modeller


if __name__ == "__main__":
    modelleri_egit()