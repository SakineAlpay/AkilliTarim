import os
import unittest
from uuid import uuid4

os.environ["DB_NAME"] = "akilli_tarim_test"
os.environ["RATELIMIT_STORAGE_URI"] = "memory://"

from app import uygulama_olustur
from database.baglanti import baglanti_olustur
from werkzeug.security import generate_password_hash


class AdminApiTest(unittest.TestCase):

    @classmethod
    def setUpClass(cls):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:
                imlec.execute("SELECT current_database();")

                if imlec.fetchone()[0] != "akilli_tarim_test":
                    raise RuntimeError(
                        "Testler sadece test veritabaninda calisabilir."
                    )
        finally:
            baglanti.close()

    def setUp(self):

        self.app = uygulama_olustur()
        self.app.config["TESTING"] = True
        self.client = self.app.test_client()

        self.admin_eposta = f"admin-{uuid4().hex}@example.com"
        self.ciftci_eposta = f"ciftci-{uuid4().hex}@example.com"
        self.muhendis_eposta = f"muhendis-{uuid4().hex}@example.com"

        self.sifre = "Test12345"

        self.test_epostalar = [
            self.admin_eposta,
            self.ciftci_eposta,
            self.muhendis_eposta
        ]

        self.addCleanup(self.test_verilerini_temizle)

        self.admin_id = self.admin_olustur()

        self.ciftci_id = self.ciftci_olustur()

        self.muhendis_id = self.muhendis_olustur()

        self.admin_token = self.token_al(self.admin_eposta)

        self.ciftci_token = self.token_al(self.ciftci_eposta)

    def test_verilerini_temizle(self):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    DELETE FROM kullanicilar
                    WHERE eposta = ANY(%s);
                """, ([
                    self.ciftci_eposta,
                    self.muhendis_eposta
                ],))

                imlec.execute("""
                    DELETE FROM kullanicilar
                    WHERE eposta = %s;
                """, (self.admin_eposta,))

            baglanti.commit()

        except Exception:
            baglanti.rollback()
            raise

        finally:
            baglanti.close()

    # ============================================
    # YARDIMCI METOTLAR
    # ============================================

    def admin_olustur(self):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    INSERT INTO kullanicilar (
                        rol_id,
                        ad,
                        soyad,
                        eposta,
                        telefon,
                        sifre_hash,
                        aktif
                    )
                    VALUES (
                        (SELECT rol_id FROM roller
                         WHERE rol_kodu = 'ADMIN'),
                        %s, %s, %s, %s, %s, TRUE
                    )
                    RETURNING kullanici_id;
                """, (
                    "Test",
                    "Admin",
                    self.admin_eposta,
                    "5551234567",
                    generate_password_hash(
                        self.sifre,
                        method="scrypt"
                    )
                ))

                admin_id = imlec.fetchone()[0]

            baglanti.commit()

            return admin_id

        finally:
            baglanti.close()

    def ciftci_olustur(self):

        yanit = self.client.post(
            "/api/kimlik/kayit",
            json={
                "ad": "Test",
                "soyad": "Ciftci",
                "eposta": self.ciftci_eposta,
                "telefon": "5551234567",
                "rol": "CIFTCI",
                "sifre": self.sifre,
                "sifre_tekrar": self.sifre,
                "il": "Malatya",
                "ilce": "Darende"
            }
        )

        self.assertEqual(yanit.status_code, 201)

        return yanit.get_json()["veri"]["kullanici_id"]

    def muhendis_olustur(self):

        yanit = self.client.post(
            "/api/kimlik/kayit",
            json={
                "ad": "Test",
                "soyad": "Muhendis",
                "eposta": self.muhendis_eposta,
                "telefon": "5559876543",
                "rol": "MUHENDIS",
                "sifre": self.sifre,
                "sifre_tekrar": self.sifre,
                "uzmanlik_alani": "Toprak Bilimi",
                "diploma_numarasi": uuid4().hex
            }
        )

        self.assertEqual(yanit.status_code, 201)

        return yanit.get_json()["veri"]["kullanici_id"]

    def giris_yap(self, eposta):

        return self.client.post(
            "/api/kimlik/giris",
            json={
                "eposta": eposta,
                "sifre": self.sifre
            }
        )

    def token_al(self, eposta):

        yanit = self.giris_yap(eposta)

        self.assertEqual(yanit.status_code, 200)

        return yanit.get_json()["veri"]["access_token"]

    def baslik(self, token=None):

        if token is None:
            token = self.admin_token

        return {
            "Authorization": f"Bearer {token}"
        }

    def muhendisi_onayla(self):

        return self.client.patch(
            f"/api/admin/muhendis-basvurulari/"
            f"{self.muhendis_id}/onayla",
            headers=self.baslik()
        )

    def hesap_durumu_degistir(self, aktif):

        return self.client.patch(
            f"/api/admin/kullanicilar/"
            f"{self.ciftci_id}/durum",
            headers=self.baslik(),
            json={"aktif": aktif}
        )

    # ============================================
    # 1. BASVURULARI LISTELEME
    # ============================================

    def test_muhendis_basvurulari(self):

        yanit = self.client.get(
            "/api/admin/muhendis-basvurulari"
            "?onay_durumu=bekliyor",
            headers=self.baslik()
        )

        self.assertEqual(yanit.status_code, 200)

        basvurular = yanit.get_json()["veri"]["basvurular"]

        self.assertTrue(
            any(
                kayit["kullanici_id"] == self.muhendis_id
                for kayit in basvurular
            )
        )

    # ============================================
    # 2. MUHENDIS ONAYLAMA
    # ============================================

    def test_muhendis_onaylama(self):

        yanit = self.muhendisi_onayla()

        self.assertEqual(yanit.status_code, 200)

        self.assertEqual(
            yanit.get_json()["veri"]["onay_durumu"],
            "onaylandi"
        )

        giris = self.giris_yap(self.muhendis_eposta)

        self.assertEqual(giris.status_code, 200)

    # ============================================
    # 3. MUHENDIS REDDETME
    # ============================================

    def test_muhendis_reddetme(self):

        yanit = self.client.patch(
            f"/api/admin/muhendis-basvurulari/"
            f"{self.muhendis_id}/reddet",
            headers=self.baslik(),
            json={
                "red_nedeni": "Diploma bilgileri dogrulanamadi."
            }
        )

        self.assertEqual(yanit.status_code, 200)

        giris = self.giris_yap(self.muhendis_eposta)

        self.assertEqual(giris.status_code, 403)

        self.assertEqual(
            giris.get_json()["hata_kodu"],
            "BASVURU_REDDEDILDI"
        )

    # ============================================
    # 4. GECERSIZ RET NEDENI
    # ============================================

    def test_gecersiz_ret_nedeni(self):

        yanit = self.client.patch(
            f"/api/admin/muhendis-basvurulari/"
            f"{self.muhendis_id}/reddet",
            headers=self.baslik(),
            json={"red_nedeni": ""}
        )

        self.assertEqual(yanit.status_code, 400)

    # ============================================
    # 5. TEKRAR ONAYLAMA ENGELI
    # ============================================

    def test_tekrar_onaylama_engellenmeli(self):

        ilk_yanit = self.muhendisi_onayla()

        self.assertEqual(ilk_yanit.status_code, 200)

        ikinci_yanit = self.muhendisi_onayla()

        self.assertEqual(ikinci_yanit.status_code, 404)

    # ============================================
    # 6. KULLANICILARI LISTELEME
    # ============================================

    def test_kullanicilari_listeleme(self):

        yanit = self.client.get(
            "/api/admin/kullanicilar",
            headers=self.baslik()
        )

        self.assertEqual(yanit.status_code, 200)

        kullanicilar = yanit.get_json()["veri"]["kullanicilar"]

        self.assertTrue(
            any(
                k["kullanici_id"] == self.ciftci_id
                for k in kullanicilar
            )
        )

        for kullanici in kullanicilar:

            self.assertNotEqual(kullanici["rol"], "ADMIN")

            self.assertNotIn("sifre_hash", kullanici)

    # ============================================
    # 7. ROL FILTRELEME
    # ============================================

    def test_rol_filtreleme(self):

        yanit = self.client.get(
            "/api/admin/kullanicilar?rol=CIFTCI",
            headers=self.baslik()
        )

        self.assertEqual(yanit.status_code, 200)

        kullanicilar = yanit.get_json()["veri"]["kullanicilar"]

        self.assertGreater(len(kullanicilar), 0)

        for kullanici in kullanicilar:

            self.assertEqual(kullanici["rol"], "CIFTCI")

    # ============================================
    # 8. KULLANICI ARAMA
    # ============================================

    def test_kullanici_arama(self):

        yanit = self.client.get(
            "/api/admin/kullanicilar",
            query_string={
                "arama": self.ciftci_eposta
            },
            headers=self.baslik()
        )

        self.assertEqual(yanit.status_code, 200)

        kullanicilar = yanit.get_json()["veri"]["kullanicilar"]

        self.assertEqual(len(kullanicilar), 1)

        self.assertEqual(
            kullanicilar[0]["kullanici_id"],
            self.ciftci_id
        )

    # ============================================
    # 9. HESAP PASIFLESTIRME
    # ============================================

    def test_hesap_pasiflestirme(self):

        yanit = self.hesap_durumu_degistir(False)

        self.assertEqual(yanit.status_code, 200)

        giris = self.giris_yap(self.ciftci_eposta)

        self.assertEqual(giris.status_code, 403)

        self.assertEqual(
            giris.get_json()["hata_kodu"],
            "HESAP_PASIF"
        )

        oturum = self.client.get(
            "/api/kimlik/oturum",
            headers=self.baslik(self.ciftci_token)
        )

        self.assertEqual(oturum.status_code, 403)

    # ============================================
    # 10. HESAP AKTIFLESTIRME
    # ============================================

    def test_hesap_aktiflestirme(self):

        self.assertEqual(
            self.hesap_durumu_degistir(False).status_code,
            200
        )

        self.assertEqual(
            self.hesap_durumu_degistir(True).status_code,
            200
        )

        giris = self.giris_yap(self.ciftci_eposta)

        self.assertEqual(giris.status_code, 200)

    # ============================================
    # 11. ESKI TOKENIN GECERSIZ KALMASI
    # ============================================

    def test_eski_token_gecersiz_kalmali(self):

        self.hesap_durumu_degistir(False)

        self.hesap_durumu_degistir(True)

        yanit = self.client.get(
            "/api/kimlik/oturum",
            headers=self.baslik(self.ciftci_token)
        )

        self.assertEqual(yanit.status_code, 401)

        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "TOKEN_GECERSIZ"
        )

    # ============================================
    # 12. ADMIN KENDISINI PASIFLESTIREMEZ
    # ============================================

    def test_admin_kendisini_pasiflestiremez(self):

        yanit = self.client.patch(
            f"/api/admin/kullanicilar/"
            f"{self.admin_id}/durum",
            headers=self.baslik(),
            json={"aktif": False}
        )

        self.assertEqual(yanit.status_code, 403)

    # ============================================
    # 13. CIFTCI ADMIN API'LERINE ERISEMEZ
    # ============================================

    def test_ciftci_yetkisiz_erisim(self):

        yanit = self.client.get(
            "/api/admin/kullanicilar",
            headers=self.baslik(self.ciftci_token)
        )

        self.assertEqual(yanit.status_code, 403)

        self.assertEqual(
            yanit.get_json()["hata_kodu"],
            "YETKISIZ_ISLEM"
        )

    # ============================================
    # 14. MUHENDIS ADMIN API'LERINE ERISEMEZ
    # ============================================

    def test_muhendis_yetkisiz_erisim(self):

        self.assertEqual(
            self.muhendisi_onayla().status_code,
            200
        )

        token = self.token_al(self.muhendis_eposta)

        yanit = self.client.get(
            "/api/admin/istatistikler",
            headers=self.baslik(token)
        )

        self.assertEqual(yanit.status_code, 403)

    # ============================================
    # 15. SISTEM ISTATISTIKLERI
    # ============================================

    def test_sistem_istatistikleri(self):

        yanit = self.client.get(
            "/api/admin/istatistikler",
            headers=self.baslik()
        )

        self.assertEqual(yanit.status_code, 200)

        veri = yanit.get_json()["veri"]

        self.assertGreaterEqual(veri["toplam_kullanici"], 3)

        self.assertGreaterEqual(veri["toplam_ciftci"], 1)

        self.assertGreaterEqual(veri["toplam_muhendis"], 1)

        self.assertGreaterEqual(veri["bekleyen_basvuru"], 1)

        self.assertEqual(veri["toplam_mahsul"], 22)

    # ============================================
    # 16. TOKENSIZ ADMIN ERISIMI
    # ============================================

    def test_tokensiz_admin_erisimi(self):

        yanit = self.client.get(
            "/api/admin/istatistikler"
        )

        self.assertEqual(yanit.status_code, 401)


if __name__ == "__main__":
    unittest.main(verbosity=2)