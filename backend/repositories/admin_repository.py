from psycopg2.extras import RealDictCursor

from database.baglanti import baglanti_olustur


class AdminRepository:

    # ============================================
    # MUHENDIS BASVURULARINI LISTELEME
    # ============================================

    def muhendis_basvurularini_getir(self, onay_durumu=None):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                sorgu = """
                    SELECT
                        k.kullanici_id,
                        k.ad,
                        k.soyad,
                        k.eposta,
                        k.telefon,
                        k.aktif,
                        k.olusturma_tarihi,
                        m.uzmanlik_alani,
                        m.diploma_numarasi,
                        m.onay_durumu,
                        m.onay_tarihi,
                        m.onaylayan_id,
                        m.red_nedeni
                    FROM ziraat_muhendisleri m
                    INNER JOIN kullanicilar k
                        ON m.kullanici_id = k.kullanici_id
                """

                parametreler = []

                if onay_durumu is not None:
                    sorgu += " WHERE m.onay_durumu = %s"
                    parametreler.append(onay_durumu)

                sorgu += """
                    ORDER BY k.olusturma_tarihi DESC;
                """

                imlec.execute(sorgu, parametreler)

                return [
                    dict(kayit)
                    for kayit in imlec.fetchall()
                ]

        finally:
            baglanti.close()

    # ============================================
    # MUHENDIS BASVURUSUNU ONAYLAMA
    # ============================================

    def muhendis_onayla(self, muhendis_id, admin_id):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    UPDATE ziraat_muhendisleri
                    SET
                        onay_durumu = 'onaylandi',
                        onaylayan_id = %s,
                        onay_tarihi = CURRENT_TIMESTAMP,
                        red_nedeni = NULL
                    WHERE kullanici_id = %s
                        AND onay_durumu = 'bekliyor'
                    RETURNING kullanici_id;
                """, (
                    admin_id,
                    muhendis_id
                ))

                kayit = imlec.fetchone()

            baglanti.commit()

            return kayit is not None

        except Exception:

            baglanti.rollback()
            raise

        finally:
            baglanti.close()

    # ============================================
    # MUHENDIS BASVURUSUNU REDDETME
    # ============================================

    def muhendis_reddet(
        self,
        muhendis_id,
        admin_id,
        red_nedeni
    ):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    UPDATE ziraat_muhendisleri
                    SET
                        onay_durumu = 'reddedildi',
                        onaylayan_id = %s,
                        onay_tarihi = CURRENT_TIMESTAMP,
                        red_nedeni = %s
                    WHERE kullanici_id = %s
                        AND onay_durumu = 'bekliyor'
                    RETURNING kullanici_id;
                """, (
                    admin_id,
                    red_nedeni.strip(),
                    muhendis_id
                ))

                kayit = imlec.fetchone()

            baglanti.commit()

            return kayit is not None

        except Exception:

            baglanti.rollback()
            raise

        finally:
            baglanti.close()

    # ============================================
    # KULLANICILARI LISTELEME
    # ============================================

    def kullanicilari_getir(
        self,
        rol=None,
        aktif=None,
        arama=None
    ):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                sorgu = """
                    SELECT
                        k.kullanici_id,
                        k.ad,
                        k.soyad,
                        k.eposta,
                        k.telefon,
                        k.aktif,
                        k.olusturma_tarihi,
                        r.rol_kodu AS rol,
                        c.il,
                        c.ilce,
                        m.onay_durumu
                    FROM kullanicilar k
                    INNER JOIN roller r
                        ON k.rol_id = r.rol_id
                    LEFT JOIN ciftciler c
                        ON k.kullanici_id = c.kullanici_id
                    LEFT JOIN ziraat_muhendisleri m
                        ON k.kullanici_id = m.kullanici_id
                    WHERE r.rol_kodu <> 'ADMIN'
                """

                parametreler = []

                if rol is not None:

                    sorgu += " AND r.rol_kodu = %s"
                    parametreler.append(rol)

                if aktif is not None:

                    sorgu += " AND k.aktif = %s"
                    parametreler.append(aktif)

                if arama:

                    sorgu += """
                        AND (
                            CONCAT(k.ad, ' ', k.soyad) ILIKE %s
                            OR k.eposta ILIKE %s
                            OR k.telefon ILIKE %s
                        )
                    """

                    arama_metni = f"%{arama.strip()}%"

                    parametreler.extend([
                        arama_metni,
                        arama_metni,
                        arama_metni
                    ])

                sorgu += """
                    ORDER BY k.olusturma_tarihi DESC;
                """

                imlec.execute(sorgu, parametreler)

                return [
                    dict(kayit)
                    for kayit in imlec.fetchall()
                ]

        finally:
            baglanti.close()

    # ============================================
    # KULLANICI HESABINI AKTIF/PASIF YAPMA
    # ============================================

    def kullanici_durumunu_guncelle(
        self,
        kullanici_id,
        aktif
    ):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    UPDATE kullanicilar k
                    SET
                        aktif = %s,

                        token_surumu = CASE
                            WHEN k.aktif = TRUE
                                AND %s = FALSE
                            THEN k.token_surumu + 1
                            ELSE k.token_surumu
                        END,

                        guncelleme_tarihi =
                            CURRENT_TIMESTAMP

                    FROM roller r

                    WHERE k.rol_id = r.rol_id
                        AND k.kullanici_id = %s
                        AND r.rol_kodu <> 'ADMIN'

                    RETURNING k.kullanici_id;
                """, (
                    aktif,
                    aktif,
                    kullanici_id
                ))

                kayit = imlec.fetchone()

            baglanti.commit()

            return kayit is not None

        except Exception:

            baglanti.rollback()
            raise

        finally:
            baglanti.close()

    # ============================================
    # SISTEM ISTATISTIKLERI
    # ============================================

    def istatistikleri_getir(self):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute("""
                    SELECT

                        (
                            SELECT COUNT(*)
                            FROM kullanicilar
                        ) AS toplam_kullanici,

                        (
                            SELECT COUNT(*)
                            FROM kullanicilar
                            WHERE aktif = TRUE
                        ) AS aktif_kullanici,

                        (
                            SELECT COUNT(*)
                            FROM kullanicilar
                            WHERE aktif = FALSE
                        ) AS pasif_kullanici,

                        (
                            SELECT COUNT(*)
                            FROM ciftciler
                        ) AS toplam_ciftci,

                        (
                            SELECT COUNT(*)
                            FROM ziraat_muhendisleri
                        ) AS toplam_muhendis,

                        (
                            SELECT COUNT(*)
                            FROM ziraat_muhendisleri
                            WHERE onay_durumu = 'bekliyor'
                        ) AS bekleyen_basvuru,

                        (
                            SELECT COUNT(*)
                            FROM ziraat_muhendisleri
                            WHERE onay_durumu = 'onaylandi'
                        ) AS onaylanan_muhendis,

                        (
                            SELECT COUNT(*)
                            FROM ziraat_muhendisleri
                            WHERE onay_durumu = 'reddedildi'
                        ) AS reddedilen_basvuru,

                        (
                            SELECT COUNT(*)
                            FROM tarlalar
                        ) AS toplam_tarla,

                        (
                            SELECT COUNT(*)
                            FROM toprak_analizleri
                        ) AS toplam_analiz,

                        (
                            SELECT COUNT(*)
                            FROM mahsuller
                        ) AS toplam_mahsul,

                        (
                            SELECT COUNT(*)
                            FROM danismanlik_talepleri
                        ) AS toplam_danismanlik;
                """)

                return dict(imlec.fetchone())

        finally:
            baglanti.close()