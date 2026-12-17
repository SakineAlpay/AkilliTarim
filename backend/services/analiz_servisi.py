from repositories.analiz_repository import (
    AnalizRepository,
    TarlaBulunamadiHatasi
)


class AnalizServisi:

    def __init__(
        self,
        tahmin_servisi,
        uyari_servisi
    ):

        self.tahmin_servisi = tahmin_servisi
        self.uyari_servisi = uyari_servisi

        self.repository = AnalizRepository()

    @staticmethod
    def basarili_yanit(mesaj, veri):

        return {
            "basarili": True,
            "mesaj": mesaj,
            "veri": veri
        }, 200

    @staticmethod
    def hata_yaniti(
        mesaj,
        hata_kodu,
        durum_kodu
    ):

        return {
            "basarili": False,
            "mesaj": mesaj,
            "hata_kodu": hata_kodu
        }, durum_kodu

    # ============================================
    # ORTAK ANALIZ VALIDASYONU
    # ============================================

    def analiz_verilerini_dogrula(
        self,
        veri,
        analiz_turu
    ):

        if not isinstance(veri, dict):

            raise ValueError(
                "Geçerli JSON verisi gönderilmelidir."
            )

        izinli_alanlar = {
            "N",
            "P",
            "K",
            "temperature",
            "humidity",
            "ph",
            "rainfall",
            "tarla_id"
        }

        if analiz_turu == "mahsul_kontrolu":

            izinli_alanlar.add(
                "secilen_mahsul"
            )

        if set(veri) - izinli_alanlar:

            raise ValueError(
                "İzin verilmeyen veri alanları var."
            )

        tarla_id = veri.get("tarla_id")

        if tarla_id is not None:

            if (
                type(tarla_id) is not int
                or not 1 <= tarla_id <= 2147483647
            ):

                raise ValueError(
                    "Geçersiz tarla seçimi."
                )

        return tarla_id

    # ============================================
    # TOPRAK ANALIZI
    # ============================================

    def toprak_analizi_yap(
        self,
        kullanici_id,
        veri
    ):

        try:

            tarla_id = self.analiz_verilerini_dogrula(
                veri,
                "toprak_analizi"
            )

            # Mevcut makine öğrenmesi servisini kullan.
            sonuc = self.tahmin_servisi.tahmin_yap(
                veri
            )

            analiz_id = self.repository.analiz_kaydet(
                kullanici_id,
                tarla_id,
                "toprak_analizi",
                sonuc
            )

            sonuc["analiz_id"] = analiz_id
            sonuc["tarla_id"] = tarla_id

            return sonuc, 201

        except ValueError as hata:

            return self.hata_yaniti(
                str(hata),
                "GECERSIZ_VERI",
                400
            )

        except TarlaBulunamadiHatasi:

            return self.hata_yaniti(
                "Tarla bulunamadı.",
                "TARLA_BULUNAMADI",
                404
            )

    # ============================================
    # MAHSUL KONTROLU
    # ============================================

    def mahsul_kontrolu_yap(
        self,
        kullanici_id,
        veri
    ):

        try:

            tarla_id = self.analiz_verilerini_dogrula(
                veri,
                "mahsul_kontrolu"
            )

            # Mevcut mahsul değerlendirme servisini kullan.
            sonuc = self.uyari_servisi.mahsul_degerlendir(
                veri
            )

            analiz_id = self.repository.analiz_kaydet(
                kullanici_id,
                tarla_id,
                "mahsul_kontrolu",
                sonuc
            )

            sonuc["analiz_id"] = analiz_id
            sonuc["tarla_id"] = tarla_id

            return sonuc, 201

        except ValueError as hata:

            return self.hata_yaniti(
                str(hata),
                "GECERSIZ_VERI",
                400
            )

        except TarlaBulunamadiHatasi:

            return self.hata_yaniti(
                "Tarla bulunamadı.",
                "TARLA_BULUNAMADI",
                404
            )

    # ============================================
    # ANALIZ GECMISI
    # ============================================

    def analizleri_getir(
        self,
        kullanici_id,
        tarla_id=None
    ):

        if tarla_id is not None:

            try:

                tarla_id = int(tarla_id)

                if not 1 <= tarla_id <= 2147483647:
                    raise ValueError()

            except (TypeError, ValueError):

                return self.hata_yaniti(
                    "Geçersiz tarla numarası.",
                    "GECERSIZ_VERI",
                    400
                )

        analizler = self.repository.analizleri_getir(
            kullanici_id,
            tarla_id
        )

        return self.basarili_yanit(
            "Analiz geçmişi getirildi.",
            analizler
        )

    # ============================================
    # ANALIZ DETAYI
    # ============================================

    def analiz_getir(
        self,
        analiz_id,
        kullanici_id
    ):

        if not 1 <= analiz_id <= 2147483647:

            return self.hata_yaniti(
                "Analiz bulunamadı.",
                "ANALIZ_BULUNAMADI",
                404
            )

        analiz = self.repository.analiz_getir(
            analiz_id,
            kullanici_id
        )

        if analiz is None:

            return self.hata_yaniti(
                "Analiz bulunamadı.",
                "ANALIZ_BULUNAMADI",
                404
            )

        return self.basarili_yanit(
            "Analiz detayları getirildi.",
            analiz
        )