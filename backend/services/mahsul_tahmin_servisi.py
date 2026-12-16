import math
import joblib
import pandas as pd

from pathlib import Path


class MahsulTahminServisi:

    def __init__(self):

        backend_dizini = Path(
            __file__
        ).resolve().parents[1]

        model_yolu = (
            backend_dizini
            / "models"
            / "en_iyi_model.joblib"
        )

        # Egitilmis model paketini yukle.
        model_paketi = joblib.load(model_yolu)

        self.model = model_paketi["model"]

        self.model_adi = model_paketi["model_adi"]

        self.oznitelikler = model_paketi["oznitelikler"]

        print("Mahsul tahmin modeli yuklendi.")
        print("Kullanilan algoritma:", self.model_adi)

    def verileri_dogrula(self, veriler):

        if not isinstance(veriler, dict):
            raise ValueError("Gecersiz veri formati.")

        dogrulanmis_veriler = {}

        for ozellik in self.oznitelikler:

            if ozellik not in veriler:
                raise ValueError(
                    f"{ozellik} bilgisi eksik."
                )

            try:
                if isinstance(veriler[ozellik], bool):
                    raise ValueError()

                deger = float(veriler[ozellik])

            except (ValueError, TypeError, OverflowError):
                raise ValueError(
                    f"{ozellik} sayisal olmalidir."
                )

            if not math.isfinite(deger):
                raise ValueError(
                    f"{ozellik} sonlu bir sayi olmalidir."
                )

            if ozellik != "temperature" and deger < 0:
                raise ValueError(
                    f"{ozellik} negatif olamaz."
                )

            if ozellik == "ph" and deger > 14:
                raise ValueError(
                    "pH degeri 0 ile 14 arasinda olmalidir."
                )

            if ozellik == "humidity" and deger > 100:
                raise ValueError(
                    "Nem degeri 0 ile 100 arasinda olmalidir."
                )

            dogrulanmis_veriler[ozellik] = deger

        return dogrulanmis_veriler

    def tahmin_yap(self, veriler):

        # Kullanici verilerini kontrol et.
        dogrulanmis_veriler = self.verileri_dogrula(
            veriler
        )

        # Modelin bekledigi veri formatini olustur.
        girdi = pd.DataFrame(
            [dogrulanmis_veriler],
            columns=self.oznitelikler
        )

        # En uygun mahsulu tahmin et.
        tahmin = self.model.predict(girdi)[0]

        # Tum mahsul siniflarinin skorlarini hesapla.
        olasiliklar = self.model.predict_proba(girdi)[0]

        siniflar = self.model.classes_

        oneriler = []

        for i in range(len(siniflar)):

            skor = float(olasiliklar[i]) * 100

            if skor > 0:

                oneriler.append({
                    "mahsul": str(siniflar[i]),
                    "skor": round(skor, 2)
                })

        # Mahsulleri skorlarina gore sirala.
        oneriler.sort(
            key=lambda kayit: kayit["skor"],
            reverse=True
        )

        # Tahmin sonucunu hazirla.
        sonuc = {
            "basarili": True,
            "algoritma": self.model_adi,
            "tahmin": str(tahmin),
            "oneriler": oneriler[:3],
            "girilen_veriler": dogrulanmis_veriler
        }

        return sonuc