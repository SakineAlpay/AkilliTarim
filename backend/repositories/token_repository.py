from datetime import datetime, timezone

from database.baglanti import baglanti_olustur


class TokenRepository:

    def token_iptal_et(
        self,
        kullanici_id,
        jti,
        exp,
        neden="cikis"
    ):

        sona_erme_tarihi = datetime.fromtimestamp(
            exp,
            tz=timezone.utc
        )

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    INSERT INTO iptal_edilen_tokenlar (
                        kullanici_id,
                        jti,
                        iptal_nedeni,
                        sona_erme_tarihi
                    )
                    VALUES (%s, %s, %s, %s)
                    ON CONFLICT (jti) DO NOTHING;
                """, (
                    kullanici_id,
                    jti,
                    neden,
                    sona_erme_tarihi
                ))

            baglanti.commit()

        except Exception:

            baglanti.rollback()
            raise

        finally:
            baglanti.close()

    def token_iptal_edilmis_mi(self, jti):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    SELECT EXISTS (
                        SELECT 1
                        FROM iptal_edilen_tokenlar
                        WHERE jti = %s
                    );
                """, (jti,))

                return imlec.fetchone()[0]

        finally:
            baglanti.close()

    def suresi_dolan_tokenlari_temizle(self):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    DELETE FROM iptal_edilen_tokenlar
                    WHERE sona_erme_tarihi <= CURRENT_TIMESTAMP;
                """)

                silinen_kayit_sayisi = imlec.rowcount

            baglanti.commit()

            return silinen_kayit_sayisi

        except Exception:

            baglanti.rollback()
            raise

        finally:
            baglanti.close()