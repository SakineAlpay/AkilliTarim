from contextlib import closing, contextmanager
from datetime import datetime

from psycopg2.extras import RealDictCursor

from database.baglanti import baglanti_olustur


class RehberHatasi(Exception):

    def __init__(self, mesaj, hata_kodu, durum_kodu):
        super().__init__(mesaj)

        self.mesaj = mesaj
        self.hata_kodu = hata_kodu
        self.durum_kodu = durum_kodu


class RehberRepository:

    ALANLAR = (
        "mahsul_id",
        "baslik",
        "ekim_bilgisi",
        "hasat_bilgisi",
        "sulama_bilgisi",
        "toprak_gereksinimi",
        "gubreleme_bilgisi",
        "hastalik_ve_zararlilar",
        "genel_aciklama",
        "kaynaklar"
    )

    TEMEL_SORGU = """
        SELECT
            r.*,
            m.mahsul_adi,
            m.mahsul_kodu,
            m.gorsel_yolu,
            CONCAT(k.ad, ' ', k.soyad) AS muhendis_adi
        FROM mahsul_rehberleri r
        JOIN mahsuller m
            ON m.mahsul_id = r.mahsul_id
        JOIN kullanicilar k
            ON k.kullanici_id = r.muhendis_id
    """

    @contextmanager
    def imlec_olustur(self):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti:

                with baglanti.cursor(
                    cursor_factory=RealDictCursor
                ) as imlec:

                    yield imlec

    @staticmethod
    def kaydi_duzenle(kayit):

        if kayit is None:
            return None

        return {
            anahtar: (
                deger.isoformat()
                if isinstance(deger, datetime)
                else deger
            )
            for anahtar, deger in kayit.items()
        }

    # ============================================
    # MAHSULLERI LISTELE
    # ============================================

    def mahsulleri_listele(self):

        with self.imlec_olustur() as imlec:

            imlec.execute("""
                SELECT
                    mahsul_id,
                    mahsul_adi,
                    mahsul_kodu,
                    gorsel_yolu
                FROM mahsuller
                WHERE aktif = TRUE
                ORDER BY mahsul_adi;
            """)

            return [
                dict(kayit)
                for kayit in imlec.fetchall()
            ]

    # ============================================
    # MAHSUL KONTROLU
    # ============================================

    def mahsulu_kontrol_et(self, imlec, mahsul_id):

        imlec.execute("""
            SELECT mahsul_id
            FROM mahsuller
            WHERE mahsul_id = %s
              AND aktif = TRUE
            FOR SHARE;
        """, (mahsul_id,))

        if imlec.fetchone() is None:

            raise RehberHatasi(
                "Gecerli bir mahsul seciniz.",
                "GECERSIZ_MAHSUL",
                400
            )

    # ============================================
    # REHBER LISTELEME
    # ============================================

    def rehberleri_listele(
        self,
        kullanici_id,
        kapsam,
        durum=None,
        arama=None
    ):

        kosullar = []
        parametreler = []

        if kapsam == "yayinda":

            kosullar.append(
                "r.onay_durumu = 'onaylandi'"
            )

            kosullar.append("m.aktif = TRUE")

        elif kapsam == "kendi":

            kosullar.append("r.muhendis_id = %s")
            parametreler.append(kullanici_id)

        elif kapsam != "tum":

            raise RehberHatasi(
                "Gecersiz listeleme kapsami.",
                "GECERSIZ_VERI",
                400
            )

        if durum is not None:

            kosullar.append("r.onay_durumu = %s")
            parametreler.append(durum)

        if arama:

            kosullar.append("""
                (
                    r.baslik ILIKE %s
                    OR m.mahsul_adi ILIKE %s
                )
            """)

            parametreler.extend([
                f"%{arama}%",
                f"%{arama}%"
            ])

        sorgu = self.TEMEL_SORGU

        if kosullar:
            sorgu += " WHERE " + " AND ".join(kosullar)

        sorgu += """
            ORDER BY
                r.guncelleme_tarihi DESC,
                r.rehber_id DESC;
        """

        with self.imlec_olustur() as imlec:

            imlec.execute(sorgu, parametreler)

            return [
                self.kaydi_duzenle(kayit)
                for kayit in imlec.fetchall()
            ]

    # ============================================
    # REHBER DETAYI
    # ============================================

    def rehber_getir(
        self,
        rehber_id,
        kullanici_id,
        rol
    ):

        sorgu = self.TEMEL_SORGU + """
            WHERE r.rehber_id = %s
        """

        parametreler = [rehber_id]

        if rol == "CIFTCI":

            sorgu += """
                AND r.onay_durumu = 'onaylandi'
                AND m.aktif = TRUE
            """

        elif rol == "MUHENDIS":

            sorgu += """
                AND (
                    r.muhendis_id = %s
                    OR (
                        r.onay_durumu = 'onaylandi'
                        AND m.aktif = TRUE
                    )
                )
            """

            parametreler.append(kullanici_id)

        elif rol != "ADMIN":

            raise RehberHatasi(
                "Bu islem icin yetkiniz bulunmuyor.",
                "YETKISIZ_ISLEM",
                403
            )

        with self.imlec_olustur() as imlec:

            imlec.execute(sorgu, parametreler)

            return self.kaydi_duzenle(
                imlec.fetchone()
            )

    # ============================================
    # REHBER OLUSTURMA
    # ============================================

    def rehber_olustur(self, muhendis_id, veri):

        with self.imlec_olustur() as imlec:

            self.mahsulu_kontrol_et(
                imlec,
                veri["mahsul_id"]
            )

            imlec.execute("""
                INSERT INTO mahsul_rehberleri (
                    muhendis_id,
                    mahsul_id,
                    baslik,
                    ekim_bilgisi,
                    hasat_bilgisi,
                    sulama_bilgisi,
                    toprak_gereksinimi,
                    gubreleme_bilgisi,
                    hastalik_ve_zararlilar,
                    genel_aciklama,
                    kaynaklar,
                    onay_durumu
                )
                VALUES (
                    %s, %s, %s, %s, %s, %s,
                    %s, %s, %s, %s, %s, 'taslak'
                )
                RETURNING rehber_id;
            """, (
                muhendis_id,
                *[veri[alan] for alan in self.ALANLAR]
            ))

            return imlec.fetchone()["rehber_id"]

    # ============================================
    # ISLEM ONCESI REHBERI KILITLE
    # ============================================

    def rehberi_kilitle(
        self,
        imlec,
        rehber_id,
        muhendis_id=None
    ):

        sorgu = """
            SELECT
                rehber_id,
                mahsul_id,
                muhendis_id,
                onay_durumu
            FROM mahsul_rehberleri
            WHERE rehber_id = %s
        """

        parametreler = [rehber_id]

        if muhendis_id is not None:

            sorgu += " AND muhendis_id = %s"
            parametreler.append(muhendis_id)

        sorgu += " FOR UPDATE;"

        imlec.execute(sorgu, parametreler)

        rehber = imlec.fetchone()

        if rehber is None:

            raise RehberHatasi(
                "Rehber bulunamadi.",
                "REHBER_BULUNAMADI",
                404
            )

        return rehber

    @staticmethod
    def durumu_kontrol_et(rehber, izinli_durumlar):

        if rehber["onay_durumu"] not in izinli_durumlar:

            raise RehberHatasi(
                "Rehber mevcut durumunda bu isleme uygun degil.",
                "GECERSIZ_REHBER_DURUMU",
                409
            )

    # ============================================
    # REHBER GUNCELLEME
    # ============================================

    def rehber_guncelle(
        self,
        rehber_id,
        muhendis_id,
        veri
    ):

        with self.imlec_olustur() as imlec:

            rehber = self.rehberi_kilitle(
                imlec,
                rehber_id,
                muhendis_id
            )

            self.durumu_kontrol_et(
                rehber,
                ("taslak", "reddedildi", "onaylandi")
            )

            self.mahsulu_kontrol_et(
                imlec,
                veri["mahsul_id"]
            )

            imlec.execute("""
                UPDATE mahsul_rehberleri
                SET
                    mahsul_id = %s,
                    baslik = %s,
                    ekim_bilgisi = %s,
                    hasat_bilgisi = %s,
                    sulama_bilgisi = %s,
                    toprak_gereksinimi = %s,
                    gubreleme_bilgisi = %s,
                    hastalik_ve_zararlilar = %s,
                    genel_aciklama = %s,
                    kaynaklar = %s,
                    onay_durumu = 'taslak',
                    onaylayan_id = NULL,
                    onay_tarihi = NULL,
                    red_nedeni = NULL,
                    guncelleme_tarihi = CURRENT_TIMESTAMP
                WHERE rehber_id = %s;
            """, (
                *[veri[alan] for alan in self.ALANLAR],
                rehber_id
            ))

    # ============================================
    # REHBER SILME
    # ============================================

    def rehber_sil(self, rehber_id, muhendis_id):

        with self.imlec_olustur() as imlec:

            rehber = self.rehberi_kilitle(
                imlec,
                rehber_id,
                muhendis_id
            )

            self.durumu_kontrol_et(
                rehber,
                ("taslak", "reddedildi")
            )

            imlec.execute("""
                DELETE FROM mahsul_rehberleri
                WHERE rehber_id = %s;
            """, (rehber_id,))

    # ============================================
    # ONAYA GONDERME
    # ============================================

    def onaya_gonder(self, rehber_id, muhendis_id):

        with self.imlec_olustur() as imlec:

            rehber = self.rehberi_kilitle(
                imlec,
                rehber_id,
                muhendis_id
            )

            self.durumu_kontrol_et(
                rehber,
                ("taslak", "reddedildi")
            )

            self.mahsulu_kontrol_et(
                imlec,
                rehber["mahsul_id"]
            )

            imlec.execute("""
                UPDATE mahsul_rehberleri
                SET
                    onay_durumu = 'bekliyor',
                    onaylayan_id = NULL,
                    onay_tarihi = NULL,
                    red_nedeni = NULL,
                    guncelleme_tarihi = CURRENT_TIMESTAMP
                WHERE rehber_id = %s;
            """, (rehber_id,))

    # ============================================
    # ADMIN ONAY / RET ISLEMI
    # ============================================

    def rehberi_degerlendir(
        self,
        rehber_id,
        admin_id,
        durum,
        red_nedeni=None
    ):

        with self.imlec_olustur() as imlec:

            rehber = self.rehberi_kilitle(
                imlec,
                rehber_id
            )

            self.durumu_kontrol_et(
                rehber,
                ("bekliyor",)
            )

            if durum == "onaylandi":

                self.mahsulu_kontrol_et(
                    imlec,
                    rehber["mahsul_id"]
                )

            imlec.execute("""
                UPDATE mahsul_rehberleri
                SET
                    onay_durumu = %s,
                    onaylayan_id = %s,
                    onay_tarihi = CURRENT_TIMESTAMP,
                    red_nedeni = %s,
                    guncelleme_tarihi = CURRENT_TIMESTAMP
                WHERE rehber_id = %s;
            """, (
                durum,
                admin_id,
                red_nedeni,
                rehber_id
            ))