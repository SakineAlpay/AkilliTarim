from contextlib import closing

from psycopg2.extras import RealDictCursor

from database.baglanti import baglanti_olustur


class TarlaBulunamadiHatasi(Exception):
    pass


class AnalizRepository:

    # ============================================
    # TARLA SAHIPLIK KONTROLU
    # ============================================

    @staticmethod
    def tarla_kontrol_et(
        imlec,
        kullanici_id,
        tarla_id
    ):

        if tarla_id is None:
            return

        imlec.execute("""
            SELECT tarla_id
            FROM tarlalar
            WHERE tarla_id = %s
            AND kullanici_id = %s
            AND aktif = TRUE
            FOR SHARE;
        """, (
            tarla_id,
            kullanici_id
        ))

        if imlec.fetchone() is None:
            raise TarlaBulunamadiHatasi()

    # ============================================
    # MAHSUL ID BUL
    # ============================================

    @staticmethod
    def mahsul_id_getir(imlec, mahsul_kodu):

        imlec.execute("""
            SELECT mahsul_id
            FROM mahsuller
            WHERE mahsul_kodu = %s;
        """, (mahsul_kodu,))

        mahsul = imlec.fetchone()

        if mahsul is None:

            raise RuntimeError(
                f"Model mahsulü veritabanında bulunamadı: "
                f"{mahsul_kodu}"
            )

        return mahsul[0]

    # ============================================
    # ONERILERI KAYDET
    # ============================================

    def onerileri_kaydet(
        self,
        imlec,
        analiz_id,
        oneriler
    ):

        kaydedilen_mahsuller = set()
        sira = 1

        for oneri in oneriler:

            mahsul_id = self.mahsul_id_getir(
                imlec,
                oneri["mahsul"]
            )

            if mahsul_id in kaydedilen_mahsuller:
                continue

            imlec.execute("""
                INSERT INTO mahsul_onerileri (
                    analiz_id,
                    mahsul_id,
                    skor,
                    sira
                )
                VALUES (%s, %s, %s, %s);
            """, (
                analiz_id,
                mahsul_id,
                oneri["skor"],
                sira
            ))

            kaydedilen_mahsuller.add(mahsul_id)

            sira += 1

    # ============================================
    # ANALIZ VE SONUCLARI KAYDET
    # ============================================

    def analiz_kaydet(
        self,
        kullanici_id,
        tarla_id,
        analiz_turu,
        sonuc
    ):

        veriler = sonuc["girilen_veriler"]

        with closing(baglanti_olustur()) as baglanti:

            # Başarısızlık halinde tüm işlem geri alınır.
            with baglanti:

                with baglanti.cursor() as imlec:

                    self.tarla_kontrol_et(
                        imlec,
                        kullanici_id,
                        tarla_id
                    )

                    imlec.execute("""
                        INSERT INTO toprak_analizleri (
                            kullanici_id,
                            tarla_id,
                            azot,
                            fosfor,
                            potasyum,
                            sicaklik,
                            nem,
                            ph,
                            yagis,
                            algoritma,
                            analiz_turu
                        )
                        VALUES (
                            %s, %s, %s, %s, %s,
                            %s, %s, %s, %s, %s, %s
                        )
                        RETURNING analiz_id;
                    """, (
                        kullanici_id,
                        tarla_id,
                        veriler["N"],
                        veriler["P"],
                        veriler["K"],
                        veriler["temperature"],
                        veriler["humidity"],
                        veriler["ph"],
                        veriler["rainfall"],
                        sonuc["algoritma"],
                        analiz_turu
                    ))

                    analiz_id = imlec.fetchone()[0]

                    if analiz_turu == "toprak_analizi":

                        self.onerileri_kaydet(
                            imlec,
                            analiz_id,
                            sonuc["oneriler"]
                        )

                    elif analiz_turu == "mahsul_kontrolu":

                        secilen_mahsul_id = (
                            self.mahsul_id_getir(
                                imlec,
                                sonuc["secilen_mahsul"]
                            )
                        )

                        imlec.execute("""
                            INSERT INTO mahsul_degerlendirmeleri (
                                analiz_id,
                                secilen_mahsul_id,
                                model_skoru,
                                durum,
                                uyari,
                                mesaj
                            )
                            VALUES (
                                %s, %s, %s, %s, %s, %s
                            );
                        """, (
                            analiz_id,
                            secilen_mahsul_id,
                            sonuc["secilen_mahsul_skoru"],
                            sonuc["durum"],
                            sonuc["uyari"],
                            sonuc["mesaj"]
                        ))

                        oneriler = [
                            sonuc["en_iyi_mahsul"],
                            *sonuc["alternatifler"]
                        ]

                        self.onerileri_kaydet(
                            imlec,
                            analiz_id,
                            oneriler
                        )

                    else:

                        raise ValueError(
                            "Geçersiz analiz türü."
                        )

        return analiz_id

    # ============================================
    # ANALIZ GECMISINI GETIR
    # ============================================

    def analizleri_getir(
        self,
        kullanici_id,
        tarla_id=None
    ):

        sorgu = """
            SELECT
                a.analiz_id,
                a.tarla_id,
                t.tarla_adi,
                a.analiz_turu,
                a.algoritma,
                a.analiz_tarihi,
                m.mahsul_adi AS onerilen_mahsul,
                o.skor::double precision AS oneri_skoru,
                sm.mahsul_adi AS secilen_mahsul,
                d.model_skoru::double precision
                    AS secilen_mahsul_skoru,
                d.durum,
                d.uyari
            FROM toprak_analizleri a

            LEFT JOIN tarlalar t
                ON a.tarla_id = t.tarla_id
                AND a.kullanici_id = t.kullanici_id

            LEFT JOIN mahsul_onerileri o
                ON a.analiz_id = o.analiz_id
                AND o.sira = 1

            LEFT JOIN mahsuller m
                ON o.mahsul_id = m.mahsul_id

            LEFT JOIN mahsul_degerlendirmeleri d
                ON a.analiz_id = d.analiz_id

            LEFT JOIN mahsuller sm
                ON d.secilen_mahsul_id = sm.mahsul_id

            WHERE a.kullanici_id = %s
        """

        parametreler = [kullanici_id]

        if tarla_id is not None:

            sorgu += " AND a.tarla_id = %s"

            parametreler.append(tarla_id)

        sorgu += """
            ORDER BY
                a.analiz_tarihi DESC,
                a.analiz_id DESC;
        """

        with closing(baglanti_olustur()) as baglanti:

            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute(
                    sorgu,
                    tuple(parametreler)
                )

                analizler = []

                for kayit in imlec.fetchall():

                    analiz = dict(kayit)

                    analiz["analiz_tarihi"] = (
                        analiz["analiz_tarihi"].isoformat()
                    )

                    analizler.append(analiz)

                return analizler

    # ============================================
    # ANALIZ DETAYINI GETIR
    # ============================================

    def analiz_getir(
        self,
        analiz_id,
        kullanici_id
    ):

        with closing(baglanti_olustur()) as baglanti:

            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute("""
                    SELECT
                        a.analiz_id,
                        a.tarla_id,
                        t.tarla_adi,
                        a.azot,
                        a.fosfor,
                        a.potasyum,
                        a.sicaklik,
                        a.nem,
                        a.ph,
                        a.yagis,
                        a.algoritma,
                        a.analiz_turu,
                        a.analiz_tarihi
                    FROM toprak_analizleri a

                    LEFT JOIN tarlalar t
                        ON a.tarla_id = t.tarla_id
                        AND a.kullanici_id = t.kullanici_id

                    WHERE a.analiz_id = %s
                    AND a.kullanici_id = %s;
                """, (
                    analiz_id,
                    kullanici_id
                ))

                kayit = imlec.fetchone()

                if kayit is None:
                    return None

                analiz = dict(kayit)

                analiz["analiz_tarihi"] = (
                    analiz["analiz_tarihi"].isoformat()
                )

                # Mahsul önerilerini getir.
                imlec.execute("""
                    SELECT
                        m.mahsul_id,
                        m.mahsul_kodu,
                        m.mahsul_adi,
                        o.skor::double precision AS skor,
                        o.sira
                    FROM mahsul_onerileri o

                    INNER JOIN mahsuller m
                        ON o.mahsul_id = m.mahsul_id

                    WHERE o.analiz_id = %s
                    ORDER BY o.sira;
                """, (analiz_id,))

                analiz["oneriler"] = [
                    dict(oneri)
                    for oneri in imlec.fetchall()
                ]

                # Mahsul değerlendirmesini getir.
                imlec.execute("""
                    SELECT
                        m.mahsul_id,
                        m.mahsul_kodu,
                        m.mahsul_adi,
                        d.model_skoru::double precision
                            AS model_skoru,
                        d.durum,
                        d.uyari,
                        d.mesaj
                    FROM mahsul_degerlendirmeleri d

                    INNER JOIN mahsuller m
                        ON d.secilen_mahsul_id = m.mahsul_id

                    WHERE d.analiz_id = %s;
                """, (analiz_id,))

                degerlendirme = imlec.fetchone()

                analiz["degerlendirme"] = (
                    dict(degerlendirme)
                    if degerlendirme is not None
                    else None
                )

                return analiz