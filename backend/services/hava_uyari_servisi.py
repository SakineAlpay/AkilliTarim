def hava_uyarilari_olustur(haftalik_tahmin):

    uyarilar = []

    for gun in haftalik_tahmin:

        tarih = gun["tarih"]
        minimum = gun.get("minimum_sicaklik")
        maksimum = gun.get("maksimum_sicaklik")
        yagis = gun.get("yagis_miktari")
        ihtimal = gun.get("yagis_ihtimali")

        if minimum is not None:

            if minimum <= 0:
                uyarilar.append({
                    "tarih": tarih,
                    "tur": "DON",
                    "seviye": "YUKSEK",
                    "baslik": "Don riski",
                    "mesaj": (
                        f"Minimum sıcaklık {minimum}°C. "
                        "Don riski bulunmaktadır."
                    )
                })

            elif minimum <= 3:
                uyarilar.append({
                    "tarih": tarih,
                    "tur": "DUSUK_SICAKLIK",
                    "seviye": "ORTA",
                    "baslik": "Düşük sıcaklık",
                    "mesaj": (
                        f"Minimum sıcaklık {minimum}°C. "
                        "Hassas mahsuller etkilenebilir."
                    )
                })

        if maksimum is not None and maksimum >= 35:
            uyarilar.append({
                "tarih": tarih,
                "tur": "ASIRI_SICAKLIK",
                "seviye": "YUKSEK",
                "baslik": "Aşırı sıcaklık",
                "mesaj": (
                    f"Maksimum sıcaklık {maksimum}°C "
                    "olarak tahmin edilmektedir."
                )
            })

        if yagis is not None and yagis >= 20:
            uyarilar.append({
                "tarih": tarih,
                "tur": "YOGUN_YAGIS",
                "seviye": "YUKSEK",
                "baslik": "Yoğun yağış",
                "mesaj": (
                    f"Günlük {yagis} mm yağış "
                    "beklenmektedir."
                )
            })

        elif ihtimal is not None and ihtimal >= 70:
            uyarilar.append({
                "tarih": tarih,
                "tur": "YAGIS_IHTIMALI",
                "seviye": "ORTA",
                "baslik": "Yüksek yağış ihtimali",
                "mesaj": (
                    f"Yağış ihtimali %{ihtimal}."
                )
            })

    return uyarilar