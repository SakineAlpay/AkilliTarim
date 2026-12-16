import pandas as pd

from services.mahsul_tahmin_servisi import (
    MahsulTahminServisi
)


class MahsulUyariServisi:

    def __init__(self, tahmin_servisi: MahsulTahminServisi):

        self.tahmin_servisi = tahmin_servisi

    def mahsul_degerlendir(self, veriler):

        # Secilen mahsulu kontrol et.
        if not isinstance(veriler, dict):
            raise ValueError("Gecersiz veri formati.")

        secilen_mahsul = veriler.get("secilen_mahsul")

        if not isinstance(secilen_mahsul, str):
            raise ValueError("Mahsul secimi yapilmalidir.")

        secilen_mahsul = secilen_mahsul.strip().lower()

        siniflar = self.tahmin_servisi.model.classes_

        if secilen_mahsul not in siniflar:

            raise ValueError(
                "Secilen mahsul veri setinde bulunmuyor."
            )

        # Toprak ve iklim bilgilerini kontrol et.
        dogrulanmis_veriler = (
            self.tahmin_servisi.verileri_dogrula(veriler)
        )

        # Modelin bekledigi veri formatini olustur.
        girdi = pd.DataFrame(
            [dogrulanmis_veriler],
            columns=self.tahmin_servisi.oznitelikler
        )

        # Tum mahsullerin tahmin skorlarini hesapla.
        olasiliklar = (
            self.tahmin_servisi.model.predict_proba(girdi)[0]
        )

        tum_skorlar = []

        secilen_mahsul_skoru = 0.0

        for i in range(len(siniflar)):

            mahsul = str(siniflar[i])

            skor = float(olasiliklar[i]) * 100

            tum_skorlar.append({
                "mahsul": mahsul,
                "skor": skor
            })

            if mahsul == secilen_mahsul:

                secilen_mahsul_skoru = skor

        # Skorlari buyukten kucuge sirala.
        tum_skorlar.sort(
            key=lambda kayit: kayit["skor"],
            reverse=True
        )

        # Secilen mahsulun durumunu belirle.
        if secilen_mahsul_skoru >= 70:

            durum = "yuksek"
            uyari = False

            mesaj = (
                "Secilen mahsul yuksek model skoruna sahiptir."
            )

        elif secilen_mahsul_skoru >= 40:

            durum = "orta"
            uyari = True

            mesaj = (
                "Secilen mahsul orta duzey model skoruna "
                "sahiptir. Alternatif mahsulleri inceleyiniz."
            )

        else:

            durum = "dusuk"
            uyari = True

            mesaj = (
                "Secilen mahsulun model skoru dusuktur. "
                "Alternatif mahsulleri degerlendiriniz."
            )

        # Secilen mahsul disindaki alternatifleri belirle.
        alternatifler = []

        for kayit in tum_skorlar:

            if (
                kayit["mahsul"] != secilen_mahsul
                and round(kayit["skor"], 2) > 0
            ):

                alternatifler.append({
                    "mahsul": kayit["mahsul"],
                    "skor": round(kayit["skor"], 2)
                })

        # En yuksek skorlu mahsulu belirle.
        en_iyi_mahsul = {
            "mahsul": tum_skorlar[0]["mahsul"],
            "skor": round(tum_skorlar[0]["skor"], 2)
        }

        # Flutter uygulamasina gonderilecek sonuc.
        return {
            "basarili": True,
            "algoritma": self.tahmin_servisi.model_adi,
            "secilen_mahsul": secilen_mahsul,
            "secilen_mahsul_skoru": round(
                secilen_mahsul_skoru, 2
            ),
            "durum": durum,
            "uyari": uyari,
            "mesaj": mesaj,
            "en_iyi_mahsul": en_iyi_mahsul,
            "alternatifler": alternatifler[:3],
            "girilen_veriler": dogrulanmis_veriler,
            "bilgilendirme": (
                "Model skorlari gercek tarimsal "
                "yetisme garantisi degildir."
            )
        }