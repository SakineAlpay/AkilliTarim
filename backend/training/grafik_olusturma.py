import matplotlib

matplotlib.use("Agg")

import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns

from pathlib import Path


BACKEND_DIZINI = Path(__file__).resolve().parents[1]

SONUC_DIZINI = BACKEND_DIZINI / "sonuclar"

GRAFIK_DIZINI = SONUC_DIZINI / "grafikler"


def grafik_ayarlari():

    sns.set_theme(style="whitegrid")

    plt.rcParams["font.family"] = "DejaVu Sans"

    GRAFIK_DIZINI.mkdir(
        parents=True,
        exist_ok=True
    )


def grafigi_kaydet(dosya_adi):

    plt.tight_layout()

    plt.savefig(
        GRAFIK_DIZINI / dosya_adi,
        dpi=300,
        bbox_inches="tight"
    )

    plt.close()

    print("Grafik olusturuldu:", dosya_adi)


def dogruluk_grafigi(veriler):

    ax = veriler.plot(
        x="Algoritma",
        y=[
            "CV Accuracy (%)",
            "Accuracy (%)"
        ],
        kind="bar",
        figsize=(13, 7),
        color=["#81B29A", "#2E6B45"],
        width=0.75
    )

    plt.title(
        "Algoritmaların Doğruluk Karşılaştırması"
    )

    plt.xlabel("Algoritmalar")
    plt.ylabel("Doğruluk (%)")

    plt.ylim(0, 110)

    plt.xticks(rotation=20)

    plt.legend([
        "Çapraz Doğrulama",
        "Test Doğruluğu"
    ])

    for container in ax.containers:
        ax.bar_label(
            container,
            fmt="%.2f",
            fontsize=9
        )

    grafigi_kaydet(
        "dogruluk_karsilastirmasi.png"
    )


def metrik_karsilastirma_grafigi(veriler):

    ax = veriler.plot(
        x="Algoritma",
        y=[
            "Accuracy (%)",
            "Precision (%)",
            "Recall (%)",
            "F1 Score (%)"
        ],
        kind="bar",
        figsize=(16, 8),
        color=[
            "#205B39",
            "#438A54",
            "#81B29A",
            "#D4A373"
        ]
    )

    plt.title(
        "Makine Öğrenmesi Performans Metrikleri"
    )

    plt.xlabel("Algoritmalar")
    plt.ylabel("Başarı Oranı (%)")

    plt.ylim(0, 110)

    plt.xticks(rotation=20)

    for container in ax.containers:
        ax.bar_label(
            container,
            fmt="%.2f",
            fontsize=8,
            rotation=90
        )

    grafigi_kaydet(
        "performans_metrikleri.png"
    )


def egitim_suresi_grafigi(veriler):

    plt.figure(figsize=(12, 6))

    ax = sns.barplot(
        data=veriler,
        x="Algoritma",
        y="Egitim (sn)",
        color="#438A54"
    )

    plt.title(
        "Algoritmaların Eğitim Süreleri"
    )

    plt.xlabel("Algoritmalar")
    plt.ylabel("Süre (saniye)")

    plt.xticks(rotation=20)

    ax.margins(y=0.15)

    for container in ax.containers:
        ax.bar_label(
            container,
            fmt="%.4f"
        )

    grafigi_kaydet(
        "egitim_sureleri.png"
    )


def tahmin_suresi_grafigi(veriler):

    plt.figure(figsize=(12, 6))

    ax = sns.barplot(
        data=veriler,
        x="Algoritma",
        y="Tahmin (sn)",
        color="#D4A373"
    )

    plt.title(
        "Algoritmaların Tahmin Süreleri"
    )

    plt.xlabel("Algoritmalar")
    plt.ylabel("Süre (saniye)")

    plt.xticks(rotation=20)

    ax.margins(y=0.15)

    for container in ax.containers:
        ax.bar_label(
            container,
            fmt="%.4f"
        )

    grafigi_kaydet(
        "tahmin_sureleri.png"
    )


def karisiklik_matrislerini_olustur():

    algoritmalar = {
        "knn": "KNN",
        "random_forest": "Random Forest",
        "decision_tree": "Decision Tree",
        "svm": "SVM",
        "naive_bayes": "Naive Bayes",
        "lojistik_regresyon": "Lojistik Regresyon"
    }

    for dosya_adi, algoritma_adi in algoritmalar.items():

        matris_yolu = (
            SONUC_DIZINI /
            f"{dosya_adi}_matris.csv"
        )

        matris = pd.read_csv(
            matris_yolu,
            index_col=0
        )

        plt.figure(figsize=(15, 12))

        sns.heatmap(
            matris,
            annot=True,
            fmt="d",
            cmap="Greens",
            linewidths=0.4,
            vmin=0,
            vmax=20
        )

        plt.title(
            f"{algoritma_adi} - Karışıklık Matrisi"
        )

        plt.xlabel("Tahmin Edilen Mahsul")
        plt.ylabel("Gerçek Mahsul")

        plt.xticks(rotation=90)
        plt.yticks(rotation=0)

        grafigi_kaydet(
            f"{dosya_adi}_confusion_matrix.png"
        )


def grafikleri_olustur():

    grafik_ayarlari()

    veriler = pd.read_csv(
        SONUC_DIZINI /
        "model_karsilastirma.csv"
    )

    print("\n" + "=" * 55)
    print("AKILLI TARIM - GRAFIK OLUSTURMA")
    print("=" * 55 + "\n")

    dogruluk_grafigi(veriler)

    metrik_karsilastirma_grafigi(veriler)

    egitim_suresi_grafigi(veriler)

    tahmin_suresi_grafigi(veriler)

    karisiklik_matrislerini_olustur()

    print("\n" + "=" * 55)
    print("TUM GRAFIKLER BASARIYLA OLUSTURULDU")
    print("=" * 55)

    print("Grafik klasoru:", GRAFIK_DIZINI)


if __name__ == "__main__":
    grafikleri_olustur()