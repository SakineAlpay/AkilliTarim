import unittest

from app import app


class MahsulApiTesti(unittest.TestCase):

    def setUp(self):

        app.config["TESTING"] = True

        self.istemci = app.test_client()

        self.veriler = {
            "N": 90,
            "P": 42,
            "K": 43,
            "temperature": 20.87,
            "humidity": 82.0,
            "ph": 6.5,
            "rainfall": 202.93
        }

        self.api_adresi = "/api/mahsul/tahmin"

    # 1. Dogru veri testi
    def test_dogru_veri(self):

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 200)
        self.assertTrue(sonuc["basarili"])
        self.assertEqual(sonuc["tahmin"], "rice")

        print("\nDogru veri testi basarili.")

    # 2. Eksik veri testi
    def test_eksik_veri(self):

        del self.veriler["N"]

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 400)
        self.assertFalse(sonuc["basarili"])

        print("\nEksik veri testi basarili.")
        print("Mesaj:", sonuc["mesaj"])

    # 3. Hatali pH testi
    def test_hatali_ph(self):

        self.veriler["ph"] = 18

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 400)
        self.assertFalse(sonuc["basarili"])

        print("\nHatali pH testi basarili.")
        print("Mesaj:", sonuc["mesaj"])

    # 4. Hatali nem testi
    def test_hatali_nem(self):

        self.veriler["humidity"] = 150

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 400)
        self.assertFalse(sonuc["basarili"])

        print("\nHatali nem testi basarili.")
        print("Mesaj:", sonuc["mesaj"])

    # 5. Sayisal olmayan veri testi
    def test_sayisal_olmayan_veri(self):

        self.veriler["N"] = "abc"

        yanit = self.istemci.post(
            self.api_adresi,
            json=self.veriler
        )

        sonuc = yanit.get_json()

        self.assertEqual(yanit.status_code, 400)
        self.assertFalse(sonuc["basarili"])

        print("\nSayisal olmayan veri testi basarili.")
        print("Mesaj:", sonuc["mesaj"])


if __name__ == "__main__":

    unittest.main()