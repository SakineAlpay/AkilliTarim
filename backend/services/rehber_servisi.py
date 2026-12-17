from repositories.rehber_repository import (
    RehberRepository,
    RehberHatasi
)


class RehberServisi:

    ZORUNLU_ALANLAR = {
        "baslik": 150,
        "ekim_bilgisi": 10000,
        "hasat_bilgisi": 10000,
        "sulama_bilgisi": 10000,
        "toprak_gereksinimi": 10000,
        "kaynaklar": 10000
    }

    OPSIYONEL_ALANLAR = {
        "gubreleme_bilgisi": 10000,
        "hastalik_ve_zararlilar": 10000,
        "genel_aciklama": 10000
    }

    DURUMLAR = {
        "taslak",
        "bekliyor",
        "onaylandi",
        "reddedildi"
    }

    def __init__(self):

        self.repository = RehberRepository()

    @staticmethod
    def hata(mesaj):

        raise RehberHatasi(
            mesaj,
            "GECERSIZ_VERI",
            400
        )

    @staticmethod
    def basarili(mesaj, veri=None, durum_kodu=200):

        return {
            "basarili": True,
            "mesaj": mesaj,
            "veri": veri if veri is not None else {}
        }, durum_kodu

    # ============================================
    # ID KONTROLU
    # ============================================

    def id_dogrula(self, deger):

        if (
            type(deger) is not int
            or not 1 <= deger <= 2147483647
        ):

            self.hata("Gecersiz kimlik numarasi.")

        return deger

    # ============================================
    # METIN VALIDASYONU
    # ============================================

    def metin_dogrula(
        self,
        deger,
        alan,
        maksimum,
        zorunlu=True
    ):

        if deger is None and not zorunlu:
            return None

        if not isinstance(deger, str):

            self.hata(
                f"{alan} metin olmalidir."
            )

        deger = deger.strip()

        if not deger:

            if zorunlu:
                self.hata(f"{alan} zorunludur.")

            return None

        if len(deger) > maksimum or "\x00" in deger:

            self.hata(
                f"{alan} gecersiz veya cok uzun."
            )

        return deger

    # ============================================
    # REHBER VERILERINI DOGRULA
    # ============================================

    def rehber_verisini_dogrula(self, veri):

        if not isinstance(veri, dict):

            self.hata(
                "Gecerli JSON verisi gonderilmelidir."
            )

        izinli_alanlar = (
            set(self.ZORUNLU_ALANLAR)
            | set(self.OPSIYONEL_ALANLAR)
            | {"mahsul_id"}
        )

        if set(veri) - izinli_alanlar:

            self.hata(
                "Guncellenmesine izin verilmeyen alanlar var."
            )

        temiz_veri = {
            "mahsul_id": self.id_dogrula(
                veri.get("mahsul_id")
            )
        }

        for alan, maksimum in self.ZORUNLU_ALANLAR.items():

            temiz_veri[alan] = self.metin_dogrula(
                veri.get(alan),
                alan,
                maksimum
            )

        for alan, maksimum in self.OPSIYONEL_ALANLAR.items():

            temiz_veri[alan] = self.metin_dogrula(
                veri.get(alan),
                alan,
                maksimum,
                zorunlu=False
            )

        return temiz_veri

    # ============================================
    # MAHSULLERI LISTELE
    # ============================================

    def mahsulleri_listele(self):

        mahsuller = self.repository.mahsulleri_listele()

        return self.basarili(
            "Mahsuller getirildi.",
            mahsuller
        )

    # ============================================
    # REHBERLERI LISTELE
    # ============================================

    def rehberleri_listele(
        self,
        kullanici_id,
        rol,
        kapsam=None,
        durum=None,
        arama=None
    ):

        izinler = {
            "CIFTCI": {"yayinda"},
            "MUHENDIS": {"kendi", "yayinda"},
            "ADMIN": {"tum", "yayinda"}
        }

        varsayilan = {
            "CIFTCI": "yayinda",
            "MUHENDIS": "kendi",
            "ADMIN": "tum"
        }

        kapsam = kapsam or varsayilan.get(rol)

        if kapsam not in izinler.get(rol, set()):

            raise RehberHatasi(
                "Bu listeye erisim yetkiniz bulunmuyor.",
                "YETKISIZ_ISLEM",
                403
            )

        if durum is not None and durum not in self.DURUMLAR:

            self.hata("Gecersiz onay durumu.")

        if arama is not None:

            arama = self.metin_dogrula(
                arama,
                "Arama",
                150,
                zorunlu=False
            )

        rehberler = self.repository.rehberleri_listele(
            kullanici_id,
            kapsam,
            durum,
            arama
        )

        return self.basarili(
            "Rehberler getirildi.",
            rehberler
        )

    # ============================================
    # REHBER DETAYI
    # ============================================

    def rehber_getir(
        self,
        rehber_id,
        kullanici_id,
        rol
    ):

        self.id_dogrula(rehber_id)

        rehber = self.repository.rehber_getir(
            rehber_id,
            kullanici_id,
            rol
        )

        if rehber is None:

            raise RehberHatasi(
                "Rehber bulunamadi.",
                "REHBER_BULUNAMADI",
                404
            )

        return self.basarili(
            "Rehber getirildi.",
            rehber
        )

    # ============================================
    # REHBER OLUSTURMA
    # ============================================

    def rehber_olustur(self, muhendis_id, veri):

        temiz_veri = self.rehber_verisini_dogrula(veri)

        rehber_id = self.repository.rehber_olustur(
            muhendis_id,
            temiz_veri
        )

        return self.basarili(
            "Rehber taslak olarak olusturuldu.",
            {
                "rehber_id": rehber_id,
                "onay_durumu": "taslak"
            },
            201
        )

    # ============================================
    # REHBER GUNCELLEME
    # ============================================

    def rehber_guncelle(
        self,
        rehber_id,
        muhendis_id,
        veri
    ):

        self.id_dogrula(rehber_id)

        temiz_veri = self.rehber_verisini_dogrula(veri)

        self.repository.rehber_guncelle(
            rehber_id,
            muhendis_id,
            temiz_veri
        )

        return self.basarili(
            "Rehber taslak olarak guncellendi.",
            {
                "rehber_id": rehber_id,
                "onay_durumu": "taslak"
            }
        )

    # ============================================
    # REHBER SILME
    # ============================================

    def rehber_sil(self, rehber_id, muhendis_id):

        self.id_dogrula(rehber_id)

        self.repository.rehber_sil(
            rehber_id,
            muhendis_id
        )

        return self.basarili(
            "Rehber silindi."
        )

    # ============================================
    # ONAYA GONDERME
    # ============================================

    def onaya_gonder(self, rehber_id, muhendis_id):

        self.id_dogrula(rehber_id)

        self.repository.onaya_gonder(
            rehber_id,
            muhendis_id
        )

        return self.basarili(
            "Rehber onaya gonderildi.",
            {
                "onay_durumu": "bekliyor"
            }
        )

    # ============================================
    # REHBER ONAYLAMA
    # ============================================

    def rehber_onayla(self, rehber_id, admin_id):

        self.id_dogrula(rehber_id)

        self.repository.rehberi_degerlendir(
            rehber_id,
            admin_id,
            "onaylandi"
        )

        return self.basarili(
            "Rehber onaylandi.",
            {
                "onay_durumu": "onaylandi"
            }
        )

    # ============================================
    # REHBER REDDETME
    # ============================================

    def rehber_reddet(
        self,
        rehber_id,
        admin_id,
        veri
    ):

        self.id_dogrula(rehber_id)

        if not isinstance(veri, dict):

            self.hata("Gecerli ret bilgisi gonderilmelidir.")

        if set(veri) != {"red_nedeni"}:

            self.hata("Yalnizca ret nedeni gonderilmelidir.")

        red_nedeni = self.metin_dogrula(
            veri.get("red_nedeni"),
            "Ret nedeni",
            1000
        )

        self.repository.rehberi_degerlendir(
            rehber_id,
            admin_id,
            "reddedildi",
            red_nedeni
        )

        return self.basarili(
            "Rehber reddedildi.",
            {
                "onay_durumu": "reddedildi"
            }
        )