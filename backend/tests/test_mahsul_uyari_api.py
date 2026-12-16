import unittest

from app import app


class MahsulUyariApiTesti(unittest.TestCase):

    def setUp(self):

        app.config["TESTING"] = True

        self.istemci = app.test_client()

        self.api_adresi = "/api/mahsul/degerlendir"

        self.veriler = {
            "N": 90,
            "P": 42,
            "K": 43,
            "temperature": 20.87,
            "humidity": 82.0,
            "ph": 6.5,
            "rainfall": 202.93,
            "secilen_mahsul": "apple"
        }

    # 1. Dusuk skorlu mahsul testi
    def test_dusuk_skorlu_mahsul(self):

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 200)
        self.assertTrue(sonuc["basarili"])
        self.assertTrue(sonuc["uyari"])
        self.assertEqual(sonuc["durum"], "dusuk")
        self.assertLess(
            sonuc["secilen_mahsul_skoru"], 40
        )

        print("\nDusuk skorlu mahsul testi basarili.")

    # 2. Yuksek skorlu mahsul testi
    def test_yuksek_skorlu_mahsul(self):

        self.veriler["secilen_mahsul"] = "rice"

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 200)
        self.assertTrue(sonuc["basarili"])
        self.assertFalse(sonuc["uyari"])
        self.assertEqual(sonuc["durum"], "yuksek")

        self.assertGreaterEqual(
            sonuc["secilen_mahsul_skoru"], 70
        )

        print("\nYuksek skorlu mahsul testi basarili.")

    # 3. Gecersiz mahsul testi
    def test_gecersiz_mahsul(self):

        self.veriler["secilen_mahsul"] = "bilinmeyen"

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 400)
        self.assertFalse(sonuc["basarili"])

        print("\nGecersiz mahsul testi basarili.")
        print("Mesaj:", sonuc["mesaj"])

    # 4. Mahsul secilmemesi testi
    def test_mahsul_secilmemesi(self):

        del self.veriler["secilen_mahsul"]

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 400)
        self.assertFalse(sonuc["basarili"])

        print("\nMahsul secilmemesi testi basarili.")

    # 5. Alternatif mahsullerin kontrolu
    def test_alternatif_mahsuller(self):

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 200)

        alternatifler = sonuc["alternatifler"]

        self.assertGreater(len(alternatifler), 0)
        self.assertLessEqual(len(alternatifler), 3)

        for alternatif in alternatifler:

            self.assertNotEqual(
                alternatif["mahsul"],
                self.veriler["secilen_mahsul"]
            )

            self.assertGreater(
                alternatif["skor"], 0
            )

        skorlar = [
            alternatif["skor"]
            for alternatif in alternatifler
        ]

        self.assertEqual(
            skorlar,
            sorted(skorlar, reverse=True)
        )

        print("\nAlternatif mahsul testi basarili.")

    # 6. Hatali toprak verisi testi
    def test_hatali_toprak_verisi(self):

        self.veriler["ph"] = 20

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 400)
        self.assertFalse(sonuc["basarili"])

        print("\nHatali toprak verisi testi basarili.")


if __name__ == "__main__":

    unittest.main()