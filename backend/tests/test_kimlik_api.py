import os
import unittest
from uuid import uuid4

os.environ["DB_NAME"] = "akilli_tarim_test"
os.environ["RATELIMIT_STORAGE_URI"] = "memory://"

from app import uygulama_olustur
from database.baglanti import baglanti_olustur


class KimlikApiTest(unittest.TestCase):

    @classmethod
    def setUpClass(cls):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:
                imlec.execute("SELECT current_database();")
                veritabani = imlec.fetchone()[0]

                if veritabani != "akilli_tarim_test":
                    raise RuntimeError(
                        "Testler sadece test veritabaninda calisabilir."
                    )
        finally:
            baglanti.close()

    def setUp(self):

        self.app = uygulama_olustur()
        self.app.config["TESTING"] = True
        self.client = self.app.test_client()

        self.eposta = f"test-{uuid4().hex}@example.com"

        self.kayit_verisi = {
            "ad": "Test",
            "soyad": "Kullanici",
            "eposta": self.eposta,
            "telefon": "5551234567",
            "rol": "CIFTCI",
            "sifre": "Test12345",
            "sifre_tekrar": "Test12345",
            "il": "Malatya",
            "ilce": "Darende"
        }

        self.test_epostalar = [self.eposta]

    def tearDown(self):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:
                imlec.execute("""
                    DELETE FROM kullanicilar
                    WHERE eposta = ANY(%s);
                """, (self.test_epostalar,))

            baglanti.commit()

        except Exception:
            baglanti.rollback()
            raise

        finally:
            baglanti.close()

    def kayit_ol(self):

        return self.client.post(
            "/api/kimlik/kayit",
            json=self.kayit_verisi
        )

    def giris_yap(self, sifre="Test12345"):

        return self.client.post(
            "/api/kimlik/giris",
            json={
                "eposta": self.eposta,
                "sifre": sifre
            }
        )

    def token_al(self):

        kayit = self.kayit_ol()
        self.assertEqual(kayit.status_code, 201)

        giris = self.giris_yap()
        self.assertEqual(giris.status_code, 200)

        return giris.get_json()["veri"]["access_token"]

    def token_basligi(self, token):

        return {
            "Authorization": f"Bearer {token}"
        }

    # 1. Ciftci kaydi
    def test_ciftci_kaydi(self):

        yanit = self.kayit_ol()

        self.assertEqual(yanit.status_code, 201)
        self.assertTrue(yanit.get_json()["basarili"])
        self.assertEqual(
            yanit.get_json()["veri"]["rol"],
            "CIFTCI"
        )

    # 2. Basarili giris
    def test_basarili_giris(self):

        self.kayit_ol()

        yanit = self.giris_yap()

        self.assertEqual(yanit.status_code, 200)
        self.assertIn(
            "access_token",
            yanit.get_json()["veri"]
        )

    # 3. Hatali sifre
    def test_hatali_sifre(self):

        self.kayit_ol()

        yanit = self.giris_yap("Yanlis12345")

        self.assertEqual(yanit.status_code, 401)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "HATALI_GIRIS"
        )

    # 4. Tekrarlanan e-posta
    def test_tekrarlanan_eposta(self):

        self.kayit_ol()

        yanit = self.kayit_ol()

        self.assertEqual(yanit.status_code, 409)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "EPOSTA_MEVCUT"
        )

    # 5. Admin kaydinin engellenmesi
    def test_admin_kaydi_engellenmeli(self):

        self.kayit_verisi["rol"] = "ADMIN"

        yanit = self.kayit_ol()

        self.assertEqual(yanit.status_code, 400)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "GECERSIZ_ROL"
        )

    # 6. Sifrelerin eslesmemesi
    def test_sifreler_eslesmiyor(self):

        self.kayit_verisi["sifre_tekrar"] = "Farkli12345"

        yanit = self.kayit_ol()

        self.assertEqual(yanit.status_code, 400)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "SIFRE_ESLESMIYOR"
        )

    # 7. Onaylanmamis muhendis
    def test_muhendis_onay_bekliyor(self):

        self.kayit_verisi.pop("il")
        self.kayit_verisi.pop("ilce")

        self.kayit_verisi.update({
            "rol": "MUHENDIS",
            "uzmanlik_alani": "Toprak Bilimi",
            "diploma_numarasi": uuid4().hex
        })

        kayit = self.kayit_ol()
        self.assertEqual(kayit.status_code, 201)

        yanit = self.giris_yap()

        self.assertEqual(yanit.status_code, 403)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "ONAY_BEKLENIYOR"
        )

    # 8. Tokensiz erisim
    def test_tokensiz_erisim(self):

        yanit = self.client.get("/api/kimlik/oturum")

        self.assertEqual(yanit.status_code, 401)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "TOKEN_EKSIK"
        )

    # 9. Gecersiz token
    def test_gecersiz_token(self):

        yanit = self.client.get(
            "/api/kimlik/oturum",
            headers=self.token_basligi("sahte-token")
        )

        self.assertEqual(yanit.status_code, 401)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "TOKEN_GECERSIZ"
        )

    # 10. Gecerli oturum
    def test_gecerli_oturum(self):

        token = self.token_al()

        yanit = self.client.get(
            "/api/kimlik/oturum",
            headers=self.token_basligi(token)
        )

        self.assertEqual(yanit.status_code, 200)
        self.assertNotIn(
            "sifre_hash",
            yanit.get_json()["veri"]
        )

    # 11. Guvenli cikis
    def test_guvenli_cikis(self):

        token = self.token_al()
        baslik = self.token_basligi(token)

        cikis = self.client.post(
            "/api/kimlik/cikis",
            headers=baslik
        )

        self.assertEqual(cikis.status_code, 200)

        yanit = self.client.get(
            "/api/kimlik/oturum",
            headers=baslik
        )

        self.assertEqual(yanit.status_code, 401)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "TOKEN_IPTAL_EDILDI"
        )

    # 12. Profil goruntuleme
    def test_profil_goruntuleme(self):

        token = self.token_al()

        yanit = self.client.get(
            "/api/profil",
            headers=self.token_basligi(token)
        )

        self.assertEqual(yanit.status_code, 200)

        profil = yanit.get_json()["veri"]

        self.assertEqual(
            profil["rol_bilgileri"]["il"],
            "Malatya"
        )

        self.assertNotIn("sifre_hash", profil)

    # 13. Profil guncelleme
    def test_profil_guncelleme(self):

        token = self.token_al()
        baslik = self.token_basligi(token)

        yanit = self.client.patch(
            "/api/profil",
            headers=baslik,
            json={
                "ad": "Ahmet",
                "ilce": "Akcadag"
            }
        )

        self.assertEqual(yanit.status_code, 200)

        profil = self.client.get(
            "/api/profil",
            headers=baslik
        ).get_json()["veri"]

        self.assertEqual(profil["ad"], "Ahmet")
        self.assertEqual(
            profil["rol_bilgileri"]["ilce"],
            "Akcadag"
        )

    # 14. Yetkisiz profil degisikligi
    def test_rol_degistirme_engellenmeli(self):

        token = self.token_al()

        yanit = self.client.patch(
            "/api/profil",
            headers=self.token_basligi(token),
            json={"rol": "ADMIN"}
        )

        self.assertEqual(yanit.status_code, 400)

    # 15. Sifre degistirme
    def test_sifre_degistirme(self):

        token = self.token_al()

        yanit = self.client.patch(
            "/api/profil/sifre",
            headers=self.token_basligi(token),
            json={
                "mevcut_sifre": "Test12345",
                "yeni_sifre": "YeniTest12345",
                "yeni_sifre_tekrar": "YeniTest12345"
            }
        )

        self.assertEqual(yanit.status_code, 200)

        eski_oturum = self.client.get(
            "/api/kimlik/oturum",
            headers=self.token_basligi(token)
        )

        self.assertEqual(eski_oturum.status_code, 401)

        eski_giris = self.giris_yap("Test12345")
        self.assertEqual(eski_giris.status_code, 401)

        yeni_giris = self.giris_yap("YeniTest12345")
        self.assertEqual(yeni_giris.status_code, 200)

    # 16. Giris istek sinirlandirmasi
    def test_giris_istek_siniri(self):

        self.kayit_ol()

        for _ in range(5):
            yanit = self.giris_yap("Yanlis12345")
            self.assertEqual(yanit.status_code, 401)

        yanit = self.giris_yap("Yanlis12345")

        self.assertEqual(yanit.status_code, 429)
        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "COK_FAZLA_ISTEK"
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)