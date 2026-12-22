"""FAO-56 bölüm 8 temelli anlık kök bölgesi su açığı. Tam su bütçesi değildir."""
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP


def _sayi(ad, deger, alt, ust):
    try:
        x = Decimal(str(deger))
        if x.is_finite() and alt <= x <= ust:
            return x
    except InvalidOperation:
        pass
    raise ValueError(f"{ad} için {alt} ile {ust} arasında bir sayı girin.")


def sulama_hesapla(*, alan_dekar, toprak_nemi, tarla_kapasitesi, solma_noktasi,
                   kok_derinligi_cm, izinli_tuketim_orani, beklenen_yagis=None):
    """Nemler hacimsel yüzde, p oranı 0-1, yağış mm. Net hacim kayıp içermez."""
    alan = _sayi("Alan", alan_dekar, Decimal("0.01"), Decimal("9999999999.99"))
    nem = _sayi("Kök bölgesi ortalama nemi", toprak_nemi, 0, 100)
    kapasite = _sayi("Tarla kapasitesi", tarla_kapasitesi, 0, 100)
    solma = _sayi("Solma noktası", solma_noktasi, 0, 100)
    kok = _sayi("Etkin kök derinliği (cm)", kok_derinligi_cm, 0, 10000)
    p = _sayi("İzinli tüketim oranı", izinli_tuketim_orani, 0, 1)
    if kapasite <= solma:
        raise ValueError("Tarla kapasitesi solma noktasından büyük olmalıdır.")
    if not kok or not p:
        raise ValueError("Kök derinliği ve tüketim oranı pozitif olmalıdır.")

    # Yüzde puanı × cm / 10 = mm. 1 mm × 1 dekar = 1000 litre.
    acik = max(Decimal(0), (kapasite - nem) * kok / 10)
    esik = (kapasite - solma) * kok / 10 * p
    gerekli = acik >= esik
    litre = acik * alan * 1000 if gerekli else Decimal(0)
    if litre >= Decimal("999999999999.995"):
        raise ValueError("Hacim veritabanındaki kayıt sınırını aşıyor.")
    litre = litre.quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    if gerekli and not litre:
        raise ValueError("Hacim kayıt hassasiyetinin altında.")
    mesaj = ("Sulama eşiğine ulaşıldı." if gerekli else "Sulama eşiğine henüz ulaşılmadı.")
    mesaj += f" Su açığı {acik:.2f} mm, eşik {esik:.2f} mm."
    if nem <= solma:
        mesaj += " Nem solma noktasında veya altında. Ölçümü ve bitki durumunu kontrol edin."
    if beklenen_yagis is None:
        mesaj += " Yağış tahmini yok."
    else:
        yagis = _sayi("Beklenen yağış", beklenen_yagis, 0, 10000)
        if yagis > 0:
            mesaj += (f" {yagis} mm yağış bekleniyor. Tahmin su açığından düşülmedi."
                      " Yağış gerçekleşirse nemi yeniden ölçün.")
    return {"sulama_gerekli": gerekli, "onerilen_su_litre": format(litre, ".2f"),
            "su_acigi_mm": float(acik), "esik_mm": float(esik), "oneri_metni": mesaj}
