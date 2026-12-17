import os
import unittest

from contextlib import contextmanager, closing
from uuid import uuid4

from werkzeug.security import generate_password_hash

os.environ["DB_NAME"] = "akilli_tarim_test"
os.environ["RATELIMIT_STORAGE_URI"] = "memory://"

from app import uygulama_olustur
from database.baglanti import baglanti_olustur


class RehberApiTest(unittest.TestCase):

    API = "/api/rehberler"
    SIFRE = "Test12345"

    # ============================================
    # GUVENLI TEST VERITABANI BAGLANTISI
    # ============================================

    @staticmethod
    @contextmanager
    def veritabani_imleci():

        with closing(baglanti_olustur()) as baglanti:

            with baglanti:

                with baglanti.cursor() as imlec:

                    imlec.execute(
                        "SELECT current_database();"
                    )

                    veritabani = imlec.fetchone()[0]

                    if veritabani != "akilli_tarim_test":

                        raise RuntimeError(
                            "Testler sadece test veritabaninda calisabilir."
                        )

                    yield imlec

    # ============================================
    # TEST KULLANICISI OLUSTURMA
    # ============================================

    @classmethod
    def kullanici_olustur(
        cls,
        imlec,
        rol,
        sifre_hash
    ):

        eposta = f"rehber-{uuid4().hex}@example.com"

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
                (
                    SELECT rol_id
                    FROM roller
                    WHERE rol_kodu = %s
                ),
                %s, %s, %s, %s, %s, TRUE
            )
            RETURNING kullanici_id;
        """, (
            rol,
            "Rehber",
            "Test",
            eposta,
            "5551234567",
            sifre_hash
        ))

        kullanici_id = imlec.fetchone()[0]

        return kullanici_id, eposta

    # ============================================
    # TEST HAZIRLIGI
    # ============================================

    @classmethod
    def setUpClass(cls):

        cls.app = uygulama_olustur()
        cls.app.config["TESTING"] = True

        sifre_hash = generate_password_hash(
            cls.SIFRE,
            method="scrypt"
        )

        with cls.veritabani_imleci() as imlec:

            cls.admin_id, cls.admin_eposta = (
                cls.kullanici_olustur(
                    imlec,
                    "ADMIN",
                    sifre_hash
                )
            )

            cls.ciftci_id, cls.ciftci_eposta = (
                cls.kullanici_olustur(
                    imlec,
                    "CIFTCI",
                    sifre_hash
                )
            )

            cls.muhendis_id, cls.muhendis_eposta = (
                cls.kullanici_olustur(
                    imlec,
                    "MUHENDIS",
                    sifre_hash
                )
            )

            cls.diger_muhendis_id, cls.diger_muhendis_eposta = (
                cls.kullanici_olustur(
                    imlec,
                    "MUHENDIS",
                    sifre_hash
                )
            )

            imlec.execute("""
                INSERT INTO ciftciler (
                    kullanici_id,
                    il,
                    ilce
                )
                VALUES (%s, %s, %s);
            """, (
                cls.ciftci_id,
                "Malatya",
                "Darende"
            ))

            for muhendis_id in (
                cls.muhendis_id,
                cls.diger_muhendis_id
            ):

                imlec.execute("""
                    INSERT INTO ziraat_muhendisleri (
                        kullanici_id,
                        uzmanlik_alani,
                        diploma_numarasi,
                        onay_durumu,
                        onaylayan_id,
                        onay_tarihi
                    )
                    VALUES (
                        %s, %s, %s,
                        'onaylandi',
                        %s,
                        CURRENT_TIMESTAMP
                    );
                """, (
                    muhendis_id,
                    "Toprak Bilimi",
                    uuid4().hex,
                    cls.admin_id
                ))

            imlec.execute("""
                SELECT mahsul_id
                FROM mahsuller
                WHERE aktif = TRUE
                ORDER BY mahsul_id
                LIMIT 1;
            """)

            mahsul = imlec.fetchone()

            if mahsul is None:

                raise RuntimeError(
                    "Test veritabaninda aktif mahsul bulunamadi."
                )

            cls.mahsul_id = mahsul[0]

        cls.addClassCleanup(cls.kullanicilari_temizle)

        with cls.app.test_client() as istemci:

            cls.admin_token = cls.token_al(
                istemci,
                cls.admin_eposta
            )

            cls.ciftci_token = cls.token_al(
                istemci,
                cls.ciftci_eposta
            )

            cls.muhendis_token = cls.token_al(
                istemci,
                cls.muhendis_eposta
            )

            cls.diger_muhendis_token = cls.token_al(
                istemci,
                cls.diger_muhendis_eposta
            )

    # ============================================
    # TEST VERILERINI TEMIZLEME
    # ============================================

    @classmethod
    def kullanicilari_temizle(cls):

        with cls.veritabani_imleci() as imlec:

            imlec.execute("""
                DELETE FROM mahsul_rehberleri
                WHERE muhendis_id = ANY(%s);
            """, ([
                cls.muhendis_id,
                cls.diger_muhendis_id
            ],))

            imlec.execute("""
                DELETE FROM kullanicilar
                WHERE kullanici_id = ANY(%s);
            """, ([
                cls.ciftci_id,
                cls.muhendis_id,
                cls.diger_muhendis_id
            ],))

            imlec.execute("""
                DELETE FROM kullanicilar
                WHERE kullanici_id = %s;
            """, (cls.admin_id,))

    def setUp(self):

        self.client = self.app.test_client()

        self.addCleanup(self.rehberleri_temizle)

        self.rehber_verisi = {
            "mahsul_id": self.mahsul_id,
            "baslik": f"Test Rehberi {uuid4().hex[:8]}",
            "ekim_bilgisi": "Test ekim bilgisi.",
            "hasat_bilgisi": "Test hasat bilgisi.",
            "sulama_bilgisi": "Test sulama bilgisi.",
            "toprak_gereksinimi": "Test toprak bilgisi.",
            "gubreleme_bilgisi": "Test gubreleme bilgisi.",
            "hastalik_ve_zararlilar": "Test hastalik bilgisi.",
            "genel_aciklama": "Otomatik test rehberi.",
            "kaynaklar": "Otomatik test icin ornek kaynak."
        }

    def rehberleri_temizle(self):

        with self.veritabani_imleci() as imlec:

            imlec.execute("""
                DELETE FROM mahsul_rehberleri
                WHERE muhendis_id = ANY(%s);
            """, ([
                self.muhendis_id,
                self.diger_muhendis_id
            ],))

    # ============================================
    # YARDIMCI METOTLAR
    # ============================================

    @classmethod
    def token_al(cls, istemci, eposta):

        yanit = istemci.post(
            "/api/kimlik/giris",
            json={
                "eposta": eposta,
                "sifre": cls.SIFRE
            }
        )

        if yanit.status_code != 200:

            raise RuntimeError(
                f"Test girisi basarisiz: {yanit.status_code}"
            )

        return yanit.get_json()["veri"]["access_token"]

    @staticmethod
    def baslik(token):

        return {
            "Authorization": f"Bearer {token}"
        }

    def rehber_olustur(self):

        yanit = self.client.post(
            self.API,
            headers=self.baslik(self.muhendis_token),
            json=self.rehber_verisi
        )

        self.assertEqual(yanit.status_code, 201)

        return yanit.get_json()["veri"]["rehber_id"]

    def onaya_gonder(self, rehber_id):

        yanit = self.client.patch(
            f"{self.API}/{rehber_id}/onaya-gonder",
            headers=self.baslik(self.muhendis_token)
        )

        self.assertEqual(yanit.status_code, 200)

    def onayla(self, rehber_id):

        yanit = self.client.patch(
            f"{self.API}/{rehber_id}/onayla",
            headers=self.baslik(self.admin_token)
        )

        self.assertEqual(yanit.status_code, 200)

    def rehber_getir(self, rehber_id, token):

        return self.client.get(
            f"{self.API}/{rehber_id}",
            headers=self.baslik(token)
        )

    # ============================================
    # 1. TOKEN OLMADAN ERISIM
    # ============================================

    def test_tokensiz_erisim(self):

        yanit = self.client.get(self.API)

        self.assertEqual(yanit.status_code, 401)

    # ============================================
    # 2. MAHSULLERI LISTELEME
    # ============================================

    def test_mahsulleri_listeleme(self):

        yanit = self.client.get(
            f"{self.API}/mahsuller",
            headers=self.baslik(self.muhendis_token)
        )

        self.assertEqual(yanit.status_code, 200)

        mahsuller = yanit.get_json()["veri"]

        self.assertIn(
            self.mahsul_id,
            [mahsul["mahsul_id"] for mahsul in mahsuller]
        )

    # ============================================
    # 3. REHBER OLUSTURMA
    # ============================================

    def test_rehber_olusturma(self):

        rehber_id = self.rehber_olustur()

        yanit = self.rehber_getir(
            rehber_id,
            self.muhendis_token
        )

        self.assertEqual(yanit.status_code, 200)

        veri = yanit.get_json()["veri"]

        self.assertEqual(veri["onay_durumu"], "taslak")

        self.assertEqual(
            veri["muhendis_id"],
            self.muhendis_id
        )

    # ============================================
    # 4. CIFTCI REHBER OLUSTURAMAZ
    # ============================================

    def test_ciftci_rehber_olusturamaz(self):

        yanit = self.client.post(
            self.API,
            headers=self.baslik(self.ciftci_token),
            json=self.rehber_verisi
        )

        self.assertEqual(yanit.status_code, 403)

    # ============================================
    # 5. ADMIN REHBER OLUSTURAMAZ
    # ============================================

    def test_admin_rehber_olusturamaz(self):

        yanit = self.client.post(
            self.API,
            headers=self.baslik(self.admin_token),
            json=self.rehber_verisi
        )

        self.assertEqual(yanit.status_code, 403)

    # ============================================
    # 6. ZORUNLU ALAN KONTROLU
    # ============================================

    def test_zorunlu_alanlar(self):

        for alan in (
            "baslik",
            "ekim_bilgisi",
            "hasat_bilgisi",
            "sulama_bilgisi",
            "toprak_gereksinimi",
            "kaynaklar"
        ):

            with self.subTest(alan=alan):

                veri = dict(self.rehber_verisi)

                veri.pop(alan)

                yanit = self.client.post(
                    self.API,
                    headers=self.baslik(self.muhendis_token),
                    json=veri
                )

                self.assertEqual(yanit.status_code, 400)

    # ============================================
    # 7. GECERSIZ MAHSUL
    # ============================================

    def test_gecersiz_mahsul(self):

        self.rehber_verisi["mahsul_id"] = 2147483647

        yanit = self.client.post(
            self.API,
            headers=self.baslik(self.muhendis_token),
            json=self.rehber_verisi
        )

        self.assertEqual(yanit.status_code, 400)

    # ============================================
    # 8. DISARIDAN ONAY DURUMU BELIRLENEMEZ
    # ============================================

    def test_onay_durumu_manipulasyonu(self):

        self.rehber_verisi["onay_durumu"] = "onaylandi"

        yanit = self.client.post(
            self.API,
            headers=self.baslik(self.muhendis_token),
            json=self.rehber_verisi
        )

        self.assertEqual(yanit.status_code, 400)

    # ============================================
    # 9. TASLAK CIFTCIYE GOSTERILMEZ
    # ============================================

    def test_taslak_ciftciye_gosterilmez(self):

        rehber_id = self.rehber_olustur()

        detay = self.rehber_getir(
            rehber_id,
            self.ciftci_token
        )

        self.assertEqual(detay.status_code, 404)

        liste = self.client.get(
            self.API,
            headers=self.baslik(self.ciftci_token)
        )

        self.assertEqual(liste.status_code, 200)

        self.assertNotIn(
            rehber_id,
            [
                r["rehber_id"]
                for r in liste.get_json()["veri"]
            ]
        )

    # ============================================
    # 10. REHBER GUNCELLEME
    # ============================================

    def test_rehber_guncelleme(self):

        rehber_id = self.rehber_olustur()

        self.rehber_verisi["baslik"] = "Yeni Baslik"

        yanit = self.client.put(
            f"{self.API}/{rehber_id}",
            headers=self.baslik(self.muhendis_token),
            json=self.rehber_verisi
        )

        self.assertEqual(yanit.status_code, 200)

        detay = self.rehber_getir(
            rehber_id,
            self.muhendis_token
        )

        self.assertEqual(
            detay.get_json()["veri"]["baslik"],
            "Yeni Baslik"
        )

    # ============================================
    # 11. REHBER SAHIPLIGI KONTROLU
    # ============================================

    def test_baskasinin_rehberine_erisim(self):

        rehber_id = self.rehber_olustur()

        adres = f"{self.API}/{rehber_id}"

        baslik = self.baslik(
            self.diger_muhendis_token
        )

        islemler = [
            ("GET", adres, None),
            ("PUT", adres, self.rehber_verisi),
            ("DELETE", adres, None),
            ("PATCH", f"{adres}/onaya-gonder", None)
        ]

        for metot, url, veri in islemler:

            with self.subTest(metot=metot):

                yanit = self.client.open(
                    url,
                    method=metot,
                    headers=baslik,
                    json=veri
                )

                self.assertEqual(yanit.status_code, 404)

    # ============================================
    # 12. REHBER SILME
    # ============================================

    def test_rehber_silme(self):

        rehber_id = self.rehber_olustur()

        yanit = self.client.delete(
            f"{self.API}/{rehber_id}",
            headers=self.baslik(self.muhendis_token)
        )

        self.assertEqual(yanit.status_code, 200)

        detay = self.rehber_getir(
            rehber_id,
            self.muhendis_token
        )

        self.assertEqual(detay.status_code, 404)

    # ============================================
    # 13. ONAYA GONDERME
    # ============================================

    def test_onaya_gonderme(self):

        rehber_id = self.rehber_olustur()

        self.onaya_gonder(rehber_id)

        detay = self.rehber_getir(
            rehber_id,
            self.muhendis_token
        )

        self.assertEqual(
            detay.get_json()["veri"]["onay_durumu"],
            "bekliyor"
        )

        ciftci_detay = self.rehber_getir(
            rehber_id,
            self.ciftci_token
        )

        self.assertEqual(
            ciftci_detay.status_code,
            404
        )

    # ============================================
    # 14. BEKLEYEN REHBER DEGISTIRILEMEZ
    # ============================================

    def test_bekleyen_rehber_degistirilemez(self):

        rehber_id = self.rehber_olustur()

        self.onaya_gonder(rehber_id)

        adres = f"{self.API}/{rehber_id}"

        baslik = self.baslik(self.muhendis_token)

        guncelle = self.client.put(
            adres,
            headers=baslik,
            json=self.rehber_verisi
        )

        sil = self.client.delete(
            adres,
            headers=baslik
        )

        tekrar = self.client.patch(
            f"{adres}/onaya-gonder",
            headers=baslik
        )

        self.assertEqual(guncelle.status_code, 409)
        self.assertEqual(sil.status_code, 409)
        self.assertEqual(tekrar.status_code, 409)

    # ============================================
    # 15. MUHENDIS KENDI REHBERINI ONAYLAYAMAZ
    # ============================================

    def test_muhendis_rehber_onaylayamaz(self):

        rehber_id = self.rehber_olustur()

        self.onaya_gonder(rehber_id)

        yanit = self.client.patch(
            f"{self.API}/{rehber_id}/onayla",
            headers=self.baslik(self.muhendis_token)
        )

        self.assertEqual(yanit.status_code, 403)

    # ============================================
    # 16. ADMIN BEKLEYEN REHBERLERI LISTELER
    # ============================================

    def test_admin_bekleyen_rehberleri_listeler(self):

        rehber_id = self.rehber_olustur()

        self.onaya_gonder(rehber_id)

        yanit = self.client.get(
            f"{self.API}?durum=bekliyor",
            headers=self.baslik(self.admin_token)
        )

        self.assertEqual(yanit.status_code, 200)

        self.assertIn(
            rehber_id,
            [
                r["rehber_id"]
                for r in yanit.get_json()["veri"]
            ]
        )

    # ============================================
    # 17. ONAYLANAN REHBER CIFTCIYE GOSTERILIR
    # ============================================

    def test_rehber_onaylama(self):

        rehber_id = self.rehber_olustur()

        self.onaya_gonder(rehber_id)

        self.onayla(rehber_id)

        detay = self.rehber_getir(
            rehber_id,
            self.ciftci_token
        )

        self.assertEqual(detay.status_code, 200)

        veri = detay.get_json()["veri"]

        self.assertEqual(veri["onay_durumu"], "onaylandi")

        self.assertEqual(
            veri["onaylayan_id"],
            self.admin_id
        )

        self.assertIsNotNone(veri["onay_tarihi"])

        liste = self.client.get(
            self.API,
            headers=self.baslik(self.ciftci_token)
        )

        self.assertIn(
            rehber_id,
            [
                r["rehber_id"]
                for r in liste.get_json()["veri"]
            ]
        )

    # ============================================
    # 18. RET NEDENI ZORUNLUDUR
    # ============================================

    def test_ret_nedeni_zorunlu(self):

        rehber_id = self.rehber_olustur()

        self.onaya_gonder(rehber_id)

        for neden in ("", "   ", None):

            with self.subTest(neden=neden):

                yanit = self.client.patch(
                    f"{self.API}/{rehber_id}/reddet",
                    headers=self.baslik(self.admin_token),
                    json={"red_nedeni": neden}
                )

                self.assertEqual(yanit.status_code, 400)

    # ============================================
    # 19. REDDETME VE TEKRAR ONAYA GONDERME
    # ============================================

    def test_rehber_reddetme(self):

        rehber_id = self.rehber_olustur()

        self.onaya_gonder(rehber_id)

        yanit = self.client.patch(
            f"{self.API}/{rehber_id}/reddet",
            headers=self.baslik(self.admin_token),
            json={
                "red_nedeni": "Kaynaklar yetersiz."
            }
        )

        self.assertEqual(yanit.status_code, 200)

        detay = self.rehber_getir(
            rehber_id,
            self.muhendis_token
        ).get_json()["veri"]

        self.assertEqual(
            detay["onay_durumu"],
            "reddedildi"
        )

        self.assertEqual(
            detay["red_nedeni"],
            "Kaynaklar yetersiz."
        )

        ciftci_detay = self.rehber_getir(
            rehber_id,
            self.ciftci_token
        )

        self.assertEqual(ciftci_detay.status_code, 404)

        self.rehber_verisi["kaynaklar"] = (
            "Guncellenmis test kaynagi."
        )

        guncelle = self.client.put(
            f"{self.API}/{rehber_id}",
            headers=self.baslik(self.muhendis_token),
            json=self.rehber_verisi
        )

        self.assertEqual(guncelle.status_code, 200)

        self.onaya_gonder(rehber_id)

        self.onayla(rehber_id)

    # ============================================
    # 20. ONAYLANAN REHBER YENIDEN TASLAGA DONER
    # ============================================

    def test_onayli_rehber_guncelleme(self):

        rehber_id = self.rehber_olustur()

        self.onaya_gonder(rehber_id)

        self.onayla(rehber_id)

        self.rehber_verisi["baslik"] = "Guncel Rehber"

        yanit = self.client.put(
            f"{self.API}/{rehber_id}",
            headers=self.baslik(self.muhendis_token),
            json=self.rehber_verisi
        )

        self.assertEqual(yanit.status_code, 200)

        detay = self.rehber_getir(
            rehber_id,
            self.muhendis_token
        ).get_json()["veri"]

        self.assertEqual(detay["onay_durumu"], "taslak")
        self.assertIsNone(detay["onaylayan_id"])
        self.assertIsNone(detay["onay_tarihi"])

        ciftci_detay = self.rehber_getir(
            rehber_id,
            self.ciftci_token
        )

        self.assertEqual(ciftci_detay.status_code, 404)

    # ============================================
    # 21. GECERSIZ ONAY GECISLERI
    # ============================================

    def test_gecersiz_onay_gecisleri(self):

        rehber_id = self.rehber_olustur()

        adres = f"{self.API}/{rehber_id}/onayla"

        yanit = self.client.patch(
            adres,
            headers=self.baslik(self.admin_token)
        )

        self.assertEqual(yanit.status_code, 409)

        self.onaya_gonder(rehber_id)
        self.onayla(rehber_id)

        tekrar = self.client.patch(
            adres,
            headers=self.baslik(self.admin_token)
        )

        self.assertEqual(tekrar.status_code, 409)

        sil = self.client.delete(
            f"{self.API}/{rehber_id}",
            headers=self.baslik(self.muhendis_token)
        )

        self.assertEqual(sil.status_code, 409)

    # ============================================
    # 22. YETKISIZ LISTELEME KAPSAMI
    # ============================================

    def test_yetkisiz_listeleme(self):

        yanit = self.client.get(
            f"{self.API}?kapsam=tum",
            headers=self.baslik(self.ciftci_token)
        )

        self.assertEqual(yanit.status_code, 403)

    # ============================================
    # 23. REHBER ARAMA
    # ============================================

    def test_rehber_arama(self):

        self.rehber_verisi["baslik"] = (
            f"Ozel Rehber {uuid4().hex}"
        )

        rehber_id = self.rehber_olustur()

        yanit = self.client.get(
            self.API,
            query_string={
                "arama": self.rehber_verisi["baslik"]
            },
            headers=self.baslik(self.muhendis_token)
        )

        self.assertEqual(yanit.status_code, 200)

        rehberler = yanit.get_json()["veri"]

        self.assertEqual(len(rehberler), 1)

        self.assertEqual(
            rehberler[0]["rehber_id"],
            rehber_id
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)