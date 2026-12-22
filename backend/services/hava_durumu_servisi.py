import requests
import unicodedata


def _ad(s):
    metin = (s or "").strip().casefold().replace("ı", "i")
    return "".join(c for c in unicodedata.normalize("NFD", metin)
                   if not unicodedata.combining(c))


def _eslesme(sonuclar, il, ilce):
    merkez = _ad(ilce) == "merkez"
    hedef = _ad(il if merkez else ilce or il)
    for yer in sonuclar:
        if yer.get("country_code") != "TR":
            continue
        if _ad(yer.get("admin1")).removesuffix(" ili") != _ad(il):
            continue
        if _ad(yer.get("name")) != hedef:
            continue
        if ilce and yer.get("admin2") and _ad(yer["admin2"]).removesuffix(" ilcesi") != _ad(ilce):
            continue
        if yer.get("latitude") is None or yer.get("longitude") is None:
            continue
        return yer
    raise ValueError("Konum doğrulanamadı. İl ve ilçe seçimini kontrol edin.")


KONUM_API_URL = "https://geocoding-api.open-meteo.com/v1/search"
HAVA_API_URL = "https://api.open-meteo.com/v1/forecast"

def konum_getir(il, ilce=None):

    arama = f"{ilce}, {il}" if ilce and _ad(ilce) != "merkez" else il

    parametreler = {
        "name": arama,
        "count": 50,
        "language": "tr",
        "format": "json",
        "countryCode": "TR"
    }

    try:
        cevap = requests.get(
            KONUM_API_URL,
            params=parametreler,
            timeout=10
        )

        cevap.raise_for_status()

        veriler = cevap.json()
        sonuclar = veriler.get("results", [])

        if not sonuclar:
            raise ValueError("Konum bulunamadı.")

        konum = _eslesme(sonuclar, il, ilce)

        return {
            "il": il,
            "ilce": ilce,
            "enlem": konum["latitude"],
            "boylam": konum["longitude"]
        }

    except requests.RequestException as hata:
        raise ConnectionError(
            "Konum servisine bağlanılamadı."
        ) from hata
        
def hava_durumu_getir(il, ilce=None):

    konum = konum_getir(il, ilce)

    parametreler = {
        "latitude": konum["enlem"],
        "longitude": konum["boylam"],

        "current": (
            "temperature_2m,"
            "relative_humidity_2m,"
            "apparent_temperature,"
            "wind_speed_10m,"
            "weather_code"
        ),

        "daily": (
            "temperature_2m_max,"
            "temperature_2m_min,"
            "precipitation_probability_max,"
            "precipitation_sum,"
            "weather_code"
        ),

        "timezone": "Europe/Istanbul",
        "forecast_days": 7
    }

    try:
        cevap = requests.get(
            HAVA_API_URL,
            params=parametreler,
            timeout=10
        )

        cevap.raise_for_status()

        veriler = cevap.json()

        anlik = veriler["current"]
        gunluk = veriler["daily"]

        haftalik_tahmin = []

        for i in range(len(gunluk["time"])):

            haftalik_tahmin.append({
                "tarih": gunluk["time"][i],
                "maksimum_sicaklik":
                    gunluk["temperature_2m_max"][i],
                "minimum_sicaklik":
                    gunluk["temperature_2m_min"][i],
                "yagis_ihtimali":
                    gunluk["precipitation_probability_max"][i],
                "yagis_miktari":
                    gunluk["precipitation_sum"][i],
                "hava_kodu":
                    gunluk["weather_code"][i]
            })

        return {
            "konum": konum,

            "anlik_hava_durumu": {
                "zaman": anlik["time"],
                "sicaklik": anlik["temperature_2m"],
                "nem": anlik["relative_humidity_2m"],
                "hissedilen_sicaklik":
                    anlik["apparent_temperature"],
                "ruzgar_hizi": anlik["wind_speed_10m"],
                "hava_kodu": anlik["weather_code"]
            },

            "haftalik_tahmin": haftalik_tahmin
        }

    except requests.RequestException as hata:
        raise ConnectionError(
            "Hava durumu servisine bağlanılamadı."
        ) from hata

    except (KeyError, TypeError, IndexError) as hata:
        raise ValueError(
            "Hava durumu verileri işlenemedi."
        ) from hata