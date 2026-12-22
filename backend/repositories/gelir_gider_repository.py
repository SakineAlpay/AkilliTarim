from contextlib import closing, contextmanager
from decimal import Decimal, InvalidOperation
from psycopg2.extras import RealDictCursor
from database.baglanti import baglanti_olustur


class GecersizTarlaHatasi(ValueError):
    pass


def para(deger):
    try:
        tutar = Decimal(str(deger))
        if tutar.is_finite() and 0 < tutar < 10**12:
            sonuc = tutar.quantize(Decimal("0.01"))
            if sonuc == tutar:
                return sonuc
    except InvalidOperation:
        pass
    raise ValueError("Tutar pozitif, en fazla 12 tam ve 2 ondalık basamaklı olmalıdır.")


class GelirGiderRepository:
    SEC = """SELECT g.*, t.tarla_adi FROM gelir_gider g
        LEFT JOIN tarlalar t ON t.tarla_id=g.tarla_id AND t.kullanici_id=g.kullanici_id
        WHERE g.kullanici_id=%s """

    @contextmanager
    def _imlec(self):
        with closing(baglanti_olustur()) as db, db:
            with db.cursor(cursor_factory=RealDictCursor) as cur:
                yield cur

    @staticmethod
    def _duzenle(satir):
        if satir is None:
            return None
        veri = dict(satir)
        veri["tutar"] = format(veri["tutar"], ".2f")
        for alan in ("islem_tarihi", "olusturma_tarihi", "guncelleme_tarihi"):
            veri[alan] = veri[alan].isoformat()
        return veri

    @staticmethod
    def _alanlar(cur, kullanici_id, veri, eski_tarla=None):
        tarla = veri.get("tarla_id")
        if tarla is not None and tarla != eski_tarla:
            cur.execute("""SELECT 1 FROM tarlalar WHERE tarla_id=%s
                AND kullanici_id=%s AND aktif FOR SHARE""", (tarla, kullanici_id))
            if not cur.fetchone():
                raise GecersizTarlaHatasi("Size ait aktif bir tarla seçin.")
        return (tarla, veri["islem_turu"], veri["kategori"], para(veri["tutar"]),
                veri.get("aciklama"), veri["islem_tarihi"])

    def kayit_ekle(self, kullanici_id, veri):
        with self._imlec() as cur:
            alanlar = self._alanlar(cur, kullanici_id, veri)
            cur.execute("""INSERT INTO gelir_gider
                (tarla_id,islem_turu,kategori,tutar,aciklama,islem_tarihi,kullanici_id)
                VALUES (%s,%s,%s,%s,%s,%s,%s) RETURNING kayit_id""",
                        alanlar + (kullanici_id,))
            return cur.fetchone()["kayit_id"]

    def kayit_getir(self, kayit_id, kullanici_id):
        with self._imlec() as cur:
            cur.execute(self.SEC + "AND g.kayit_id=%s", (kullanici_id, kayit_id))
            return self._duzenle(cur.fetchone())

    def kayitlari_getir(self, kullanici_id, baslangic=None, bitis=None, tarla_id=None):
        sql = self.SEC
        p = [kullanici_id]
        for kosul, deger in (("g.islem_tarihi>=%s", baslangic),
                             ("g.islem_tarihi<=%s", bitis), ("g.tarla_id=%s", tarla_id)):
            if deger is not None:
                sql += " AND " + kosul
                p.append(deger)
        with self._imlec() as cur:
            cur.execute(sql + " ORDER BY g.islem_tarihi DESC, g.kayit_id DESC", p)
            return [self._duzenle(r) for r in cur.fetchall()]

    def kayit_guncelle(self, kayit_id, kullanici_id, veri):
        with self._imlec() as cur:
            ids = (kayit_id, kullanici_id)
            cur.execute("""SELECT * FROM gelir_gider WHERE kayit_id=%s
                           AND kullanici_id=%s FOR UPDATE""", ids)
            eski = cur.fetchone()
            if eski is None:
                return False
            alanlar = self._alanlar(cur, kullanici_id, {**eski, **veri}, eski["tarla_id"])
            cur.execute("""UPDATE gelir_gider SET tarla_id=%s,islem_turu=%s,
                kategori=%s,tutar=%s,aciklama=%s,islem_tarihi=%s,guncelleme_tarihi=NOW()
                WHERE kayit_id=%s AND kullanici_id=%s""", alanlar + ids)
            return cur.rowcount == 1

    def kayit_sil(self, kayit_id, kullanici_id):
        with self._imlec() as cur:
            cur.execute("DELETE FROM gelir_gider WHERE kayit_id=%s AND kullanici_id=%s",
                        (kayit_id, kullanici_id))
            return cur.rowcount == 1

    @staticmethod
    def ozet(kayitlar):
        toplam = {"gelir": Decimal(0), "gider": Decimal(0)}
        kategoriler = {}
        for r in kayitlar:
            miktar = para(r["tutar"])
            toplam[r["islem_turu"]] += miktar
            k = r["kategori"]
            kategoriler[k] = kategoriler.get(k, Decimal(0)) + miktar
        toplam["net"] = toplam["gelir"] - toplam["gider"]
        return {**{k: format(v, ".2f") for k,v in toplam.items()},
                "kategoriler": {k: format(v, ".2f") for k,v in kategoriler.items()}}
