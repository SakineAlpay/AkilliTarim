import json
import time
import html
import re

from pathlib import Path
from urllib.request import Request, urlopen
from urllib.parse import urlencode

PROJE_DIZINI = Path(__file__).resolve().parents[2]

GORSEL_DIZINI = (
    PROJE_DIZINI / "assets" / "images" / "mahsuller"
)

KAYNAK_DOSYASI = (
    PROJE_DIZINI / "backend" / "sonuclar"
    / "gorsel_kaynaklari.json"
)

MAHSULLER = {
    "rice": "Oryza sativa",
    "maize": "Zea mays",
    "chickpea": "Cicer arietinum",
    "kidneybeans": "Phaseolus vulgaris kidney beans",
    "pigeonpeas": "Cajanus cajan",
    "mothbeans": "Vigna aconitifolia",
    "mungbean": "Vigna radiata",
    "blackgram": "Vigna mungo",
    "lentil": "Lens culinaris",
    "pomegranate": "Punica granatum fruit",
    "banana": "Musa banana fruit",
    "mango": "Mangifera indica fruit",
    "grapes": "Vitis vinifera grapes",
    "watermelon": "Citrullus lanatus fruit",
    "muskmelon": "Cucumis melo fruit",
    "apple": "Malus domestica fruit",
    "orange": "Citrus sinensis fruit",
    "papaya": "Carica papaya fruit",
    "coconut": "Cocos nucifera fruit",
    "cotton": "Gossypium cotton boll",
    "jute": "Corchorus olitorius",
    "coffee": "Coffea arabica fruit",
}

def istek_gonder(adres):

    istek = Request(
        adres,
        headers={
            "User-Agent": "AkilliTarimStudentProject/1.0"
        }
    )

    with urlopen(istek, timeout=30) as yanit:
        return yanit.read()


def metni_temizle(metin):
    return html.unescape(
        re.sub(r"<[^>]+>", "", metin)
    ).strip()


def gorselleri_indir():

    GORSEL_DIZINI.mkdir(
        parents=True, exist_ok=True
    )

    KAYNAK_DOSYASI.parent.mkdir(
        parents=True, exist_ok=True
    )

    kaynaklar = {}

    if KAYNAK_DOSYASI.exists():
        kaynaklar = json.loads(
            KAYNAK_DOSYASI.read_text(encoding="utf-8")
        )

    for mahsul, arama in MAHSULLER.items():

        print(f"\nGorsel araniyor: {mahsul}")

        dosya_yolu = GORSEL_DIZINI / f"{mahsul}.jpg"

        if dosya_yolu.exists():
            print("Gorsel zaten mevcut.")
            continue

        try:

            parametreler = {
                "action": "query",
                "generator": "search",
                "gsrsearch": arama + " filetype:bitmap",
                "gsrnamespace": 6,
                "gsrlimit": 15,
                "prop": "imageinfo",
                "iiprop": "url|mime|extmetadata",
                "iiurlwidth": 800,
                "format": "json"
            }

            adres = (
                "https://commons.wikimedia.org/w/api.php?"
                + urlencode(parametreler)
            )

            sonuc = json.loads(istek_gonder(adres))

            sayfalar = sonuc.get(
                "query", {}
            ).get("pages", {})

            bulundu = False

            for sayfa in sayfalar.values():

                bilgiler = sayfa.get("imageinfo", [])

                if not bilgiler:
                    continue

                bilgi = bilgiler[0]

                if bilgi.get("mime") != "image/jpeg":
                    continue

                meta = bilgi.get("extmetadata", {})

                lisans = meta.get(
                    "LicenseShortName", {}
                ).get("value", "")

                if not lisans.startswith(
                    ("CC BY", "CC0", "Public domain")
                ):
                    continue

                gorsel_url = bilgi.get(
                    "thumburl", bilgi["url"]
                )

                gorsel = istek_gonder(gorsel_url)

                if not gorsel.startswith(b"\xff\xd8"):
                    continue

                dosya_yolu.write_bytes(gorsel)

                kaynaklar[mahsul] = {
                    "dosya": f"{mahsul}.jpg",
                    "baslik": sayfa["title"],
                    "kaynak": bilgi.get(
                        "descriptionurl", ""
                    ),
                    "gorsel_url": gorsel_url,
                    "lisans": lisans,
                    "lisans_adresi": meta.get(
                        "LicenseUrl", {}
                    ).get("value", ""),
                    "sanatci": metni_temizle(
                        meta.get("Artist", {}).get("value", "")
                    ),
                    "credit": metni_temizle(
                        meta.get("Credit", {}).get("value", "")
                    )
                }

                KAYNAK_DOSYASI.write_text(
                    json.dumps(
                        kaynaklar,
                        ensure_ascii=False,
                        indent=4
                    ),
                    encoding="utf-8"
                )

                print(f"Basarili: {mahsul}.jpg")

                bulundu = True
                break

            if not bulundu:
                print("Uygun gorsel bulunamadi.")

        except Exception as hata:
            print(f"Indirme hatasi: {hata}")

        time.sleep(2)

    toplam = sum(
        (GORSEL_DIZINI / f"{ad}.jpg").exists()
        for ad in MAHSULLER
    )

    print("\n" + "=" * 50)
    print("GORSEL INDIRME ISLEMI TAMAMLANDI")
    print(f"Mevcut gorsel sayisi: {toplam}/22")
    print("=" * 50)


if __name__ == "__main__":
    gorselleri_indir()