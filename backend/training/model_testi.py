import joblib
import pandas as pd

from pathlib import Path


BACKEND_DIZINI = Path(__file__).resolve().parents[1]

MODEL_YOLU = (
    BACKEND_DIZINI / "models" / "en_iyi_model.joblib"
)


def modeli_test_et():

    # Kaydedilen model paketini yukle.
    model_paketi = joblib.load(MODEL_YOLU)

    model = model_paketi["model"]

    model_adi = model_paketi["model_adi"]

    oznitelikler = model_paketi["oznitelikler"]

    print("\n" + "=" * 55)
    print("AKILLI TARIM - MAHSUL TAHMIN TESTI")
    print("=" * 55)

    print("\nKullanilan algoritma:", model_adi)

    # Ornek toprak ve iklim degerleri
    kullanici_verileri = {
        "N": 90,
        "P": 42,
        "K": 43,
        "temperature": 20.87,
        "humidity": 82.00,
        "ph": 6.50,
        "rainfall": 202.93
    }

    # Verileri modelin bekledigi siraya getir.
    girdi = pd.DataFrame(
        [kullanici_verileri],
        columns=oznitelikler
    )

    print("\nGIRILEN DEGERLER")
    print("-" * 55)

    for ozellik, deger in kullanici_verileri.items():
        print(f"{ozellik}: {deger}")

    # Mahsul tahmini yap.
    tahmin = model.predict(girdi)[0]

    # Sinif olasiliklarini hesapla.
    olasiliklar = model.predict_proba(girdi)[0]

    siniflar = model.classes_

    oneriler = []

    for i in range(len(siniflar)):

        oneriler.append({
            "mahsul": siniflar[i],
            "skor": float(olasiliklar[i]) * 100
        })

    # En yuksek skordan en dusuge sirala.
    oneriler.sort(
        key=lambda kayit: kayit["skor"],
        reverse=True
    )

    print("\nTAHMIN SONUCU")
    print("-" * 55)

    print("Tahmin edilen mahsul:", tahmin)

    print("\nEN YUKSEK SKORLU 3 MAHSUL")
    print("-" * 55)

    for i, oneri in enumerate(oneriler[:3], start=1):

        print(
            f"{i}. {oneri['mahsul']} "
            f"- %{oneri['skor']:.2f}"
        )

    print("\n" + "=" * 55)
    print("MODEL TAHMIN TESTI TAMAMLANDI")
    print("=" * 55)


if __name__ == "__main__":
    modeli_test_et()