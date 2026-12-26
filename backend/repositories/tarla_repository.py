from contextlib import closing

from psycopg2.extras import RealDictCursor

from database.baglanti import baglanti_olustur


class GecersizMahsulHatasi(Exception):
    pass


class TarlaRepository:

    TUM_ALANLAR = """
        SELECT
            t.tarla_id,
            t.kullanici_id,
            t.mahsul_id,
            m.mahsul_adi,
            m.mahsul_kodu,
            t.tarla_adi,
            t.il,
            t.ilce,
            t.alan_dekar::double precision AS alan_dekar,
            t.aciklama,
            t.aktif,
            t.olusturma_tarihi,
            t.guncelleme_tarihi
        FROM tarlalar t
        LEFT JOIN mahsuller m
            ON t.mahsul_id = m.mahsul_id
    """

    @staticmethod
    def kaydi_duzenle(kayit):

        if kayit is None:
            return None

        sonuc = dict(kayit)

        for alan in (
            "olusturma_tarihi",
            "guncelleme_tarihi"
        ):
            if sonuc.get(alan) is not None:
                sonuc[alan] = sonuc[alan].isoformat()

        return sonuc

    # ============================================
    # TARLA LISTELEME
    # ============================================

    def tarlalari_getir(self, kullanici_id):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute(
                    self.TUM_ALANLAR + """
                    WHERE t.kullanici_id = %s
                    AND t.aktif = TRUE
                    ORDER BY t.olusturma_tarihi DESC,
                             t.tarla_id DESC;
                    """,
                    (kullanici_id,)
                )

                return [
                    self.kaydi_duzenle(kayit)
                    for kayit in imlec.fetchall()
                ]

    # ============================================
    # TARLA DETAYI
    # ============================================

    def tarla_getir(self, tarla_id, kullanici_id):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute(
                    self.TUM_ALANLAR + """
                    WHERE t.tarla_id = %s
                    AND t.kullanici_id = %s
                    AND t.aktif = TRUE;
                    """,
                    (tarla_id, kullanici_id)
                )

                return self.kaydi_duzenle(
                    imlec.fetchone()
                )

    # ============================================
    # MAHSUL KONTROLU
    # ============================================

    @staticmethod
    def mahsulu_dogrula(imlec, mahsul_id):

        if mahsul_id is None:
            return

        imlec.execute("""
            SELECT mahsul_id
            FROM mahsuller
            WHERE mahsul_id = %s
            AND aktif = TRUE
            FOR SHARE;
        """, (mahsul_id,))

        if imlec.fetchone() is None:
            raise GecersizMahsulHatasi()

    # ============================================
    # TARLA EKLEME
    # ============================================

    def tarla_ekle(self, kullanici_id, veri):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti:

                with baglanti.cursor() as imlec:

                    self.mahsulu_dogrula(
                        imlec,
                        veri["mahsul_id"]
                    )

                    imlec.execute("""
                        INSERT INTO tarlalar (
                            kullanici_id,
                            mahsul_id,
                            tarla_adi,
                            il,
                            ilce,
                            alan_dekar,
                            aciklama
                        )
                        VALUES (
                            %s, %s, %s, %s, %s, %s, %s
                        )
                        RETURNING tarla_id;
                    """, (
                        kullanici_id,
                        veri["mahsul_id"],
                        veri["tarla_adi"],
                        veri["il"],
                        veri["ilce"],
                        veri["alan_dekar"],
                        veri["aciklama"]
                    ))

                    return imlec.fetchone()[0]

    # ============================================
    # TARLA GUNCELLEME
    # ============================================

    def tarla_guncelle(
        self,
        tarla_id,
        kullanici_id,
        veri
    ):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti:

                with baglanti.cursor() as imlec:

                    # Tarla sahipligini kontrol et.
                    imlec.execute("""
                        SELECT tarla_id
                        FROM tarlalar
                        WHERE tarla_id = %s
                        AND kullanici_id = %s
                        AND aktif = TRUE
                        FOR UPDATE;
                    """, (
                        tarla_id,
                        kullanici_id
                    ))

                    if imlec.fetchone() is None:
                        return False

                    self.mahsulu_dogrula(
                        imlec,
                        veri["mahsul_id"]
                    )

                    imlec.execute("""
                        UPDATE tarlalar
                        SET
                            mahsul_id = %s,
                            tarla_adi = %s,
                            il = %s,
                            ilce = %s,
                            alan_dekar = %s,
                            aciklama = %s,
                            guncelleme_tarihi =
                                CURRENT_TIMESTAMP
                        WHERE tarla_id = %s
                        AND kullanici_id = %s
                        AND aktif = TRUE;
                    """, (
                        veri["mahsul_id"],
                        veri["tarla_adi"],
                        veri["il"],
                        veri["ilce"],
                        veri["alan_dekar"],
                        veri["aciklama"],
                        tarla_id,
                        kullanici_id
                    ))

                    return imlec.rowcount == 1

    # ============================================
    # MANTIKSAL SILME
    # ============================================

    def tarla_sil(self, tarla_id, kullanici_id):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti:

                with baglanti.cursor() as imlec:

                    imlec.execute("""
                        UPDATE tarlalar
                        SET
                            aktif = FALSE,
                            guncelleme_tarihi =
                                CURRENT_TIMESTAMP
                        WHERE tarla_id = %s
                        AND kullanici_id = %s
                        AND aktif = TRUE;
                    """, (
                        tarla_id,
                        kullanici_id
                    ))

                    return imlec.rowcount == 1

    # ============================================
    # MAHSUL LISTESI
    # ============================================

    def mahsulleri_getir(self):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute("""
                    SELECT
                        mahsul_id,
                        mahsul_adi,
                        mahsul_kodu
                    FROM mahsuller
                    WHERE aktif = TRUE
                    ORDER BY mahsul_adi;
                """)

                return [
                    dict(kayit)
                    for kayit in imlec.fetchall()
                ]