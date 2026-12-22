from contextlib import closing, contextmanager
from datetime import date
from psycopg2.extras import RealDictCursor
from database.baglanti import baglanti_olustur


class DanismanlikRepository:
    MUHENDIS = """
        SELECT k.kullanici_id AS muhendis_id,k.ad,k.soyad,m.uzmanlik_alani
        FROM kullanicilar k JOIN roller r ON r.rol_id=k.rol_id
        JOIN ziraat_muhendisleri m ON m.kullanici_id=k.kullanici_id
        WHERE k.aktif AND r.rol_kodu='MUHENDIS' AND m.onay_durumu='onaylandi'
    """

    @contextmanager
    def _imlec(self):
        with closing(baglanti_olustur()) as db, db:
            with db.cursor(cursor_factory=RealDictCursor) as c:
                yield c

    @staticmethod
    def _json(row):
        return {k:v.isoformat() if isinstance(v,date) else v for k,v in row.items()}

    @staticmethod
    def _bildir(c,k,baslik,mesaj,tur="danismanlik"):
        c.execute("""INSERT INTO bildirimler(kullanici_id,baslik,mesaj,bildirim_turu)
            SELECT kullanici_id,%s,%s,%s FROM kullanicilar
            WHERE kullanici_id=%s AND aktif AND bildirim_izni""",(baslik,mesaj,tur,k))

    def muhendisler(self):
        with self._imlec() as c:
            c.execute(self.MUHENDIS+" ORDER BY k.ad,k.soyad,k.kullanici_id")
            return [dict(r) for r in c.fetchall()]

    def olustur(self,ciftci,muhendis,baslik,aciklama,analiz_id=None):
        with self._imlec() as c:
            c.execute(self.MUHENDIS+" AND k.kullanici_id=%s FOR SHARE OF k,m",(muhendis,))
            if not c.fetchone():
                raise ValueError("Aktif ve onaylı bir mühendis seçin.")
            if analiz_id is not None:
                c.execute("""SELECT 1 FROM toprak_analizleri
                    WHERE analiz_id=%s AND kullanici_id=%s FOR SHARE""",(analiz_id,ciftci))
                if not c.fetchone():
                    raise ValueError("Analiz bulunamadı.")
            c.execute("""INSERT INTO danismanlik_talepleri
                (ciftci_id,muhendis_id,baslik,aciklama,analiz_id)
                VALUES (%s,%s,%s,%s,%s) RETURNING talep_id""",
                (ciftci,muhendis,baslik,aciklama,analiz_id))
            no=c.fetchone()["talep_id"]
            self._bildir(c,muhendis,"Yeni danışmanlık talebi",baslik)
            return no

    def liste(self,k,rol,no=None):
        alan={"CIFTCI":"d.ciftci_id","MUHENDIS":"d.muhendis_id"}.get(rol)
        if not alan:
            raise ValueError("Geçersiz rol.")
        sql="""SELECT d.*, concat_ws(' ',f.ad,f.soyad) AS ciftci_adi,
            concat_ws(' ',m.ad,m.soyad) AS muhendis_adi,
            u.tavsiye_id,u.baslik AS tavsiye_basligi,u.tavsiye_metni
            FROM danismanlik_talepleri d
            JOIN kullanicilar f ON f.kullanici_id=d.ciftci_id
            JOIN kullanicilar m ON m.kullanici_id=d.muhendis_id
            LEFT JOIN uzman_tavsiyeleri u ON u.talep_id=d.talep_id
                AND u.muhendis_id=d.muhendis_id
            WHERE """+alan+"=%s"
        args=[k]
        if no is not None:
            sql+=" AND d.talep_id=%s"
            args.append(no)
        with self._imlec() as c:
            c.execute(sql+" ORDER BY d.guncelleme_tarihi DESC,d.talep_id DESC",args)
            return [self._json(r) for r in c.fetchall()]

    def analiz(self,muhendis,no):
        with self._imlec() as c:
            c.execute("""SELECT a.analiz_id,a.azot,a.fosfor,a.potasyum,a.sicaklik,
                a.nem,a.ph,a.yagis,a.analiz_tarihi,a.analiz_turu
                FROM danismanlik_talepleri d JOIN toprak_analizleri a
                ON a.analiz_id=d.analiz_id AND a.kullanici_id=d.ciftci_id
                WHERE d.muhendis_id=%s AND d.talep_id=%s
                AND d.durum IN ('kabul_edildi','tamamlandi')""",(muhendis,no))
            r=c.fetchone()
            return self._json(r) if r else None

    def karar(self,muhendis,no,kabul,neden=None):
        if type(kabul) is not bool or (not kabul and (not isinstance(neden,str) or not neden.strip())):
            raise ValueError("Ret nedeni zorunludur.")
        durum="kabul_edildi" if kabul else "reddedildi"
        with self._imlec() as c:
            c.execute("""UPDATE danismanlik_talepleri SET durum=%s,red_nedeni=%s,
                guncelleme_tarihi=NOW() WHERE muhendis_id=%s AND talep_id=%s
                AND durum='bekliyor' RETURNING ciftci_id,baslik""",
                (durum,None if kabul else neden.strip(),muhendis,no))
            r=c.fetchone()
            if not r:
                return False
            self._bildir(c,r["ciftci_id"],"Talep kabul edildi" if kabul else "Talep reddedildi",r["baslik"])
            return True

    def iptal(self,ciftci,no):
        with self._imlec() as c:
            c.execute("""UPDATE danismanlik_talepleri SET durum='iptal_edildi',
                guncelleme_tarihi=NOW() WHERE ciftci_id=%s AND talep_id=%s
                AND durum='bekliyor' RETURNING muhendis_id,baslik""",(ciftci,no))
            r=c.fetchone()
            if not r:
                return False
            self._bildir(c,r["muhendis_id"],"Talep iptal edildi",r["baslik"])
            return True

    def yanitla(self,muhendis,no,baslik,metin):
        with self._imlec() as c:
            c.execute("""UPDATE danismanlik_talepleri SET durum='tamamlandi',
                guncelleme_tarihi=NOW() WHERE muhendis_id=%s AND talep_id=%s
                AND durum='kabul_edildi' RETURNING ciftci_id""",(muhendis,no))
            r=c.fetchone()
            if not r:
                return False
            c.execute("""INSERT INTO uzman_tavsiyeleri
                (talep_id,muhendis_id,baslik,tavsiye_metni) VALUES (%s,%s,%s,%s)""",
                (no,muhendis,baslik,metin))
            self._bildir(c,r["ciftci_id"],"Uzman tavsiyesi geldi",baslik,"uzman_tavsiyesi")
            return True

    _izin = '''b.kullanici_id=%s AND b.bildirim_turu IN ('danismanlik','uzman_tavsiyesi')
        AND EXISTS (SELECT 1 FROM kullanicilar k WHERE k.kullanici_id=b.kullanici_id
                    AND k.aktif AND k.bildirim_izni)'''

    def bildirimler(self, k):
        with self._imlec() as c:
            c.execute('''SELECT bildirim_id,baslik,mesaj,okundu,olusturma_tarihi
                FROM bildirimler b WHERE ''' + self._izin + '''
                ORDER BY okundu, olusturma_tarihi DESC, bildirim_id DESC LIMIT 100''',(k,))
            return [self._json(row) for row in c.fetchall()]

    def oku(self,k,no):
        with self._imlec() as c:
            c.execute('''UPDATE bildirimler b SET okundu=true,
                okunma_tarihi=COALESCE(okunma_tarihi,CURRENT_TIMESTAMP)
                WHERE ''' + self._izin + ' AND b.bildirim_id=%s RETURNING bildirim_id',(k,no))
            return c.fetchone() is not None
