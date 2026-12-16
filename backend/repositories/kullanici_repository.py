from psycopg2.extras import RealDictCursor

from database.baglanti import baglanti_olustur


class KullaniciRepository:

    # ============================================
    # E-POSTA ILE KULLANICI BULMA
    # ============================================

    def eposta_ile_bul(self, eposta):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute("""
                    SELECT
                        k.kullanici_id,
                        k.ad,
                        k.soyad,
                        k.eposta,
                        k.telefon,
                        k.sifre_hash,
                        k.aktif,
                        k.bildirim_izni,
                        k.token_surumu,
                        r.rol_kodu AS rol,
                        m.onay_durumu
                    FROM kullanicilar k
                    INNER JOIN roller r
                        ON k.rol_id = r.rol_id
                    LEFT JOIN ziraat_muhendisleri m
                        ON k.kullanici_id = m.kullanici_id
                    WHERE LOWER(k.eposta) = %s;
                """, (eposta.strip().lower(),))

                kayit = imlec.fetchone()

                return dict(kayit) if kayit else None

        finally:
            baglanti.close()

    # ============================================
    # ID ILE KULLANICI BULMA
    # ============================================

    def id_ile_bul(self, kullanici_id):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute("""
                    SELECT
                        k.kullanici_id,
                        k.ad,
                        k.soyad,
                        k.eposta,
                        k.telefon,
                        k.sifre_hash,
                        k.aktif,
                        k.bildirim_izni,
                        k.token_surumu,
                        r.rol_kodu AS rol,
                        m.onay_durumu
                    FROM kullanicilar k
                    INNER JOIN roller r
                        ON k.rol_id = r.rol_id
                    LEFT JOIN ziraat_muhendisleri m
                        ON k.kullanici_id = m.kullanici_id
                    WHERE k.kullanici_id = %s;
                """, (kullanici_id,))

                kayit = imlec.fetchone()

                return dict(kayit) if kayit else None

        finally:
            baglanti.close()

    # ============================================
    # DIPLOMA NUMARASI KONTROLU
    # ============================================

    def diploma_mevcut_mu(self, diploma_numarasi):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    SELECT EXISTS (
                        SELECT 1
                        FROM ziraat_muhendisleri
                        WHERE diploma_numarasi = %s
                    );
                """, (diploma_numarasi.strip(),))

                return imlec.fetchone()[0]

        finally:
            baglanti.close()

    # ============================================
    # KULLANICI OLUSTURMA
    # ============================================

    def kullanici_olustur(self, veri, sifre_hash):

        rol = veri["rol"]

        if rol not in ("CIFTCI", "MUHENDIS"):
            raise ValueError("Gecersiz kayit rolu.")

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    SELECT rol_id
                    FROM roller
                    WHERE rol_kodu = %s;
                """, (rol,))

                rol_kaydi = imlec.fetchone()

                if rol_kaydi is None:
                    raise ValueError(
                        "Kullanici rolu bulunamadi."
                    )

                rol_id = rol_kaydi[0]

                # Ortak kullanici hesabini olustur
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
                    VALUES (%s, %s, %s, %s, %s, %s, TRUE)
                    RETURNING kullanici_id;
                """, (
                    rol_id,
                    veri["ad"].strip(),
                    veri["soyad"].strip(),
                    veri["eposta"].strip().lower(),
                    veri["telefon"].strip(),
                    sifre_hash
                ))

                kullanici_id = imlec.fetchone()[0]

                # Ciftci profili
                if rol == "CIFTCI":

                    imlec.execute("""
                        INSERT INTO ciftciler (
                            kullanici_id,
                            il,
                            ilce
                        )
                        VALUES (%s, %s, %s);
                    """, (
                        kullanici_id,
                        veri["il"].strip(),
                        veri["ilce"].strip()
                    ))

                # Muhendis profili
                elif rol == "MUHENDIS":

                    imlec.execute("""
                        INSERT INTO ziraat_muhendisleri (
                            kullanici_id,
                            uzmanlik_alani,
                            diploma_numarasi,
                            onay_durumu
                        )
                        VALUES (%s, %s, %s, 'bekliyor');
                    """, (
                        kullanici_id,
                        veri["uzmanlik_alani"].strip(),
                        veri["diploma_numarasi"].strip()
                    ))

            baglanti.commit()

            sonuc = {
                "kullanici_id": kullanici_id,
                "rol": rol,
                "aktif": True
            }

            if rol == "MUHENDIS":
                sonuc["onay_durumu"] = "bekliyor"

            return sonuc

        except Exception:

            baglanti.rollback()
            raise

        finally:
            baglanti.close()

    # ============================================
    # PROFIL BILGILERINI GETIRME
    # ============================================

    def profil_getir(self, kullanici_id):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor(
                cursor_factory=RealDictCursor
            ) as imlec:

                imlec.execute("""
                    SELECT
                        k.kullanici_id,
                        k.ad,
                        k.soyad,
                        k.eposta,
                        k.telefon,
                        k.aktif,
                        k.bildirim_izni,
                        r.rol_kodu AS rol,
                        c.il,
                        c.ilce,
                        m.uzmanlik_alani,
                        m.diploma_numarasi,
                        m.onay_durumu
                    FROM kullanicilar k
                    INNER JOIN roller r
                        ON k.rol_id = r.rol_id
                    LEFT JOIN ciftciler c
                        ON k.kullanici_id = c.kullanici_id
                    LEFT JOIN ziraat_muhendisleri m
                        ON k.kullanici_id = m.kullanici_id
                    WHERE k.kullanici_id = %s;
                """, (kullanici_id,))

                kayit = imlec.fetchone()

                if kayit is None:
                    return None

                profil = dict(kayit)

                rol_bilgileri = {}

                if profil["rol"] == "CIFTCI":

                    rol_bilgileri = {
                        "il": profil["il"],
                        "ilce": profil["ilce"]
                    }

                elif profil["rol"] == "MUHENDIS":

                    rol_bilgileri = {
                        "uzmanlik_alani": profil["uzmanlik_alani"],
                        "diploma_numarasi": profil["diploma_numarasi"],
                        "onay_durumu": profil["onay_durumu"]
                    }

                return {
                    "kullanici_id": profil["kullanici_id"],
                    "ad": profil["ad"],
                    "soyad": profil["soyad"],
                    "eposta": profil["eposta"],
                    "telefon": profil["telefon"],
                    "aktif": profil["aktif"],
                    "rol": profil["rol"],
                    "bildirim_izni": profil["bildirim_izni"],
                    "rol_bilgileri": rol_bilgileri
                }

        finally:
            baglanti.close()

    # ============================================
    # PROFIL GUNCELLEME
    # ============================================

    def profil_guncelle(self, kullanici_id, rol, veri):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                ortak_alanlar = (
                    "ad",
                    "soyad",
                    "telefon",
                    "bildirim_izni"
                )

                # Ortak profil bilgileri
                for alan in ortak_alanlar:

                    if alan in veri:

                        deger = veri[alan]

                        if isinstance(deger, str):
                            deger = deger.strip()

                        imlec.execute(
                            f"""
                            UPDATE kullanicilar
                            SET {alan} = %s
                            WHERE kullanici_id = %s;
                            """,
                            (deger, kullanici_id)
                        )

                # Ciftci profil bilgileri
                if rol == "CIFTCI":

                    for alan in ("il", "ilce"):

                        if alan in veri:

                            imlec.execute(
                                f"""
                                UPDATE ciftciler
                                SET {alan} = %s
                                WHERE kullanici_id = %s;
                                """,
                                (
                                    veri[alan].strip(),
                                    kullanici_id
                                )
                            )

                # Muhendis profil bilgileri
                elif rol == "MUHENDIS":

                    if "uzmanlik_alani" in veri:

                        imlec.execute("""
                            UPDATE ziraat_muhendisleri
                            SET uzmanlik_alani = %s
                            WHERE kullanici_id = %s;
                        """, (
                            veri["uzmanlik_alani"].strip(),
                            kullanici_id
                        ))

                # Guncelleme tarihi
                imlec.execute("""
                    UPDATE kullanicilar
                    SET guncelleme_tarihi = CURRENT_TIMESTAMP
                    WHERE kullanici_id = %s;
                """, (kullanici_id,))

            baglanti.commit()

        except Exception:

            baglanti.rollback()
            raise

        finally:
            baglanti.close()

    # ============================================
    # SIFRE DEGISTIRME
    # ============================================

    def sifre_guncelle(
        self,
        kullanici_id,
        mevcut_sifre_hash,
        yeni_sifre_hash
    ):

        baglanti = baglanti_olustur()

        try:
            with baglanti.cursor() as imlec:

                imlec.execute("""
                    UPDATE kullanicilar
                    SET
                        sifre_hash = %s,
                        token_surumu = token_surumu + 1,
                        guncelleme_tarihi = CURRENT_TIMESTAMP
                    WHERE kullanici_id = %s
                        AND sifre_hash = %s
                        AND aktif = TRUE
                    RETURNING token_surumu;
                """, (
                    yeni_sifre_hash,
                    kullanici_id,
                    mevcut_sifre_hash
                ))

                kayit = imlec.fetchone()

            baglanti.commit()

            if kayit is None:
                return None

            return kayit[0]

        except Exception:

            baglanti.rollback()
            raise

        finally:
            baglanti.close()