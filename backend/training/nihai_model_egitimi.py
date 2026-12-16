import time
import joblib
import pandas as pd

from pathlib import Path

from sklearn.metrics import (
    accuracy_score,
    precision_score,
    recall_score,
    f1_score,
    classification_report,
    confusion_matrix
)

from sklearn.model_selection import (
    StratifiedKFold,
    cross_val_score
)

from algoritmalar import modelleri_olustur

from veri_on_isleme import (
    verileri_hazirla,
    OZNITELIKLER
)


BACKEND_DIZINI = Path(__file__).resolve().parents[1]

MODEL_DIZINI = BACKEND_DIZINI / "models"

SONUC_DIZINI = BACKEND_DIZINI / "sonuclar"


def en_iyi_parametreler():

    return {

        "KNN": {
            "algoritma__metric": "manhattan",
            "algoritma__n_neighbors": 5,
            "algoritma__weights": "distance"
        },

        "Random Forest": {
            "max_depth": None,
            "min_samples_split": 5,
            "n_estimators": 200
        },

        "Decision Tree": {
            "criterion": "gini",
            "max_depth": None,
            "min_samples_split": 5
        },

        "SVM": {
            "estimator__algoritma__C": 10,
            "estimator__algoritma__gamma": "scale",
            "estimator__algoritma__kernel": "linear"
        },

        "Naive Bayes": {
            "var_smoothing": 1e-11
        },

        "Lojistik Regresyon": {
            "algoritma__C": 100
        }
    }


def nihai_modelleri_egit():

    MODEL_DIZINI.mkdir(
        parents=True,
        exist_ok=True
    )

    SONUC_DIZINI.mkdir(
        parents=True,
        exist_ok=True
    )

    X_egitim, X_test, y_egitim, y_test = (
        verileri_hazirla()
    )

    modeller = modelleri_olustur()

    parametreler = en_iyi_parametreler()

    sonuclar = []

    egitilmis_modeller = {}

    siniflar = sorted(y_egitim.unique())

    capraz_dogrulama = StratifiedKFold(
        n_splits=5,
        shuffle=True,
        random_state=42
    )

    print("\n" + "=" * 65)
    print("AKILLI TARIM - NIHAI MODEL EGITIMI")
    print("=" * 65)

    for model_adi, model in modeller.items():

        print("\n" + "-" * 65)
        print("Egitilen algoritma:", model_adi)
        print("-" * 65)

        # Optimize edilmis parametreleri uygula.
        model.set_params(
            **parametreler[model_adi]
        )

        # Capraz dogrulama
        cv_sonuclari = cross_val_score(
            model,
            X_egitim,
            y_egitim,
            cv=capraz_dogrulama,
            scoring="accuracy"
        )

        cv_ortalama = cv_sonuclari.mean()

        cv_std = cv_sonuclari.std()

        # Modeli egit.
        baslangic = time.perf_counter()

        model.fit(X_egitim, y_egitim)

        egitim_suresi = (
            time.perf_counter() - baslangic
        )

        # Test verileriyle tahmin yap.
        baslangic = time.perf_counter()

        y_tahmin = model.predict(X_test)

        tahmin_suresi = (
            time.perf_counter() - baslangic
        )

        # Performans metriklerini hesapla.
        accuracy = accuracy_score(
            y_test,
            y_tahmin
        )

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

        dogru_tahmin = int(
            (y_test.to_numpy() == y_tahmin).sum()
        )

        yanlis_tahmin = (
            len(y_test) - dogru_tahmin
        )

        print(
            f"CV Accuracy: "
            f"%{cv_ortalama * 100:.4f}"
        )

        print(
            f"Test Accuracy: "
            f"%{accuracy * 100:.4f}"
        )

        print(f"Precision: %{precision * 100:.4f}")
        print(f"Recall: %{recall * 100:.4f}")
        print(f"F1 Score: %{f1 * 100:.4f}")

        print("Dogru tahmin:", dogru_tahmin)
        print("Yanlis tahmin:", yanlis_tahmin)

        print(
            f"Egitim suresi: "
            f"{egitim_suresi:.4f} saniye"
        )

        print(
            f"Tahmin suresi: "
            f"{tahmin_suresi:.4f} saniye"
        )

        # Dosya adini olustur.
        dosya_adi = (
            model_adi.lower().replace(" ", "_")
        )

        # Egitilmis modeli kaydet.
        joblib.dump(
            model,
            MODEL_DIZINI / f"{dosya_adi}.joblib"
        )

        egitilmis_modeller[model_adi] = model

        # Siniflandirma raporu
        rapor = classification_report(
            y_test,
            y_tahmin,
            labels=siniflar,
            output_dict=True,
            zero_division=0
        )

        pd.DataFrame(rapor).transpose().to_csv(
            SONUC_DIZINI /
            f"{dosya_adi}_rapor.csv",
            encoding="utf-8-sig"
        )

        # Karisiklik matrisi
        matris = confusion_matrix(
            y_test,
            y_tahmin,
            labels=siniflar
        )

        pd.DataFrame(
            matris,
            index=siniflar,
            columns=siniflar
        ).to_csv(
            SONUC_DIZINI /
            f"{dosya_adi}_matris.csv",
            encoding="utf-8-sig"
        )

        # Karsilastirma sonuclari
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

    # Genel karsilastirma tablosu
    sonuc_tablosu = pd.DataFrame(sonuclar)

    sonuc_tablosu = sonuc_tablosu.sort_values(
        by="CV Accuracy (%)",
        ascending=False
    ).reset_index(drop=True)

    sonuc_tablosu.to_csv(
        SONUC_DIZINI / "model_karsilastirma.csv",
        index=False,
        encoding="utf-8-sig"
    )

    # Capraz dogrulamaya gore en iyi modeli sec.
    en_iyi_model_adi = (
        sonuc_tablosu.iloc[0]["Algoritma"]
    )

    en_iyi_model = egitilmis_modeller[
        en_iyi_model_adi
    ]

    # Flask API icin model paketini kaydet.
    model_paketi = {
        "model_adi": en_iyi_model_adi,
        "model": en_iyi_model,
        "oz nitelikler".replace(" ", ""): OZNITELIKLER,
        "siniflar": siniflar,
        "parametreler": parametreler[
            en_iyi_model_adi
        ]
    }

    joblib.dump(
        model_paketi,
        MODEL_DIZINI / "en_iyi_model.joblib"
    )

    print("\n" + "=" * 65)
    print("NIHAI ALGORITMA KARSILASTIRMASI")
    print("=" * 65)

    print(
        sonuc_tablosu.round(4).to_string(
            index=False
        )
    )

    print("\n" + "=" * 65)
    print("SECILEN EN BASARILI MODEL")
    print("=" * 65)

    print("Algoritma:", en_iyi_model_adi)

    print(
        "Model dosyasi:",
        MODEL_DIZINI / "en_iyi_model.joblib"
    )

    print(
        "Sonuclarin kaydedildigi klasor:",
        SONUC_DIZINI
    )

    print("\nNIHAI MODEL EGITIMI TAMAMLANDI")


if __name__ == "__main__":
    nihai_modelleri_egit()