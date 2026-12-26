import unittest

import psycopg2
from database.baglanti import baglanti_olustur


class VeritabaniTestleri(unittest.TestCase):

    @classmethod
    def setUpClass(cls):
        """Yalnizca test veri tabanina baglanir."""

        kaynak_baglanti = baglanti_olustur()

        try:
            baglanti_bilgileri = (
                kaynak_baglanti.get_dsn_parameters()
            )
        finally:
            kaynak_baglanti.close()

        import os

        cls.baglanti = psycopg2.connect(
            host=baglanti_bilgileri["host"],
            port=baglanti_bilgileri["port"],
            user=baglanti_bilgileri["user"],
            password=os.environ["DB_PASSWORD"],
            database="akilli_tarim_test",
            connect_timeout=5,
        )

        cls.baglanti.set_client_encoding("UTF8")

        with cls.baglanti.cursor() as imlec:
            imlec.execute("SELECT current_database();")

            if imlec.fetchone()[0] != "akilli_tarim_test":
                cls.baglanti.close()
                raise RuntimeError(
                    "Testler yalnizca test veri tabaninda calisabilir."
                )

        cls.baglanti.rollback()

    def setUp(self):
        self.imlec = self.baglanti.cursor()

    def tearDown(self):
        self.baglanti.rollback()
        self.imlec.close()

    @classmethod
    def tearDownClass(cls):
        cls.baglanti.close()

    def kullanici_olustur(self, eposta="otomatik_test@example.com"):

        self.imlec.execute("""
            INSERT INTO kullanicilar (
                rol_id, ad, soyad, eposta,
                sifre_hash, telefon
            )
            VALUES (
                (SELECT rol_id FROM roller
                 WHERE rol_kodu = 'CIFTCI'),
                'Test', 'Kullanici', %s,
                'test_hash', '5551234567'
            )
            RETURNING kullanici_id;
        """, (eposta,))

        return self.imlec.fetchone()[0]

    def test_01_veritabani_baglantisi(self):
        self.imlec.execute("SELECT 1;")
        self.assertEqual(self.imlec.fetchone()[0], 1)

    def test_02_tablo_sayisi(self):
        self.imlec.execute("""
            SELECT COUNT(*)
            FROM information_schema.tables
            WHERE table_schema = 'public'
            AND table_type = 'BASE TABLE';
        """)

        self.assertEqual(self.imlec.fetchone()[0], 21)

    def test_03_mahsul_sayisi(self):
        self.imlec.execute("SELECT COUNT(DISTINCT mahsul_kodu) FROM mahsuller WHERE mahsul_kodu IN ('apple', 'banana', 'blackgram', 'chickpea', 'coconut', 'coffee', 'cotton', 'grapes', 'jute', 'kidneybeans', 'lentil', 'maize', 'mango', 'mothbeans', 'mungbean', 'muskmelon', 'orange', 'papaya', 'pigeonpeas', 'pomegranate', 'rice', 'watermelon');")
        self.assertEqual(self.imlec.fetchone()[0], 22)

    def test_04_rol_sayisi(self):
        self.imlec.execute("SELECT COUNT(*) FROM roller;")
        self.assertEqual(self.imlec.fetchone()[0], 3)

    def test_05_rol_kodlari(self):
        self.imlec.execute("SELECT rol_kodu FROM roller;")

        roller = {kayit[0] for kayit in self.imlec.fetchall()}

        self.assertEqual(
            roller,
            {"CIFTCI", "MUHENDIS", "ADMIN"}
        )

    def test_06_turkce_karakterler(self):
        self.imlec.execute("""
            SELECT rol_adi FROM roller
            WHERE rol_kodu = 'CIFTCI';
        """)

        self.assertEqual(
            self.imlec.fetchone()[0],
            "\u00c7ift\u00e7i"
        )

    def test_07_gecersiz_rol(self):

        with self.assertRaises(psycopg2.errors.CheckViolation):
            self.imlec.execute("""
                INSERT INTO roller (rol_kodu, rol_adi)
                VALUES ('TEST', 'Test');
            """)

    def test_08_tekrarlanan_rol(self):

        with self.assertRaises(psycopg2.errors.UniqueViolation):
            self.imlec.execute("""
                INSERT INTO roller (rol_kodu, rol_adi)
                VALUES ('CIFTCI', 'Test');
            """)

    def test_09_gecersiz_foreign_key(self):

        with self.assertRaises(
            psycopg2.errors.ForeignKeyViolation
        ):
            self.imlec.execute("""
                INSERT INTO ciftciler (
                    kullanici_id, il, ilce
                )
                VALUES (-1, 'Malatya', 'Darende');
            """)

    def test_10_gecerli_kullanici(self):

        kullanici_id = self.kullanici_olustur()

        self.assertGreater(kullanici_id, 0)

    def test_11_tekrarlanan_eposta(self):

        self.kullanici_olustur()

        with self.assertRaises(psycopg2.errors.UniqueViolation):
            self.kullanici_olustur(
                "OTOMATIK_TEST@example.com"
            )

    def test_12_zorunlu_telefon(self):

        with self.assertRaises(psycopg2.errors.NotNullViolation):
            self.imlec.execute("""
                INSERT INTO kullanicilar (
                    rol_id, ad, soyad,
                    eposta, sifre_hash
                )
                VALUES (
                    (SELECT rol_id FROM roller
                     WHERE rol_kodu = 'CIFTCI'),
                    'Test', 'Kullanici',
                    'telefonsuz@example.com',
                    'test_hash'
                );
            """)

    def test_13_negatif_tarla_buyuklugu(self):

        kullanici_id = self.kullanici_olustur()

        with self.assertRaises(psycopg2.errors.CheckViolation):
            self.imlec.execute("""
                INSERT INTO tarlalar (
                    kullanici_id, tarla_adi,
                    il, alan_dekar
                )
                VALUES (%s, 'Test Tarla', 'Malatya', -5);
            """, (kullanici_id,))

    def analiz_olustur(self, kullanici_id, nem, ph):

        self.imlec.execute("""
            INSERT INTO toprak_analizleri (
                kullanici_id, azot, fosfor,
                potasyum, sicaklik, nem,
                ph, yagis, algoritma, analiz_turu
            )
            VALUES (
                %s, 90, 40, 40, 25,
                %s, %s, 200,
                'Random Forest', 'toprak_analizi'
            );
        """, (kullanici_id, nem, ph))

    def test_14_gecersiz_ph(self):

        kullanici_id = self.kullanici_olustur()

        with self.assertRaises(psycopg2.errors.CheckViolation):
            self.analiz_olustur(kullanici_id, 80, 15)

    def test_15_gecersiz_nem(self):

        kullanici_id = self.kullanici_olustur()

        with self.assertRaises(psycopg2.errors.CheckViolation):
            self.analiz_olustur(kullanici_id, 110, 7)

    def test_16_negatif_gelir(self):

        kullanici_id = self.kullanici_olustur()

        with self.assertRaises(psycopg2.errors.CheckViolation):
            self.imlec.execute("""
                INSERT INTO gelir_gider (
                    kullanici_id, islem_turu,
                    kategori, tutar, islem_tarihi
                )
                VALUES (
                    %s, 'gelir', 'mahsul_satisi',
                    -500, CURRENT_DATE
                );
            """, (kullanici_id,))

    def test_17_gecersiz_gelir_kategorisi(self):

        kullanici_id = self.kullanici_olustur()

        with self.assertRaises(psycopg2.errors.CheckViolation):
            self.imlec.execute("""
                INSERT INTO gelir_gider (
                    kullanici_id, islem_turu,
                    kategori, tutar, islem_tarihi
                )
                VALUES (
                    %s, 'gelir', 'gubre',
                    500, CURRENT_DATE
                );
            """, (kullanici_id,))

    def test_18_gecersiz_takvim_tarihi(self):

        kullanici_id = self.kullanici_olustur()

        with self.assertRaises(psycopg2.errors.CheckViolation):
            self.imlec.execute("""
                INSERT INTO tarim_takvimi (
                    kullanici_id, baslik,
                    etkinlik_turu,
                    baslangic_tarihi,
                    bitis_tarihi
                )
                VALUES (
                    %s, 'Test', 'ekim',
                    '2026-12-20', '2026-12-15'
                );
            """, (kullanici_id,))

    def test_19_gecersiz_model_skoru(self):

        kullanici_id = self.kullanici_olustur()

        self.analiz_olustur(kullanici_id, 80, 7)

        with self.assertRaises(psycopg2.errors.CheckViolation):
            self.imlec.execute("""
                INSERT INTO mahsul_onerileri (
                    analiz_id, mahsul_id, skor, sira
                )
                VALUES (
                    (SELECT MAX(analiz_id)
                     FROM toprak_analizleri
                     WHERE kullanici_id = %s),
                    (SELECT mahsul_id FROM mahsuller
                     WHERE mahsul_kodu = 'rice'),
                    150, 1
                );
            """, (kullanici_id,))

    def test_20_rollback(self):

        kullanici_id = self.kullanici_olustur()

        self.baglanti.rollback()

        self.imlec.execute("""
            SELECT COUNT(*) FROM kullanicilar
            WHERE kullanici_id = %s;
        """, (kullanici_id,))

        self.assertEqual(self.imlec.fetchone()[0], 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)