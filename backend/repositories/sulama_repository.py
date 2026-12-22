from contextlib import closing, contextmanager
from datetime import date
from decimal import Decimal
from psycopg2.extras import RealDictCursor
from database.baglanti import baglanti_olustur


class SulamaRepository:
    @contextmanager
    def _imlec(self):
        with closing(baglanti_olustur()) as db, db:
            with db.cursor(cursor_factory=RealDictCursor) as cur:
                yield cur

    @staticmethod
    def _json(row):
        return {k: v.isoformat() if isinstance(v, date) else
                format(v, ".2f") if isinstance(v, Decimal) else v
                for k, v in row.items()}

    def tarla(self, k, t):
        with self._imlec() as c:
            c.execute("""SELECT tarla_id, mahsul_id, alan_dekar, il, ilce
                FROM tarlalar WHERE kullanici_id=%s AND tarla_id=%s AND aktif""", (k,t))
            return c.fetchone()

    def ekle(self, k, tarla, veri):
        with self._imlec() as c:
            # Hava isteği sırasında tarlanın değişmediğini tekrar kontrol et.
            c.execute("""SELECT tarla_id, mahsul_id, alan_dekar, il, ilce
                FROM tarlalar WHERE kullanici_id=%s AND tarla_id=%s AND aktif
                FOR SHARE""", (k,tarla["tarla_id"]))
            if c.fetchone() != tarla:
                return None
            c.execute("""INSERT INTO sulama_planlari
                (kullanici_id,tarla_id,mahsul_id,toprak_nemi,sicaklik,beklenen_yagis,
                 sulama_gerekli,onerilen_su_litre,planlanan_tarih,oneri_metni)
                VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s) RETURNING *""",
                (k,tarla["tarla_id"],tarla["mahsul_id"],veri["toprak_nemi"],
                 veri["sicaklik"],veri["beklenen_yagis"],veri["sulama_gerekli"],
                 veri["onerilen_su_litre"],veri["planlanan_tarih"],veri["oneri_metni"]))
            return self._json(c.fetchone())

    def liste(self, k):
        with self._imlec() as c:
            c.execute("""SELECT p.*, t.tarla_adi, m.mahsul_adi FROM sulama_planlari p
                JOIN tarlalar t ON p.tarla_id=t.tarla_id AND p.kullanici_id=t.kullanici_id
                JOIN mahsuller m ON p.mahsul_id=m.mahsul_id WHERE p.kullanici_id=%s
                ORDER BY p.planlanan_tarih DESC,p.plan_id DESC""", (k,))
            return [self._json(row) for row in c.fetchall()]

    def durum(self, k, plan_id, durum):
        if durum not in ("tamamlandi","iptal_edildi"):
            raise ValueError("Geçersiz durum.")
        with self._imlec() as c:
            c.execute("""UPDATE sulama_planlari SET durum=%s,guncelleme_tarihi=NOW()
                WHERE kullanici_id=%s AND plan_id=%s AND durum='planlandi'
                RETURNING *""", (durum,k,plan_id))
            row = c.fetchone()
            return self._json(row) if row else None
