import time
import pandas as pd

from sklearn.model_selection import (
    GridSearchCV,
    StratifiedKFold
)

from algoritmalar import modelleri_olustur
from veri_on_isleme import verileri_hazirla


def parametreleri_olustur():

    return {
        "KNN": {
            "algoritma__n_neighbors": [
                3, 5, 7, 9, 11, 15
            ],
            "algoritma__weights": [
                "uniform", "distance"
            ],
            "algoritma__metric": [
                "euclidean", "manhattan"
            ]
        },

        "Random Forest": {
            "n_estimators": [50, 100, 200],
            "max_depth": [None, 10, 20],
            "min_samples_split": [2, 5]
        },

        "Decision Tree": {
            "criterion": ["gini", "entropy"],
            "max_depth": [None, 5, 10, 15, 20],
            "min_samples_split": [2, 5]
        },

        "SVM": {
            "estimator__algoritma__C": [
                0.1, 1, 10, 100
            ],
            "estimator__algoritma__kernel": [
                "rbf", "linear"
            ],
            "estimator__algoritma__gamma": [
                "scale", "auto"
            ]
        },

        "Naive Bayes": {
            "var_smoothing": [
                1e-11,
                1e-10,
                1e-9,
                1e-8,
                1e-7,
                1e-6
            ]
        },

        "Lojistik Regresyon": {
            "algoritma__C": [
                0.01,
                0.1,
                1,
                10,
                100
            ]
        }
    }


def hiperparametreleri_optimize_et():

    # Veri setini hazirla.
    X_egitim, X_test, y_egitim, y_test = (
        verileri_hazirla()
    )

    # Modelleri olustur.
    modeller = modelleri_olustur()

    # Parametre kombinasyonlarini al.
    parametreler = parametreleri_olustur()

    # Capraz dogrulama ayarlari
    capraz_dogrulama = StratifiedKFold(
        n_splits=5,
        shuffle=True,
        random_state=42
    )

    sonuclar = []
    optimize_modeller = {}

    print("\n" + "=" * 65)
    print("AKILLI TARIM - HIPERPARAMETRE OPTIMIZASYONU")
    print("=" * 65)

    for model_adi, model in modeller.items():

        print("\n" + "-" * 65)
        print("Optimize edilen algoritma:", model_adi)
        print("-" * 65)

        baslangic = time.perf_counter()

        arama = GridSearchCV(
            estimator=model,
            param_grid=parametreler[model_adi],
            scoring="accuracy",
            cv=capraz_dogrulama,
            n_jobs=2,
            refit=True,
            verbose=1,
            error_score="raise"
        )

        # Sadece egitim verilerini kullan.
        arama.fit(X_egitim, y_egitim)

        gecen_sure = (
            time.perf_counter() - baslangic
        )

        # En iyi modeli sakla.
        optimize_modeller[model_adi] = (
            arama.best_estimator_
        )

        en_iyi_skor = arama.best_score_

        en_iyi_std = arama.cv_results_[
            "std_test_score"
        ][arama.best_index_]

        print("\nEn iyi parametreler:")
        print(arama.best_params_)

        print(
            f"En iyi CV Accuracy: "
            f"%{en_iyi_skor * 100:.4f}"
        )

        print(
            f"CV Standart sapma: "
            f"{en_iyi_std * 100:.4f}"
        )

        print(
            f"Optimizasyon suresi: "
            f"{gecen_sure:.4f} saniye"
        )

        sonuclar.append({
            "Algoritma": model_adi,
            "CV Accuracy (%)": en_iyi_skor * 100,
            "CV Std Sapma": en_iyi_std * 100,
            "En Iyi Parametreler": arama.best_params_,
            "Optimizasyon Suresi (sn)": gecen_sure
        })

    sonuc_tablosu = pd.DataFrame(sonuclar)

    sonuc_tablosu = sonuc_tablosu.sort_values(
        by="CV Accuracy (%)",
        ascending=False
    ).reset_index(drop=True)

    print("\n" + "=" * 65)
    print("OPTIMIZASYON SONUCLARI")
    print("=" * 65)

    print(
        sonuc_tablosu.round(4).to_string(
            index=False
        )
    )

    en_basarili = sonuc_tablosu.iloc[0]

    print("\n" + "=" * 65)
    print("EN BASARILI ALGORITMA")
    print("=" * 65)

    print("Algoritma:", en_basarili["Algoritma"])

    print(
        f"CV Accuracy: "
        f"%{en_basarili['CV Accuracy (%)']:.4f}"
    )

    print(
        "Parametreler:",
        en_basarili["En Iyi Parametreler"]
    )

    print("\nOPTIMIZASYON TAMAMLANDI")

    return sonuc_tablosu, optimize_modeller


if __name__ == "__main__":
    hiperparametreleri_optimize_et()