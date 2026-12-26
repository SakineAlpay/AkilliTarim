import os
from pathlib import Path

import psycopg2
from dotenv import load_dotenv


# Backend klasorunun konumu
BACKEND_KLASORU = Path(__file__).resolve().parent.parent

# Ortam degiskenlerini yukle
load_dotenv(BACKEND_KLASORU / ".env")


def baglanti_olustur():
    """PostgreSQL veri tabani baglantisi olusturur."""

    try:
        baglanti = psycopg2.connect(
            host=os.environ["DB_HOST"],
            port=os.environ["DB_PORT"],
            database=os.environ["DB_NAME"],
            user=os.environ["DB_USER"],
            password=os.environ["DB_PASSWORD"],
            connect_timeout=5,
        )

        baglanti.set_client_encoding("UTF8")

        return baglanti

    except psycopg2.Error as hata:
        raise ConnectionError(
            "PostgreSQL baglantisi kurulamadi."
        ) from hata


def baglantiyi_test_et():
    """Veri tabani baglantisini ve semayi test eder."""

    baglanti = None

    try:
        baglanti = baglanti_olustur()

        with baglanti.cursor() as imlec:

            # Veri tabani adi
            imlec.execute("SELECT current_database();")
            veri_tabani = imlec.fetchone()[0]

            # Tablo sayisi
            imlec.execute("""
                SELECT COUNT(*)
                FROM information_schema.tables
                WHERE table_schema = 'public'
                AND table_type = 'BASE TABLE';
            """)

            tablo_sayisi = imlec.fetchone()[0]

            # Mahsul sayisi
            imlec.execute("SELECT COUNT(*) FROM mahsuller;")
            mahsul_sayisi = imlec.fetchone()[0]
            imlec.execute("SELECT COUNT(DISTINCT mahsul_kodu) FROM mahsuller WHERE mahsul_kodu IN ('apple', 'banana', 'blackgram', 'chickpea', 'coconut', 'coffee', 'cotton', 'grapes', 'jute', 'kidneybeans', 'lentil', 'maize', 'mango', 'mothbeans', 'mungbean', 'muskmelon', 'orange', 'papaya', 'pigeonpeas', 'pomegranate', 'rice', 'watermelon');")
            model_sayisi = imlec.fetchone()[0]

            # Kullanici sayisi
            imlec.execute("SELECT COUNT(*) FROM kullanicilar;")
            kullanici_sayisi = imlec.fetchone()[0]

            # Kullanici rolleri
            imlec.execute("""
                SELECT rol_kodu, rol_adi
                FROM roller
                ORDER BY rol_id;
            """)

            roller = dict(imlec.fetchall())
            rol_sayisi = len(roller)

            # Mahsul karakter kontrolu
            imlec.execute("""
                SELECT mahsul_adi
                FROM mahsuller
                WHERE mahsul_kodu = 'rice';
            """)

            mahsul_kaydi = imlec.fetchone()

            mahsul_karakter_dogru = (
                mahsul_kaydi is not None
                and mahsul_kaydi[0] == "Pirin\u00e7"
            )

            # Beklenen roller
            beklenen_roller = {
                "CIFTCI": "\u00c7ift\u00e7i",
                "MUHENDIS": "Ziraat M\u00fchendisi",
                "ADMIN": "Sistem Y\u00f6neticisi",
            }

            rol_karakter_dogru = roller == beklenen_roller

            # Test sonuclari
            test_basarili = (
                tablo_sayisi == 21
                and model_sayisi == 22
                and rol_sayisi == 3
                and mahsul_karakter_dogru
                and rol_karakter_dogru
            )

            print("=" * 55)
            print("AKILLI TARIM - VERI TABANI BAGLANTI TESTI")
            print("=" * 55)

            print("Baglanti durumu: Basarili")
            print(f"Veri tabani: {veri_tabani}")
            print(f"Toplam tablo sayisi: {tablo_sayisi}")
            print(f"Toplam mahsul sayisi: {mahsul_sayisi}")
            print(f"Toplam kullanici sayisi: {kullanici_sayisi}")
            print(f"Toplam rol sayisi: {rol_sayisi}")

            print("\nKullanici rolleri:")

            for rol_kodu in roller:
                print(f" - {rol_kodu}")

            print("\nMahsul Turkce karakter kontrolu:",
                  mahsul_karakter_dogru)

            print("Rol Turkce karakter kontrolu:",
                  rol_karakter_dogru)

            print("=" * 55)

            if test_basarili:
                print("TUM VERI TABANI KONTROLLERI BASARILI")
            else:
                print("VERI TABANI KONTROLLERINDE EKSIKLIK VAR")

            print("=" * 55)

            return test_basarili

    except Exception as hata:
        print("Baglanti testi basarisiz:", hata)
        return False

    finally:
        if baglanti is not None:
            baglanti.close()


if __name__ == "__main__":
    sonuc = baglantiyi_test_et()
    raise SystemExit(0 if sonuc else 1)