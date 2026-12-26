from datetime import date, datetime, timezone, timedelta
from pathlib import Path
import json

ILLER=json.loads(Path(__file__).with_name("bolge_iller.json").read_text(encoding="utf8"))
TR=timezone(timedelta(hours=3))


def numara(n):
    if type(n) is not int or not 0<n<=2147483647:
        raise ValueError("Geçersiz kayıt veya sürüm.")
    return n


def dogrula(v):
    if not isinstance(v,dict):
        raise ValueError("Form verisi bekleniyor.")
    il,ilce=v.get("il"),v.get("ilce")
    if not isinstance(il,str) or il not in ILLER or "ilce" not in v or (
            ilce is not None and ilce not in ILLER[il]):
        raise ValueError("İl ve ilçe seçimini kontrol edin.")
    if v.get("seviye") not in ("dusuk","orta","yuksek"):
        raise ValueError("Önem seviyesini seçin.")
    out=dict(il=il,ilce=ilce,seviye=v["seviye"])
    for ad,sinir in (("baslik",150),("mesaj",1500)):
        x=v.get(ad)
        if not isinstance(x,str) or not 1<=len(x.strip())<=sinir or chr(0) in x:
            raise ValueError("Başlığı ve mesajı kontrol edin.")
        out[ad]=x.strip()
    try:
        bitis=date.fromisoformat(v.get("bitis"))
    except (ValueError,TypeError):
        raise ValueError("Geçerli bir tarih seçin.") from None
    if bitis < datetime.now(TR).date():
        raise ValueError("Bitiş tarihi geçmişte olamaz.")
    out["bitis"]=bitis
    return out
