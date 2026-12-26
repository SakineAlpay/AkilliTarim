from contextlib import closing, contextmanager
from psycopg2.extras import RealDictCursor
from database.baglanti import baglanti_olustur

# Türkiye takvimine göre bitiş günü dahildir.
BUGUN = "(CURRENT_TIMESTAMP AT TIME ZONE 'Europe/Istanbul')::date"
ALAN = "u.id,u.baslik,u.mesaj,u.il,u.ilce,u.seviye,u.bitis::text,u.surum"
HEDEF = f"""
    u.bitis >= {BUGUN}
    AND EXISTS (
        SELECT 1 FROM tarlalar t JOIN kullanicilar k USING(kullanici_id)
        WHERE t.kullanici_id=%s AND t.aktif AND k.aktif AND k.bildirim_izni
        AND translate(trim(t.il),'IİıŞşÇçĞğÜüÖöABCDEFGHIJKLMNOPQRSTUVWXYZ',
          'iiissccgguuooabcdefghijklmnopqrstuvwxyz') =
            translate(u.il,'IİıŞşÇçĞğÜüÖöABCDEFGHIJKLMNOPQRSTUVWXYZ',
          'iiissccgguuooabcdefghijklmnopqrstuvwxyz')
        AND (u.ilce IS NULL OR
            translate(trim(t.ilce),'IİıŞşÇçĞğÜüÖöABCDEFGHIJKLMNOPQRSTUVWXYZ',
          'iiissccgguuooabcdefghijklmnopqrstuvwxyz') =
            translate(u.ilce,'IİıŞşÇçĞğÜüÖöABCDEFGHIJKLMNOPQRSTUVWXYZ',
          'iiissccgguuooabcdefghijklmnopqrstuvwxyz'))
    )
"""


class BolgeRepository:
    @contextmanager
    def imlec(self):
        with closing(baglanti_olustur()) as db, db:
            with db.cursor(cursor_factory=RealDictCursor) as c:
                yield c

    def liste(self, k=None):
        with self.imlec() as c:
            if k is None:
                c.execute(f"""SELECT {ALAN}, u.bitis >= {BUGUN} AS aktif
                    FROM bolge_uyarilari u ORDER BY aktif DESC,guncelleme DESC,id DESC""")
            else:
                c.execute(f"""SELECT {ALAN}, COALESCE(o.surum=u.surum,false) AS okundu
                    FROM bolge_uyarilari u LEFT JOIN bolge_okumalari o
                    ON o.uyari_id=u.id AND o.kullanici_id=%s
                    WHERE {HEDEF} ORDER BY okundu,u.guncelleme DESC,u.id DESC""",(k,k))
            return [dict(r) for r in c.fetchall()]

    def kaydet(self, k, v, no=None):
        with self.imlec() as c:
            args=(k,v["il"],v["ilce"],v["seviye"],v["baslik"],v["mesaj"],v["bitis"])
            if no is None:
                c.execute("""INSERT INTO bolge_uyarilari(admin_id,il,ilce,seviye,baslik,mesaj,bitis)
                    VALUES (%s,%s,%s,%s,%s,%s,%s) RETURNING id""",args)
            else:
                c.execute("""UPDATE bolge_uyarilari SET admin_id=%s,il=%s,ilce=%s,seviye=%s,
                    baslik=%s,mesaj=%s,bitis=%s,surum=surum+1,guncelleme=now()
                    WHERE id=%s AND surum=%s RETURNING id""",args+(no,v["surum"]))
            row=c.fetchone()
            return row and row["id"]

    def sil(self, no, surum):
        with self.imlec() as c:
            c.execute("DELETE FROM bolge_uyarilari WHERE id=%s AND surum=%s",(no,surum))
            return c.rowcount==1

    def oku(self, k, no, surum):
        with self.imlec() as c:
            c.execute(f"""INSERT INTO bolge_okumalari(uyari_id,kullanici_id,surum)
                SELECT u.id,%s,u.surum FROM bolge_uyarilari u
                WHERE u.id=%s AND u.surum=%s AND {HEDEF}
                ON CONFLICT(uyari_id,kullanici_id) DO UPDATE SET surum=excluded.surum""",
                (k,no,surum,k))
            return c.rowcount==1
