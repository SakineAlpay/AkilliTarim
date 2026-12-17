from decimal import Decimal, InvalidOperation

from repositories.tarla_repository import (
    TarlaRepository,
    GecersizMahsulHatasi
)


class TarlaServisi:

    def __init__(self):
        self.repository = TarlaRepository()

    @staticmethod
    def basarili_yanit(mesaj, veri, durum_kodu=200):

        return {
            "basarili": True,
            "mesaj": mesaj,
            "veri": veri
        }, durum_kodu

    @staticmethod
    def hata_yaniti(mesaj, hata_kodu, durum_kodu):

        return {
            "basarili": False,
            "mesaj": mesaj,
            "hata_kodu": hata_kodu
        }, durum_kodu

    # ============================================
    # VERI DOGRULAMA
    # ============================================

    def verileri_dogrula(self, veri):

        if not isinstance(veri, dict):

            raise ValueError(
                "Geçersiz tarla bilgileri."
            )

        izinli_alanlar = {
            "tarla_adi",
            "il",
            "ilce",
            "alan_dekar",
            "mahsul_id",
            "aciklama"
        }

        if set(veri) - izinli_alanlar:

            raise ValueError(
                "İzin verilmeyen veri alanları var."
            )

        tarla_adi = veri.get("tarla_adi")
        il = veri.get("il")
        ilce = veri.get("ilce")
        aciklama = veri.get("aciklama")
        mahsul_id = veri.get("mahsul_id")
        alan = veri.get("alan_dekar")

        # Tarla adi
        if (
            not isinstance(tarla_adi, str)
            or not 1 <= len(tarla_adi.strip()) <= 100
        ):

            raise ValueError(
                "Tarla adı 1-100 karakter olmalıdır."
            )

        # Il
        if (
            not isinstance(il, str)
            or not 1 <= len(il.strip()) <= 50
        ):

            raise ValueError(
                "İl bilgisi 1-50 karakter olmalıdır."
            )

        # Ilce
        if ilce is not None:

            if (
                not isinstance(ilce, str)
                or len(ilce.strip()) > 50
            ):

                raise ValueError(
                    "İlçe en fazla 50 karakter olmalıdır."
                )

            ilce = ilce.strip() or None

        # Alan kontrolu
        if type(alan) not in (int, float, str):

            raise ValueError(
                "Tarla alanı sayısal olmalıdır."
            )

        try:
            alan = Decimal(str(alan))

        except (InvalidOperation, ValueError):

            raise ValueError(
                "Tarla alanı sayısal olmalıdır."
            )

        if (
            not alan.is_finite()
            or alan <= 0
            or alan > Decimal("9999999999.99")
        ):

            raise ValueError(
                "Tarla alanı geçerli ve sıfırdan büyük olmalıdır."
            )

        if alan != alan.quantize(Decimal("0.01")):

            raise ValueError(
                "Tarla alanı en fazla iki ondalık basamak içerebilir."
            )

        # Mahsul kontrolu
        if mahsul_id is not None:

            if (
                type(mahsul_id) is not int
                or not 1 <= mahsul_id <= 2147483647
            ):

                raise ValueError(
                    "Geçersiz mahsul seçimi."
                )

        # Aciklama
        if aciklama is not None:

            if (
                not isinstance(aciklama, str)
                or len(aciklama.strip()) > 1000
            ):

                raise ValueError(
                    "Açıklama en fazla 1000 karakter olabilir."
                )

            aciklama = aciklama.strip() or None

        return {
            "tarla_adi": tarla_adi.strip(),
            "il": il.strip(),
            "ilce": ilce,
            "alan_dekar": alan,
            "mahsul_id": mahsul_id,
            "aciklama": aciklama
        }

    # ============================================
    # TARLA LISTELEME
    # ============================================

    def tarlalari_getir(self, kullanici_id):

        tarlalar = self.repository.tarlalari_getir(
            kullanici_id
        )

        return self.basarili_yanit(
            "Tarlalar başarıyla getirildi.",
            tarlalar
        )

    # ============================================
    # TARLA DETAYI
    # ============================================

    def tarla_getir(self, tarla_id, kullanici_id):

        tarla = self.repository.tarla_getir(
            tarla_id,
            kullanici_id
        )

        if tarla is None:

            return self.hata_yaniti(
                "Tarla bulunamadı.",
                "TARLA_BULUNAMADI",
                404
            )

        return self.basarili_yanit(
            "Tarla bilgileri getirildi.",
            tarla
        )

    # ============================================
    # TARLA EKLEME
    # ============================================

    def tarla_ekle(self, kullanici_id, veri):

        try:

            veri = self.verileri_dogrula(veri)

            tarla_id = self.repository.tarla_ekle(
                kullanici_id,
                veri
            )

        except ValueError as hata:

            return self.hata_yaniti(
                str(hata),
                "GECERSIZ_VERI",
                400
            )

        except GecersizMahsulHatasi:

            return self.hata_yaniti(
                "Seçilen mahsul bulunamadı.",
                "GECERSIZ_MAHSUL",
                400
            )

        return self.basarili_yanit(
            "Tarla başarıyla eklendi.",
            {"tarla_id": tarla_id},
            201
        )

    # ============================================
    # TARLA GUNCELLEME
    # ============================================

    def tarla_guncelle(
        self,
        tarla_id,
        kullanici_id,
        veri
    ):

        try:

            veri = self.verileri_dogrula(veri)

            sonuc = self.repository.tarla_guncelle(
                tarla_id,
                kullanici_id,
                veri
            )

        except ValueError as hata:

            return self.hata_yaniti(
                str(hata),
                "GECERSIZ_VERI",
                400
            )

        except GecersizMahsulHatasi:

            return self.hata_yaniti(
                "Seçilen mahsul bulunamadı.",
                "GECERSIZ_MAHSUL",
                400
            )

        if not sonuc:

            return self.hata_yaniti(
                "Tarla bulunamadı.",
                "TARLA_BULUNAMADI",
                404
            )

        return self.basarili_yanit(
            "Tarla başarıyla güncellendi.",
            {"tarla_id": tarla_id}
        )

    # ============================================
    # TARLA SILME
    # ============================================

    def tarla_sil(self, tarla_id, kullanici_id):

        sonuc = self.repository.tarla_sil(
            tarla_id,
            kullanici_id
        )

        if not sonuc:

            return self.hata_yaniti(
                "Tarla bulunamadı.",
                "TARLA_BULUNAMADI",
                404
            )

        return self.basarili_yanit(
            "Tarla başarıyla silindi.",
            {"tarla_id": tarla_id}
        )

    # ============================================
    # MAHSULLERI GETIR
    # ============================================

    def mahsulleri_getir(self):

        mahsuller = self.repository.mahsulleri_getir()

        return self.basarili_yanit(
            "Mahsuller başarıyla getirildi.",
            mahsuller
        )