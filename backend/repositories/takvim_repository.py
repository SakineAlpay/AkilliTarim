from contextlib import closing, contextmanager
from datetime import date

from psycopg2.extras import RealDictCursor
from database.baglanti import baglanti_olustur


class GecersizTarlaHatasi(ValueError):
    pass


class TakvimRepository:
    SEC = """
        SELECT e.*, t.tarla_adi,
               (NOT e.tamamlandi AND COALESCE(e.bitis_tarihi, e.baslangic_tarihi)
                < (CURRENT_TIMESTAMP AT TIME ZONE 'Europe/Istanbul')::date) AS gecikti
        FROM tarim_takvimi e
        LEFT JOIN tarlalar t ON t.tarla_id=e.tarla_id
            AND t.kullanici_id=e.kullanici_id AND t.aktif
        WHERE e.kullanici_id=%(k)s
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
        return {k: v.isoformat() if isinstance(v, date) else v
                for k, v in row.items()}

    def etkinlikleri_getir(self, kullanici_id, baslangic=None, bitis=None):
        """İki sınır da dahil. Önceki ay başlayıp devam eden işler de gelir."""
        sql = self.SEC
        p = {"k": kullanici_id}
        if baslangic is not None:
            sql += " AND COALESCE(e.bitis_tarihi,e.baslangic_tarihi)>=%(ilk)s"
            p["ilk"] = baslangic
        if bitis is not None:
            sql += " AND e.baslangic_tarihi<=%(son)s"
            p["son"] = bitis
        with self._imlec() as cur:
            cur.execute(sql + " ORDER BY e.baslangic_tarihi,e.etkinlik_id", p)
            return [self._duzenle(r) for r in cur.fetchall()]

    def etkinlik_getir(self, etkinlik_id, kullanici_id):
        with self._imlec() as cur:
            cur.execute(self.SEC + " AND e.etkinlik_id=%(id)s",
                        {"k": kullanici_id, "id": etkinlik_id})
            return self._duzenle(cur.fetchone())

    @staticmethod
    def _alanlar(cur, k, veri):
        tarla = veri.get("tarla_id")
        if tarla is not None:
            cur.execute("""SELECT 1 FROM tarlalar WHERE tarla_id=%s
                           AND kullanici_id=%s AND aktif FOR SHARE""", (tarla, k))
            if cur.fetchone() is None:
                raise GecersizTarlaHatasi("Bu kullanıcıya ait aktif tarla bulunamadı.")
        return (tarla, veri["baslik"], veri["etkinlik_turu"], veri.get("aciklama"),
                veri["baslangic_tarihi"], veri.get("bitis_tarihi"),
                veri.get("hatirlatma_aktif", False), veri.get("hatirlatma_zamani"))

    def etkinlik_ekle(self, kullanici_id, veri):
        with self._imlec() as cur:
            alanlar = self._alanlar(cur, kullanici_id, veri)
            cur.execute("""INSERT INTO tarim_takvimi
                (tarla_id,baslik,etkinlik_turu,aciklama,baslangic_tarihi,
                 bitis_tarihi,hatirlatma_aktif,hatirlatma_zamani,kullanici_id)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s) RETURNING etkinlik_id""",
                        alanlar + (kullanici_id,))
            return cur.fetchone()["etkinlik_id"]

    def etkinlik_guncelle(self, etkinlik_id, kullanici_id, veri):
        with self._imlec() as cur:
            ids = (etkinlik_id, kullanici_id)
            cur.execute("""SELECT * FROM tarim_takvimi WHERE etkinlik_id=%s
                           AND kullanici_id=%s FOR UPDATE""", ids)
            eski = cur.fetchone()
            if eski is None:
                return False
            alanlar = self._alanlar(cur, kullanici_id, {**eski, **veri})
            cur.execute("""UPDATE tarim_takvimi SET tarla_id=%s, baslik=%s,
                etkinlik_turu=%s, aciklama=%s, baslangic_tarihi=%s, bitis_tarihi=%s,
                hatirlatma_aktif=%s, hatirlatma_zamani=%s, guncelleme_tarihi=NOW()
                WHERE etkinlik_id=%s AND kullanici_id=%s""", alanlar + ids)
            return cur.rowcount == 1

    def durum_guncelle(self, etkinlik_id, kullanici_id, tamamlandi):
        with self._imlec() as cur:
            cur.execute("""UPDATE tarim_takvimi SET tamamlandi=%s, guncelleme_tarihi=NOW()
                           WHERE etkinlik_id=%s AND kullanici_id=%s""",
                        (tamamlandi, etkinlik_id, kullanici_id))
            return cur.rowcount == 1

    def etkinlik_sil(self, etkinlik_id, kullanici_id):
        with self._imlec() as cur:
            cur.execute("""DELETE FROM tarim_takvimi
                           WHERE etkinlik_id=%s AND kullanici_id=%s""",
                        (etkinlik_id, kullanici_id))
            return cur.rowcount == 1
