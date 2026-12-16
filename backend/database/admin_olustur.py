import re
from getpass import getpass

import psycopg2
from werkzeug.security import generate_password_hash

from baglanti import baglanti_olustur


def admin_olustur():

    print("=" * 50)
    print("AKILLI TARIM - ADMIN HESABI OLUSTURMA")
    print("=" * 50)

    ad = input("Ad: ").strip()
    soyad = input("Soyad: ").strip()
    eposta = input("E-posta: ").strip().lower()
    telefon = input("Telefon: ").strip()

    sifre = getpass("Sifre: ")
    sifre_tekrar = getpass("Sifre tekrar: ")

    # Bilgilerin dogrulanmasi
    if not 2 <= len(ad) <= 50:
        print("Ad 2-50 karakter arasinda olmalidir.")
        return False

    if not 2 <= len(soyad) <= 50:
        print("Soyad 2-50 karakter arasinda olmalidir.")
        return False

    if (
        len(eposta) > 150
        or not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", eposta)
    ):
        print("Gecersiz e-posta adresi.")
        return False

    if not re.fullmatch(r"[0-9]{10,15}", telefon):
        print("Telefon 10-15 rakamdan olusmalidir.")
        return False

    if not 8 <= len(sifre) <= 128:
        print("Sifre 8-128 karakter arasinda olmalidir.")
        return False

    if sifre != sifre_tekrar:
        print("Sifreler eslesmiyor.")
        return False

    sifre_hash = generate_password_hash(
        sifre,
        method="scrypt"
    )

    baglanti = None

    try:
        baglanti = baglanti_olustur()

        with baglanti.cursor() as imlec:

            # Admin rolunu bul
            imlec.execute("""
                SELECT rol_id
                FROM roller
                WHERE rol_kodu = %s;
            """, ("ADMIN",))

            rol = imlec.fetchone()

            if rol is None:
                print("ADMIN rolu bulunamadi.")
                return False

            rol_id = rol[0]

            # E-posta kontrolu
            imlec.execute("""
                SELECT kullanici_id
                FROM kullanicilar
                WHERE LOWER(eposta) = %s;
            """, (eposta,))

            if imlec.fetchone() is not None:
                print("Bu e-posta zaten kullaniliyor.")
                return False

            # Admin hesabini olustur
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
                VALUES (%s, %s, %s, %s, %s, %s, TRUE)
                RETURNING kullanici_id;
            """, (
                rol_id,
                ad,
                soyad,
                eposta,
                sifre_hash,
                telefon
            ))

            kullanici_id = imlec.fetchone()[0]

        baglanti.commit()

        print("=" * 50)
        print("ADMIN HESABI BASARIYLA OLUSTURULDU")
        print(f"Kullanici ID: {kullanici_id}")
        print(f"E-posta: {eposta}")
        print("Rol: ADMIN")
        print("=" * 50)

        return True

    except psycopg2.errors.UniqueViolation:

        if baglanti is not None:
            baglanti.rollback()

        print("Bu e-posta zaten kullaniliyor.")
        return False

    except Exception:

        if baglanti is not None:
            baglanti.rollback()

        print("Admin hesabi olusturulamadi.")
        return False

    finally:

        if baglanti is not None:
            baglanti.close()


if __name__ == "__main__":
    sonuc = admin_olustur()
    raise SystemExit(0 if sonuc else 1)