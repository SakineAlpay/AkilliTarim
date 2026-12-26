from contextlib import closing
from flask import Blueprint, request, current_app
from psycopg2 import Error
from psycopg2.errors import UniqueViolation
from psycopg2.extras import RealDictCursor
from database.baglanti import baglanti_olustur
from middleware.yetkilendirme import yetki_gerekli
import re
from pathlib import Path
from uuid import uuid4
from io import BytesIO
from base64 import b64decode
from PIL import Image, ImageOps


def fotograf_yaz(metin):
    if not isinstance(metin, str) or len(metin) > 6990508:
        raise ValueError()
    try:
        ham = b64decode(metin, validate=True)
        if len(ham) > 5242880:
            raise ValueError()
        with Image.open(BytesIO(ham), formats=["JPEG","PNG","WEBP"]) as resim:
            if resim.width * resim.height > 16000000 or getattr(resim, 'is_animated', False):
                raise ValueError()
            resim.thumbnail((1200,1200))
            temiz = ImageOps.exif_transpose(resim).convert("RGB")
            temiz.info.clear()
            cikti = BytesIO()
            temiz.save(cikti, format="JPEG", quality=86)
    except (Image.DecompressionBombError, OSError, SyntaxError, OverflowError) as exc:
        raise ValueError() from exc
    klasor = Path(current_app.static_folder) / "mahsuller"
    klasor.mkdir(parents=True, exist_ok=True)
    hedef = klasor / (uuid4().hex + ".jpg")
    try:
        hedef.write_bytes(cikti.getvalue())
    except OSError:
        hedef.unlink(missing_ok=True)
        raise
    return hedef



def normal(ad):
    return ad.translate(str.maketrans("Iİ", "ıi")).lower()


def kaydet(kimlik, veri):
    with closing(baglanti_olustur()) as db, db, db.cursor(cursor_factory=RealDictCursor) as c:
        if veri is None:
            c.execute("SELECT * FROM mahsuller ORDER BY mahsul_adi, mahsul_id")
            return c.fetchall(), 200
        c.execute("LOCK TABLE mahsuller IN SHARE ROW EXCLUSIVE MODE")
        c.execute("SELECT mahsul_id, mahsul_adi FROM mahsuller")
        if any(r["mahsul_id"] != kimlik and normal(r["mahsul_adi"]) == normal(veri["mahsul_adi"])
               for r in c.fetchall()):
            return {"mesaj": "Bu mahsul adı zaten kayıtlı."}, 409
        if kimlik is None:
            c.execute("""INSERT INTO mahsuller (mahsul_kodu, mahsul_adi, aciklama, gorsel_yolu)
                         VALUES (%(mahsul_kodu)s, %(mahsul_adi)s, %(aciklama)s, %(gorsel_yolu)s)
                         RETURNING *""", {"gorsel_yolu":"assets/images/tarim.jpg", **veri})
            return c.fetchone(), 201
        c.execute("""UPDATE mahsuller SET mahsul_adi=%s, aciklama=%s, gorsel_yolu=COALESCE(%s,gorsel_yolu)
                     WHERE mahsul_id=%s RETURNING *""",
                  (veri["mahsul_adi"], veri["aciklama"], veri.get("gorsel_yolu"), kimlik))
        satir = c.fetchone()
        return (satir, 200) if satir else ({"mesaj": "Mahsul bulunamadı."}, 404)


def katalog_olustur(siniflar):
    bp = Blueprint("katalog", __name__, url_prefix="/api/admin/mahsuller")
    kodlar = set(siniflar)

    @bp.route("", methods=["GET", "POST"])
    @bp.put("/<int:kimlik>")
    @yetki_gerekli("ADMIN")
    def katalog(kimlik=None):
        veri = None
        foto = None
        if request.method in ("POST", "PUT"):
            if request.content_length is None or request.content_length > 7100000:
                return {"mesaj":"İstek çok büyük veya boyutu belirsiz."}, 413
            veri = request.get_json(silent=True)
            if isinstance(veri, dict):
                foto = veri.pop("fotograf", None)
            alanlar = {"mahsul_adi", "aciklama"}
            if kimlik is None:
                alanlar.add("mahsul_kodu")
            if not isinstance(veri, dict) or set(veri) - alanlar or any(
                    not isinstance(v, str) or "\x00" in v for v in veri.values()):
                return {"mesaj": "Geçersiz alan veya veri türü."}, 400
            ad = " ".join(veri.get("mahsul_adi", "").split())
            bilgi = veri.get("aciklama", "").strip()
            if not 1 <= len(ad) <= 100 or len(bilgi) > 2000:
                return {"mesaj": "Ad 1–100, açıklama en fazla 2000 karakter olmalı."}, 400
            veri.update(mahsul_adi=ad, aciklama=bilgi)
            if kimlik is None:
                kod = veri.get("mahsul_kodu", "").strip().lower()
                if not re.fullmatch("[a-z][a-z0-9_]{0,49}", kod):
                    return {"mesaj": "Kod harfle başlamalı ve yalnızca a-z, 0-9 veya _ içermeli."}, 400
                veri["mahsul_kodu"] = kod
        hedef = None
        tamam = False
        try:
            if foto is not None:
                hedef = fotograf_yaz(foto)
                veri["gorsel_yolu"] = "/static/mahsuller/" + hedef.name
            sonuc, durum = kaydet(kimlik, veri)
            tamam = durum < 400
        except ValueError:
            return {"mesaj":"En fazla 5 MB ve 16 megapiksel JPEG, PNG veya WebP seçin."}, 400
        except OSError:
            return {"mesaj":"Fotoğraf sunucuya kaydedilemedi."}, 503
        except UniqueViolation:
            return {"mesaj": "Mahsul kodu zaten kayıtlı."}, 409
        except (Error, ConnectionError):
            current_app.logger.exception("Mahsul işlemi başarısız")
            return {"mesaj": "Veritabanı işlemi tamamlanamadı."}, 503
        finally:
            if hedef and not tamam:
                hedef.unlink(missing_ok=True)
        if durum >= 400:
            return sonuc, durum
        def sun(r):
            return dict(r, model_destegi=r["mahsul_kodu"] in kodlar)
        if veri is not None:
            return {"mahsul": sun(sonuc)}, durum
        ara = normal(request.args.get("q", "").strip())
        filtre = request.args.get("model")
        if filtre not in (None, "1", "0"):
            return {"mesaj": "Model filtresi 1 veya 0 olmalı."}, 400
        return {"mahsuller": [sun(r) for r in sonuc
                if (ara in normal(r["mahsul_adi"]) or ara in r["mahsul_kodu"])
                and (filtre is None or (r["mahsul_kodu"] in kodlar) == (filtre == "1"))]}
    return bp
