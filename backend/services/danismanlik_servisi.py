from repositories.danismanlik_repository import DanismanlikRepository


def basari(veri=None, mesaj="İşlem başarılı.", kod=200):
    return {"basarili": True, "mesaj": mesaj, "veri": veri}, kod


def hata(mesaj, kod=400):
    return {"basarili": False, "mesaj": str(mesaj)}, kod


def numara(x):
    return type(x) is int and 0 < x <= 2147483647


def metin(x, alan, baslik=False):
    if not isinstance(x, str) or not x.strip() or "\x00" in x:
        raise ValueError(f"{alan} için geçerli bir metin girin.")
    x = x.strip()
    if baslik and len(x) > 150:
        raise ValueError("Başlık en fazla 150 karakter olabilir.")
    return x


def yetkisiz():
    return hata("Bu işlem için yetkiniz yok.", 403)


def yok():
    return hata("Talep bulunamadı veya durumu bu işleme uygun değil.", 404)


class DanismanlikServisi:
    # Kimlik ve rol, doğrulanmış oturumdan alınır.
    def __init__(self, repo=None):
        self.repo = repo if repo is not None else DanismanlikRepository()

    def muhendisler(self, rol):
        if rol != "CIFTCI":
            return yetkisiz()
        return basari(self.repo.muhendisler())

    def olustur(self, k, rol, veri):
        if rol != "CIFTCI":
            return yetkisiz()
        izinli = {"muhendis_id", "baslik", "aciklama", "analiz_id"}
        if not isinstance(veri, dict) or veri.keys() - izinli:
            return hata("Talep alanlarını kontrol edin.")
        m, a = veri.get("muhendis_id"), veri.get("analiz_id")
        if not numara(m) or (a is not None and not numara(a)):
            return hata("Mühendis veya analiz seçimi geçersiz.")
        try:
            b = metin(veri.get("baslik"), "Başlık", True)
            aciklama = metin(veri.get("aciklama"), "Açıklama")
            no = self.repo.olustur(k, m, b, aciklama, a)
        except ValueError as e:
            return hata(e)
        return basari({"talep_id": no}, "Danışmanlık talebi gönderildi.", 201)

    def liste(self, k, rol):
        if rol not in ("CIFTCI", "MUHENDIS"):
            return yetkisiz()
        return basari(self.repo.liste(k, rol))

    def detay(self, k, rol, no):
        if rol not in ("CIFTCI", "MUHENDIS"):
            return yetkisiz()
        if not numara(no):
            return hata("Geçersiz talep numarası.")
        satirlar = self.repo.liste(k, rol, no)
        return basari(satirlar[0]) if satirlar else yok()

    def analiz(self, k, rol, no):
        if rol != "MUHENDIS":
            return yetkisiz()
        if not numara(no):
            return hata("Geçersiz talep numarası.")
        veri = self.repo.analiz(k, no)
        return basari(veri) if veri else hata("Erişilebilir analiz bulunamadı.", 404)

    def karar(self, k, rol, no, veri):
        if rol != "MUHENDIS":
            return yetkisiz()
        if not numara(no) or not isinstance(veri, dict) or veri.keys() - {"kabul", "red_nedeni"}:
            return hata("Talep ve karar bilgilerini kontrol edin.")
        kabul = veri.get("kabul")
        neden = veri.get("red_nedeni")
        if type(kabul) is not bool:
            return hata("Kabul veya ret seçin.")
        if kabul and neden is not None:
            return hata("Kabul edilen talebe ret nedeni girilemez.")
        try:
            if not kabul:
                neden = metin(neden, "Ret nedeni")
            ok = self.repo.karar(k, no, kabul, neden)
        except ValueError as e:
            return hata(e)
        return basari(mesaj="Karar kaydedildi.") if ok else yok()

    def iptal(self, k, rol, no):
        if rol != "CIFTCI":
            return yetkisiz()
        if not numara(no):
            return hata("Geçersiz talep numarası.")
        return basari(mesaj="Talep iptal edildi.") if self.repo.iptal(k, no) else yok()

    def yanitla(self, k, rol, no, veri):
        if rol != "MUHENDIS":
            return yetkisiz()
        if not numara(no) or not isinstance(veri, dict) or set(veri) != {"baslik", "tavsiye_metni"}:
            return hata("Başlık ve tavsiye metni girin.")
        try:
            b = metin(veri["baslik"], "Başlık", True)
            t = metin(veri["tavsiye_metni"], "Tavsiye")
        except ValueError as e:
            return hata(e)
        return basari(mesaj="Tavsiye gönderildi.") if self.repo.yanitla(k, no, b, t) else yok()

    def bildirimler(self,k):
        return basari(self.repo.bildirimler(k))

    def oku(self,k,no):
        if not numara(no) or not self.repo.oku(k,no):
            return hata("Bildirim bulunamadı.",404)
        return basari()
