import os
import unittest

from uuid import uuid4
from contextlib import closing

from werkzeug.security import generate_password_hash

os.environ["DB_NAME"] = "akilli_tarim_test"
os.environ["RATELIMIT_STORAGE_URI"] = "memory://"

from app import uygulama_olustur
from database.baglanti import baglanti_olustur


class TarlaApiTest(unittest.TestCase):

    @classmethod
    def setUpClass(cls):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti.cursor() as imlec:

                imlec.execute("SELECT current_database();")

                veritabani = imlec.fetchone()[0]

                if veritabani != "akilli_tarim_test":

                    raise RuntimeError(
                        "Testler sadece test veritabanında çalışabilir."
                    )

    def setUp(self):

        self.app = uygulama_olustur()
        self.app.config["TESTING"] = True

        self.client = self.app.test_client()

        self.test_epostalar = []

        self.addCleanup(self._test_verilerini_temizle)
        self.tarla_verisi = {
            "tarla_adi": "Test Tarlası",
            "il": "Malatya",
            "ilce": "Darende",
            "alan_dekar": 25.50,
            "mahsul_id": None,
            "aciklama": "Otomatik test tarlası"
        }

    # ============================================
    # TEST VERILERINI TEMIZLE
    # ============================================

    def _test_verilerini_temizle(self):
        # Bu metod unittest tarafından ayrı bir test
        # olarak çalıştırılırsa işlem yapmaz.
        if not self.test_epostalar:
            return

        with closing(baglanti_olustur()) as baglanti:

            with baglanti:

                with baglanti.cursor() as imlec:

                    imlec.execute("SELECT current_database();")

                    if imlec.fetchone()[0] != "akilli_tarim_test":

                        raise RuntimeError(
                            "Yanlış veritabanında temizleme engellendi."
                        )

                    # Tarlalar kullanıcılardan önce silinmeli.
                    imlec.execute("""
                        DELETE FROM tarlalar
                        WHERE kullanici_id IN (
                            SELECT kullanici_id
                            FROM kullanicilar
                            WHERE eposta = ANY(%s)
                        );
                    """, (self.test_epostalar,))

                    # Mühendis onay ilişkilerini kaldır.
                    imlec.execute("""
                        DELETE FROM ziraat_muhendisleri
                        WHERE kullanici_id IN (
                            SELECT kullanici_id
                            FROM kullanicilar
                            WHERE eposta = ANY(%s)
                        );
                    """, (self.test_epostalar,))

                    imlec.execute("""
                        DELETE FROM kullanicilar
                        WHERE eposta = ANY(%s);
                    """, (self.test_epostalar,))

    # ============================================
    # YARDIMCI METOTLAR
    # ============================================

    def giris_yap(self, eposta):

        yanit = self.client.post(
            "/api/kimlik/giris",
            json={
                "eposta": eposta,
                "sifre": "Test12345"
            }
        )

        self.assertEqual(
            yanit.status_code,
            200,
            yanit.get_json()
        )

        return yanit.get_json()["veri"]["access_token"]

    def ciftci_olustur(self):

        eposta = f"test-{uuid4().hex}@example.com"

        self.test_epostalar.append(eposta)

        yanit = self.client.post(
            "/api/kimlik/kayit",
            json={
                "ad": "Test",
                "soyad": "Çiftçi",
                "eposta": eposta,
                "telefon": "5551234567",
                "rol": "CIFTCI",
                "sifre": "Test12345",
                "sifre_tekrar": "Test12345",
                "il": "Malatya",
                "ilce": "Darende"
            }
        )

        self.assertEqual(
            yanit.status_code,
            201,
            yanit.get_json()
        )

        return self.giris_yap(eposta)

    def admin_olustur(self):

        eposta = f"test-admin-{uuid4().hex}@example.com"

        self.test_epostalar.append(eposta)

        with closing(baglanti_olustur()) as baglanti:

            with baglanti:

                with baglanti.cursor() as imlec:

                    imlec.execute("""
                        INSERT INTO kullanicilar (
                            rol_id,
                            ad,
                            soyad,
                            eposta,
                            sifre_hash,
                            telefon,
                            aktif
                        )
                        VALUES (
                            (
                                SELECT rol_id
                                FROM roller
                                WHERE rol_kodu = 'ADMIN'
                            ),
                            %s, %s, %s, %s, %s, TRUE
                        )
                        RETURNING kullanici_id;
                    """, (
                        "Test",
                        "Admin",
                        eposta,
                        generate_password_hash(
                            "Test12345",
                            method="scrypt"
                        ),
                        "5551234567"
                    ))

                    admin_id = imlec.fetchone()[0]

        return admin_id, self.giris_yap(eposta)

    def muhendis_olustur(self, admin_id):

        eposta = f"test-muhendis-{uuid4().hex}@example.com"

        self.test_epostalar.append(eposta)

        yanit = self.client.post(
            "/api/kimlik/kayit",
            json={
                "ad": "Test",
                "soyad": "Mühendis",
                "eposta": eposta,
                "telefon": "5551234567",
                "rol": "MUHENDIS",
                "sifre": "Test12345",
                "sifre_tekrar": "Test12345",
                "uzmanlik_alani": "Toprak Bilimi",
                "diploma_numarasi": uuid4().hex
            }
        )

        self.assertEqual(
            yanit.status_code,
            201,
            yanit.get_json()
        )

        with closing(baglanti_olustur()) as baglanti:

            with baglanti:

                with baglanti.cursor() as imlec:

                    imlec.execute("""
                        UPDATE ziraat_muhendisleri
                        SET
                            onay_durumu = 'onaylandi',
                            onaylayan_id = %s,
                            onay_tarihi = CURRENT_TIMESTAMP
                        WHERE kullanici_id = (
                            SELECT kullanici_id
                            FROM kullanicilar
                            WHERE eposta = %s
                        );
                    """, (
                        admin_id,
                        eposta
                    ))

        return self.giris_yap(eposta)

    @staticmethod
    def baslik(token):

        return {
            "Authorization": f"Bearer {token}"
        }

    def tarla_olustur(self, token, veri=None):

        yanit = self.client.post(
            "/api/tarlalar",
            headers=self.baslik(token),
            json=(
                self.tarla_verisi
                if veri is None
                else veri
            )
        )

        self.assertEqual(
            yanit.status_code,
            201,
            yanit.get_json()
        )

        return yanit.get_json()["veri"]["tarla_id"]

    # ============================================
    # 1. TOKEN OLMADAN ERISIM
    # ============================================

    def test_tokensiz_erisim(self):

        yanit = self.client.get("/api/tarlalar")

        self.assertEqual(yanit.status_code, 401)

    # ============================================
    # 2. BOS TARLA LISTESI
    # ============================================

    def test_bos_tarla_listesi(self):

        token = self.ciftci_olustur()

        yanit = self.client.get(
            "/api/tarlalar",
            headers=self.baslik(token)
        )

        self.assertEqual(yanit.status_code, 200)

        self.assertEqual(
            yanit.get_json()["veri"],
            []
        )

    # ============================================
    # 3. TARLA EKLEME VE DETAY
    # ============================================

    def test_tarla_ekleme_ve_detay(self):

        token = self.ciftci_olustur()

        tarla_id = self.tarla_olustur(token)

        yanit = self.client.get(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token)
        )

        self.assertEqual(yanit.status_code, 200)

        tarla = yanit.get_json()["veri"]

        self.assertEqual(
            tarla["tarla_adi"],
            "Test Tarlası"
        )

        self.assertEqual(tarla["il"], "Malatya")
        self.assertEqual(tarla["ilce"], "Darende")
        self.assertEqual(tarla["alan_dekar"], 25.50)
        self.assertTrue(tarla["aktif"])

    # ============================================
    # 4. KULLANICILAR ARASI VERI IZOLASYONU
    # ============================================

    def test_baska_kullanicinin_tarlasina_erisim(self):

        token1 = self.ciftci_olustur()
        token2 = self.ciftci_olustur()

        tarla_id = self.tarla_olustur(token1)

        liste = self.client.get(
            "/api/tarlalar",
            headers=self.baslik(token2)
        )

        self.assertEqual(liste.status_code, 200)
        self.assertEqual(liste.get_json()["veri"], [])

        detay = self.client.get(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token2)
        )

        self.assertEqual(detay.status_code, 404)

        guncelleme = self.client.put(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token2),
            json=self.tarla_verisi
        )

        self.assertEqual(
            guncelleme.status_code,
            404
        )

        silme = self.client.delete(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token2)
        )

        self.assertEqual(silme.status_code, 404)

        # Gerçek tarla sahibi erişmeye devam etmeli.
        sahip_detay = self.client.get(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token1)
        )

        self.assertEqual(
            sahip_detay.status_code,
            200
        )

    # ============================================
    # 5. TARLA GUNCELLEME
    # ============================================

    def test_tarla_guncelleme(self):

        token = self.ciftci_olustur()

        tarla_id = self.tarla_olustur(token)

        yeni_veri = {
            **self.tarla_verisi,
            "tarla_adi": "Güncellenen Tarla",
            "alan_dekar": 50.75
        }

        yanit = self.client.put(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token),
            json=yeni_veri
        )

        self.assertEqual(yanit.status_code, 200)

        detay = self.client.get(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token)
        ).get_json()["veri"]

        self.assertEqual(
            detay["tarla_adi"],
            "Güncellenen Tarla"
        )

        self.assertEqual(
            detay["alan_dekar"],
            50.75
        )

    # ============================================
    # 6. MANTIKSAL SILME
    # ============================================

    def test_tarla_silme(self):

        token = self.ciftci_olustur()

        tarla_id = self.tarla_olustur(token)

        yanit = self.client.delete(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token)
        )

        self.assertEqual(yanit.status_code, 200)

        liste = self.client.get(
            "/api/tarlalar",
            headers=self.baslik(token)
        )

        self.assertEqual(liste.get_json()["veri"], [])

        detay = self.client.get(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token)
        )

        self.assertEqual(detay.status_code, 404)

        # Veri fiziksel olarak silinmemiş olmalı.
        with closing(baglanti_olustur()) as baglanti:

            with baglanti.cursor() as imlec:

                imlec.execute("""
                    SELECT aktif
                    FROM tarlalar
                    WHERE tarla_id = %s;
                """, (tarla_id,))

                kayit = imlec.fetchone()

                self.assertIsNotNone(kayit)
                self.assertFalse(kayit[0])

    # ============================================
    # 7. GECERSIZ TARLA ALANI
    # ============================================

    def test_gecersiz_tarla_alani(self):

        token = self.ciftci_olustur()

        gecersiz_degerler = [
            -10,
            0,
            "abc",
            None,
            True,
            "NaN",
            "Infinity",
            1.123,
            10000000000
        ]

        for alan in gecersiz_degerler:

            with self.subTest(alan=alan):

                veri = {
                    **self.tarla_verisi,
                    "alan_dekar": alan
                }

                yanit = self.client.post(
                    "/api/tarlalar",
                    headers=self.baslik(token),
                    json=veri
                )

                self.assertEqual(
                    yanit.status_code,
                    400
                )

    # ============================================
    # 8. EKSIK ZORUNLU ALAN
    # ============================================

    def test_eksik_zorunlu_alan(self):

        token = self.ciftci_olustur()

        for alan in ("tarla_adi", "il", "alan_dekar"):

            with self.subTest(alan=alan):

                veri = self.tarla_verisi.copy()

                veri.pop(alan)

                yanit = self.client.post(
                    "/api/tarlalar",
                    headers=self.baslik(token),
                    json=veri
                )

                self.assertEqual(
                    yanit.status_code,
                    400
                )

    # ============================================
    # 9. GECERSIZ MAHSUL
    # ============================================

    def test_gecersiz_mahsul(self):

        token = self.ciftci_olustur()

        veri = {
            **self.tarla_verisi,
            "mahsul_id": 0
        }

        yanit = self.client.post(
            "/api/tarlalar",
            headers=self.baslik(token),
            json=veri
        )

        self.assertEqual(yanit.status_code, 400)

    # ============================================
    # 10. KULLANICI KIMLIGI MANIPULASYONU
    # ============================================

    def test_kullanici_id_manipulasyonu(self):

        token = self.ciftci_olustur()

        veri = {
            **self.tarla_verisi,
            "kullanici_id": 999999
        }

        yanit = self.client.post(
            "/api/tarlalar",
            headers=self.baslik(token),
            json=veri
        )

        self.assertEqual(yanit.status_code, 400)

    # ============================================
    # 11. MAHSUL LISTELEME VE SECME
    # ============================================

    def test_mahsul_listeleme(self):

        token = self.ciftci_olustur()

        yanit = self.client.get(
            "/api/tarlalar/mahsuller",
            headers=self.baslik(token)
        )

        self.assertEqual(yanit.status_code, 200)

        mahsuller = yanit.get_json()["veri"]

        self.assertGreater(len(mahsuller), 0)

        mahsul = mahsuller[0]

        self.assertIn("mahsul_id", mahsul)
        self.assertIn("mahsul_adi", mahsul)

        veri = {
            **self.tarla_verisi,
            "mahsul_id": mahsul["mahsul_id"]
        }

        tarla_id = self.tarla_olustur(token, veri)

        detay = self.client.get(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token)
        ).get_json()["veri"]

        self.assertEqual(
            detay["mahsul_adi"],
            mahsul["mahsul_adi"]
        )

    # ============================================
    # 12. YETKISIZ KULLANICI ROLLERI
    # ============================================

    def test_yetkisiz_roller(self):

        admin_id, admin_token = self.admin_olustur()

        muhendis_token = self.muhendis_olustur(
            admin_id
        )

        for token in (admin_token, muhendis_token):

            with self.subTest(rol_token=token[:8]):

                baslik = self.baslik(token)

                liste = self.client.get(
                    "/api/tarlalar",
                    headers=baslik
                )

                self.assertEqual(
                    liste.status_code,
                    403
                )

                ekleme = self.client.post(
                    "/api/tarlalar",
                    headers=baslik,
                    json=self.tarla_verisi
                )

                self.assertEqual(
                    ekleme.status_code,
                    403
                )


if __name__ == "__main__":
    unittest.main(verbosity=2)