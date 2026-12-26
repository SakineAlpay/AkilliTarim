from services.besin_hesaplama import bahce_karsilastir
from contextlib import closing, contextmanager
from psycopg2.extras import RealDictCursor
from database.baglanti import baglanti_olustur


class BesinRepository:
    SEC = """
        SELECT b.*, t.tarla_adi, m.mahsul_adi
        FROM besin_degerlendirmeleri b
        JOIN mahsuller m ON m.mahsul_id=b.mahsul_id
        LEFT JOIN tarlalar t ON t.tarla_id=b.tarla_id AND t.kullanici_id=b.kullanici_id
        WHERE b.kullanici_id=%s
    """

    @contextmanager
    def _imlec(self):
        with closing(baglanti_olustur()) as db, db:
            with db.cursor(cursor_factory=RealDictCursor) as cur:
                yield cur

    @staticmethod
    def _duzenle(row):
        if row is None:
            return None
        return {**row, "olusturma_tarihi":row["olusturma_tarihi"].isoformat()}

    def kaydet(self, kullanici_id, tarla_id, mahsul_id, sonuc):
        with self._imlec() as c:
            c.execute("""SELECT t.tarla_id, m.mahsul_kodu FROM tarlalar t
                JOIN mahsuller m ON m.mahsul_id=t.mahsul_id
                WHERE t.kullanici_id=%s AND t.tarla_id=%s AND t.mahsul_id=%s
                AND t.aktif AND m.aktif FOR SHARE OF t,m""",
                (kullanici_id,tarla_id,mahsul_id))
            tarla = c.fetchone()
            if tarla is None:
                return None
            ek = bahce_karsilastir(tarla["mahsul_kodu"], sonuc)
            sonuc = {**sonuc, "oneri_metni": sonuc["oneri_metni"] + "\n\nMahsul karşılaştırması\n" + ek}
            c.execute("""INSERT INTO besin_degerlendirmeleri
                (kullanici_id,tarla_id,mahsul_id,azot,fosfor,potasyum,
                 azot_durumu,fosfor_durumu,potasyum_durumu,oneri_metni)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s) RETURNING degerlendirme_id""",
                (kullanici_id,tarla_id,mahsul_id,sonuc["azot"],sonuc["fosfor"],
                 sonuc["potasyum"],sonuc["azot_durumu"],sonuc["fosfor_durumu"],
                 sonuc["potasyum_durumu"],sonuc["oneri_metni"]))
            no=c.fetchone()["degerlendirme_id"]
            c.execute(self.SEC+" AND b.degerlendirme_id=%s",(kullanici_id,no))
            return self._duzenle(c.fetchone())

    def gecmis(self, kullanici_id, tarla_id=None):
        sql=self.SEC
        args=[kullanici_id]
        if tarla_id is not None:
            sql+=" AND b.tarla_id=%s"
            args.append(tarla_id)
        with self._imlec() as c:
            c.execute(sql+" ORDER BY b.olusturma_tarihi DESC,b.degerlendirme_id DESC",args)
            return [self._duzenle(row) for row in c.fetchall()]

    def detay(self,kullanici_id,no):
        with self._imlec() as c:
            c.execute(self.SEC+" AND b.degerlendirme_id=%s",(kullanici_id,no))
            return self._duzenle(c.fetchone())
