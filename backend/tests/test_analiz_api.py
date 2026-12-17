import os
import unittest

from uuid import uuid4
from contextlib import closing
from unittest.mock import patch

from werkzeug.security import generate_password_hash

os.environ["DB_NAME"] = "akilli_tarim_test"
os.environ["RATELIMIT_STORAGE_URI"] = "memory://"

from app import uygulama_olustur
from database.baglanti import baglanti_olustur


class AnalizApiTest(unittest.TestCase):

    @classmethod
    def setUpClass(cls):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti.cursor() as imlec:

                imlec.execute("SELECT current_database();")

                if imlec.fetchone()[0] != "akilli_tarim_test":

                    raise RuntimeError(
                        "Testler sadece test veritabanında çalışabilir."
                    )

    def setUp(self):

        self.app = uygulama_olustur()
        self.app.config["TESTING"] = True

        self.client = self.app.test_client()

        self.test_epostalar = []

        self.addCleanup(
            self._test_verilerini_temizle
        )

        self.veriler = {
            "N": 90,
            "P": 42,
            "K": 43,
            "temperature": 20.87,
            "humidity": 82.0,
            "ph": 6.5,
            "rainfall": 202.93
        }

    # ============================================
    # TEST VERILERINI TEMIZLE
    # ============================================

    def _test_verilerini_temizle(self):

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

                    imlec.execute("""
                        DELETE FROM toprak_analizleri
                        WHERE kullanici_id IN (
                            SELECT kullanici_id
                            FROM kullanicilar
                            WHERE eposta = ANY(%s)
                        );
                    """, (self.test_epostalar,))

                    imlec.execute("""
                        DELETE FROM tarlalar
                        WHERE kullanici_id IN (
                            SELECT kullanici_id
                            FROM kullanicilar
                            WHERE eposta = ANY(%s)
                        );
                    """, (self.test_epostalar,))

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

    @staticmethod
    def baslik(token):

        return {
            "Authorization": f"Bearer {token}"
        }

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

        eposta = f"analiz-test-{uuid4().hex}@example.com"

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

    def tarla_olustur(self, token):

        yanit = self.client.post(
            "/api/tarlalar",
            headers=self.baslik(token),
            json={
                "tarla_adi": "Analiz Test Tarlası",
                "il": "Malatya",
                "ilce": "Darende",
                "alan_dekar": 25,
                "mahsul_id": None,
                "aciklama": None
            }
        )

        self.assertEqual(
            yanit.status_code,
            201,
            yanit.get_json()
        )

        return yanit.get_json()["veri"]["tarla_id"]

    def analiz_olustur(
        self,
        token,
        tarla_id=None
    ):

        veri = {
            **self.veriler,
            "tarla_id": tarla_id
        }

        yanit = self.client.post(
            "/api/analizler/toprak",
            headers=self.baslik(token),
            json=veri
        )

        self.assertEqual(
            yanit.status_code,
            201,
            yanit.get_json()
        )

        return yanit.get_json()

    def gecmisi_getir(self, token, tarla_id=None):

        adres = "/api/analizler"

        if tarla_id is not None:
            adres += f"?tarla_id={tarla_id}"

        yanit = self.client.get(
            adres,
            headers=self.baslik(token)
        )

        self.assertEqual(
            yanit.status_code,
            200,
            yanit.get_json()
        )

        return yanit.get_json()["veri"]

    def admin_olustur(self):

        eposta = f"analiz-admin-{uuid4().hex}@example.com"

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

        eposta = f"analiz-muhendis-{uuid4().hex}@example.com"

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

    # ============================================
    # 1. TOKENSIZ ERISIM
    # ============================================

    def test_tokensiz_erisim(self):

        yanit = self.client.post(
            "/api/analizler/toprak",
            json=self.veriler
        )

        self.assertEqual(yanit.status_code, 401)

        gecmis = self.client.get("/api/analizler")

        self.assertEqual(gecmis.status_code, 401)

    # ============================================
    # 2. TARLASIZ TOPRAK ANALIZI
    # ============================================

    def test_tarlasiz_toprak_analizi(self):

        token = self.ciftci_olustur()

        sonuc = self.analiz_olustur(token)

        self.assertTrue(sonuc["basarili"])
        self.assertEqual(sonuc["tahmin"], "rice")
        self.assertIsNone(sonuc["tarla_id"])
        self.assertIn("analiz_id", sonuc)

        analiz_id = sonuc["analiz_id"]

        yanit = self.client.get(
            f"/api/analizler/{analiz_id}",
            headers=self.baslik(token)
        )

        self.assertEqual(yanit.status_code, 200)

        detay = yanit.get_json()["veri"]

        self.assertEqual(detay["analiz_turu"], "toprak_analizi")
        self.assertEqual(detay["azot"], 90)
        self.assertEqual(detay["fosfor"], 42)
        self.assertEqual(detay["potasyum"], 43)
        self.assertIsNone(detay["tarla_id"])
        self.assertIsNone(detay["degerlendirme"])
        self.assertGreater(len(detay["oneriler"]), 0)

        self.assertEqual(
            detay["oneriler"][0]["mahsul_kodu"],
            sonuc["tahmin"]
        )

    # ============================================
    # 3. TARLAYA BAGLI ANALIZ VE FILTRELEME
    # ============================================

    def test_tarlaya_bagli_analiz(self):

        token = self.ciftci_olustur()

        tarla_id = self.tarla_olustur(token)

        sonuc = self.analiz_olustur(
            token,
            tarla_id
        )

        self.analiz_olustur(token)

        self.assertEqual(
            sonuc["tarla_id"],
            tarla_id
        )

        tum_analizler = self.gecmisi_getir(token)

        self.assertEqual(len(tum_analizler), 2)

        tarla_analizleri = self.gecmisi_getir(
            token,
            tarla_id
        )

        self.assertEqual(len(tarla_analizleri), 1)

        self.assertEqual(
            tarla_analizleri[0]["tarla_id"],
            tarla_id
        )

        self.assertEqual(
            tarla_analizleri[0]["analiz_id"],
            sonuc["analiz_id"]
        )

    # ============================================
    # 4. MAHSUL KONTROLU KAYDI
    # ============================================

    def test_mahsul_kontrolu_kaydi(self):

        token = self.ciftci_olustur()

        for mahsul, durum in (
            ("apple", "dusuk"),
            ("rice", "yuksek")
        ):

            with self.subTest(mahsul=mahsul):

                veri = {
                    **self.veriler,
                    "secilen_mahsul": mahsul
                }

                yanit = self.client.post(
                    "/api/analizler/mahsul-kontrolu",
                    headers=self.baslik(token),
                    json=veri
                )

                self.assertEqual(
                    yanit.status_code,
                    201,
                    yanit.get_json()
                )

                sonuc = yanit.get_json()

                self.assertEqual(
                    sonuc["durum"],
                    durum
                )

                analiz_id = sonuc["analiz_id"]

                detay_yanit = self.client.get(
                    f"/api/analizler/{analiz_id}",
                    headers=self.baslik(token)
                )

                self.assertEqual(
                    detay_yanit.status_code,
                    200
                )

                detay = detay_yanit.get_json()["veri"]

                degerlendirme = detay["degerlendirme"]

                self.assertEqual(
                    degerlendirme["mahsul_kodu"],
                    mahsul
                )

                self.assertEqual(
                    degerlendirme["durum"],
                    sonuc["durum"]
                )

                self.assertEqual(
                    degerlendirme["model_skoru"],
                    sonuc["secilen_mahsul_skoru"]
                )

                self.assertEqual(
                    degerlendirme["uyari"],
                    sonuc["uyari"]
                )

                # Tekrarlanan öneri olmamalı.
                mahsul_idleri = [
                    oneri["mahsul_id"]
                    for oneri in detay["oneriler"]
                ]

                self.assertEqual(
                    len(mahsul_idleri),
                    len(set(mahsul_idleri))
                )

    # ============================================
    # 5. HATALI VERI KAYDEDILMEMELI
    # ============================================

    def test_hatali_veri_kaydedilmemeli(self):

        token = self.ciftci_olustur()

        for alan, deger in (
            ("ph", 18),
            ("humidity", 150),
            ("N", -10),
            ("P", "abc")
        ):

            with self.subTest(alan=alan):

                veri = {
                    **self.veriler,
                    alan: deger
                }

                yanit = self.client.post(
                    "/api/analizler/toprak",
                    headers=self.baslik(token),
                    json=veri
                )

                self.assertEqual(
                    yanit.status_code,
                    400
                )

        self.assertEqual(
            self.gecmisi_getir(token),
            []
        )

    # ============================================
    # 6. GECERSIZ TARLA NUMARASI
    # ============================================

    def test_gecersiz_tarla_numarasi(self):

        token = self.ciftci_olustur()

        for tarla_id in (
            -1,
            0,
            "abc",
            True
        ):

            with self.subTest(tarla_id=tarla_id):

                yanit = self.client.post(
                    "/api/analizler/toprak",
                    headers=self.baslik(token),
                    json={
                        **self.veriler,
                        "tarla_id": tarla_id
                    }
                )

                self.assertEqual(
                    yanit.status_code,
                    400
                )

        self.assertEqual(
            self.gecmisi_getir(token),
            []
        )

    # ============================================
    # 7. BASKA KULLANICININ TARLASINA ANALIZ
    # ============================================

    def test_yetkisiz_tarla_analizi(self):

        token1 = self.ciftci_olustur()
        token2 = self.ciftci_olustur()

        tarla_id = self.tarla_olustur(token1)

        yanit = self.client.post(
            "/api/analizler/toprak",
            headers=self.baslik(token2),
            json={
                **self.veriler,
                "tarla_id": tarla_id
            }
        )

        self.assertEqual(yanit.status_code, 404)

        self.assertEqual(
            self.gecmisi_getir(token2),
            []
        )

    # ============================================
    # 8. PASIF TARLAYA ANALIZ YAPILAMAMALI
    # ============================================

    def test_pasif_tarlaya_analiz(self):

        token = self.ciftci_olustur()

        tarla_id = self.tarla_olustur(token)

        silme = self.client.delete(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token)
        )

        self.assertEqual(silme.status_code, 200)

        yanit = self.client.post(
            "/api/analizler/toprak",
            headers=self.baslik(token),
            json={
                **self.veriler,
                "tarla_id": tarla_id
            }
        )

        self.assertEqual(yanit.status_code, 404)

        self.assertEqual(
            self.gecmisi_getir(token),
            []
        )

    # ============================================
    # 9. ANALIZ SAHIPLIK KONTROLU
    # ============================================

    def test_baska_kullanicinin_analizina_erisim(self):

        token1 = self.ciftci_olustur()
        token2 = self.ciftci_olustur()

        sonuc = self.analiz_olustur(token1)

        analiz_id = sonuc["analiz_id"]

        yanit = self.client.get(
            f"/api/analizler/{analiz_id}",
            headers=self.baslik(token2)
        )

        self.assertEqual(yanit.status_code, 404)

        self.assertEqual(
            self.gecmisi_getir(token2),
            []
        )

        self.assertEqual(
            len(self.gecmisi_getir(token1)),
            1
        )

    # ============================================
    # 10. SILINEN TARLANIN GECMISI KORUNMALI
    # ============================================

    def test_silinen_tarla_gecmisi_korunmali(self):

        token = self.ciftci_olustur()

        tarla_id = self.tarla_olustur(token)

        sonuc = self.analiz_olustur(
            token,
            tarla_id
        )

        yanit = self.client.delete(
            f"/api/tarlalar/{tarla_id}",
            headers=self.baslik(token)
        )

        self.assertEqual(yanit.status_code, 200)

        analizler = self.gecmisi_getir(
            token,
            tarla_id
        )

        self.assertEqual(len(analizler), 1)

        self.assertEqual(
            analizler[0]["analiz_id"],
            sonuc["analiz_id"]
        )

    # ============================================
    # 11. TRANSACTION ROLLBACK TESTI
    # ============================================

    def test_yarim_analiz_kaydi_olusmamali(self):

        token = self.ciftci_olustur()

        self.app.config["PROPAGATE_EXCEPTIONS"] = False

        # Sonuç kaydetme sırasında hata simüle et.
        with patch(
            "repositories.analiz_repository."
            "AnalizRepository.onerileri_kaydet",
            side_effect=RuntimeError(
                "Test amaçlı kayıt hatası"
            )
        ):

            yanit = self.client.post(
                "/api/analizler/toprak",
                headers=self.baslik(token),
                json=self.veriler
            )

        self.assertEqual(yanit.status_code, 500)

        # Analiz kaydı da geri alınmış olmalı.
        self.assertEqual(
            self.gecmisi_getir(token),
            []
        )

    # ============================================
    # 12. YETKISIZ ROLLER
    # ============================================

    def test_yetkisiz_roller(self):

        admin_id, admin_token = self.admin_olustur()

        muhendis_token = self.muhendis_olustur(
            admin_id
        )

        for rol, token in (
            ("ADMIN", admin_token),
            ("MUHENDIS", muhendis_token)
        ):

            with self.subTest(rol=rol):

                yanit = self.client.post(
                    "/api/analizler/toprak",
                    headers=self.baslik(token),
                    json=self.veriler
                )

                self.assertEqual(
                    yanit.status_code,
                    403
                )

                gecmis = self.client.get(
                    "/api/analizler",
                    headers=self.baslik(token)
                )

                self.assertEqual(
                    gecmis.status_code,
                    403
                )


if __name__ == "__main__":
    unittest.main(verbosity=2)