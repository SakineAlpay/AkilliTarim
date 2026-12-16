--
-- PostgreSQL database dump
--

\restrict K97aYrHwm4KxOm1D9YEOQw8G7FvLBzEwSFl1rsAHV9dG1gagR5JyG79aUfGTHLj

-- Dumped from database version 15.14
-- Dumped by pg_dump version 15.14

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: besin_degerlendirmeleri; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.besin_degerlendirmeleri (
    degerlendirme_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    mahsul_id integer NOT NULL,
    azot double precision NOT NULL,
    fosfor double precision NOT NULL,
    potasyum double precision NOT NULL,
    azot_durumu character varying(10) NOT NULL,
    fosfor_durumu character varying(10) NOT NULL,
    potasyum_durumu character varying(10) NOT NULL,
    oneri_metni text NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT besin_degerlendirmeleri_azot_check CHECK (((azot >= (0)::double precision) AND (azot < 'Infinity'::double precision))),
    CONSTRAINT besin_degerlendirmeleri_azot_durumu_check CHECK (((azot_durumu)::text = ANY ((ARRAY['dusuk'::character varying, 'yeterli'::character varying, 'yuksek'::character varying])::text[]))),
    CONSTRAINT besin_degerlendirmeleri_fosfor_check CHECK (((fosfor >= (0)::double precision) AND (fosfor < 'Infinity'::double precision))),
    CONSTRAINT besin_degerlendirmeleri_fosfor_durumu_check CHECK (((fosfor_durumu)::text = ANY ((ARRAY['dusuk'::character varying, 'yeterli'::character varying, 'yuksek'::character varying])::text[]))),
    CONSTRAINT besin_degerlendirmeleri_potasyum_check CHECK (((potasyum >= (0)::double precision) AND (potasyum < 'Infinity'::double precision))),
    CONSTRAINT besin_degerlendirmeleri_potasyum_durumu_check CHECK (((potasyum_durumu)::text = ANY ((ARRAY['dusuk'::character varying, 'yeterli'::character varying, 'yuksek'::character varying])::text[])))
);


--
-- Name: besin_degerlendirmeleri_degerlendirme_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.besin_degerlendirmeleri ALTER COLUMN degerlendirme_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.besin_degerlendirmeleri_degerlendirme_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: bildirimler; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bildirimler (
    bildirim_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    baslik character varying(150) NOT NULL,
    mesaj text NOT NULL,
    bildirim_turu character varying(30) NOT NULL,
    okundu boolean DEFAULT false NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    okunma_tarihi timestamp with time zone,
    CONSTRAINT bildirimler_bildirim_turu_check CHECK (((bildirim_turu)::text = ANY ((ARRAY['sistem'::character varying, 'danismanlik'::character varying, 'uzman_tavsiyesi'::character varying, 'muhendis_onayi'::character varying, 'mahsul_rehberi'::character varying, 'tarim_takvimi'::character varying, 'tarimsal_uyari'::character varying, 'sulama'::character varying])::text[]))),
    CONSTRAINT bildirimler_check CHECK ((((okundu = true) AND (okunma_tarihi IS NOT NULL)) OR ((okundu = false) AND (okunma_tarihi IS NULL))))
);


--
-- Name: bildirimler_bildirim_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.bildirimler ALTER COLUMN bildirim_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.bildirimler_bildirim_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: ciftciler; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ciftciler (
    kullanici_id integer NOT NULL,
    il character varying(50) NOT NULL,
    ilce character varying(50) NOT NULL
);


--
-- Name: danismanlik_talepleri; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.danismanlik_talepleri (
    talep_id integer NOT NULL,
    ciftci_id integer NOT NULL,
    muhendis_id integer NOT NULL,
    analiz_id integer,
    baslik character varying(150) NOT NULL,
    aciklama text NOT NULL,
    durum character varying(20) DEFAULT 'bekliyor'::character varying NOT NULL,
    red_nedeni text,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT danismanlik_talepleri_check CHECK ((((durum)::text <> 'reddedildi'::text) OR ((red_nedeni IS NOT NULL) AND (length(TRIM(BOTH FROM red_nedeni)) > 0)))),
    CONSTRAINT danismanlik_talepleri_durum_check CHECK (((durum)::text = ANY ((ARRAY['bekliyor'::character varying, 'kabul_edildi'::character varying, 'reddedildi'::character varying, 'tamamlandi'::character varying, 'iptal_edildi'::character varying])::text[])))
);


--
-- Name: danismanlik_talepleri_talep_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.danismanlik_talepleri ALTER COLUMN talep_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.danismanlik_talepleri_talep_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: gelir_gider; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.gelir_gider (
    kayit_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    islem_turu character varying(10) NOT NULL,
    kategori character varying(30) NOT NULL,
    tutar numeric(14,2) NOT NULL,
    aciklama text,
    islem_tarihi date NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT gelir_gider_check CHECK (((((islem_turu)::text = 'gelir'::text) AND ((kategori)::text = ANY ((ARRAY['mahsul_satisi'::character varying, 'devlet_destegi'::character varying, 'diger_gelir'::character varying])::text[]))) OR (((islem_turu)::text = 'gider'::text) AND ((kategori)::text = ANY ((ARRAY['tohum'::character varying, 'gubre'::character varying, 'ilac'::character varying, 'sulama'::character varying, 'yakit'::character varying, 'iscilik'::character varying, 'ekipman'::character varying, 'diger_gider'::character varying])::text[]))))),
    CONSTRAINT gelir_gider_islem_turu_check CHECK (((islem_turu)::text = ANY ((ARRAY['gelir'::character varying, 'gider'::character varying])::text[]))),
    CONSTRAINT gelir_gider_tutar_check CHECK (((tutar > (0)::numeric) AND (tutar <> 'NaN'::numeric)))
);


--
-- Name: gelir_gider_kayit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.gelir_gider ALTER COLUMN kayit_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.gelir_gider_kayit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: iptal_edilen_tokenlar; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.iptal_edilen_tokenlar (
    iptal_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    jti character varying(36) NOT NULL,
    iptal_nedeni character varying(30) NOT NULL,
    iptal_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sona_erme_tarihi timestamp with time zone NOT NULL,
    CONSTRAINT iptal_edilen_tokenlar_iptal_nedeni_check CHECK (((iptal_nedeni)::text = ANY ((ARRAY['cikis'::character varying, 'guvenlik'::character varying, 'sifre_degisikligi'::character varying])::text[])))
);


--
-- Name: iptal_edilen_tokenlar_iptal_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.iptal_edilen_tokenlar ALTER COLUMN iptal_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.iptal_edilen_tokenlar_iptal_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: kullanicilar; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kullanicilar (
    kullanici_id integer NOT NULL,
    ad character varying(50) NOT NULL,
    soyad character varying(50) NOT NULL,
    eposta character varying(150) NOT NULL,
    sifre_hash text NOT NULL,
    telefon character varying(20) NOT NULL,
    aktif boolean DEFAULT true NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    rol_id integer NOT NULL,
    bildirim_izni boolean DEFAULT true NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    token_surumu integer DEFAULT 1 NOT NULL,
    CONSTRAINT kullanicilar_token_surumu_check CHECK ((token_surumu > 0))
);


--
-- Name: kullanicilar_kullanici_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.kullanicilar ALTER COLUMN kullanici_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.kullanicilar_kullanici_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: mahsul_degerlendirmeleri; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mahsul_degerlendirmeleri (
    degerlendirme_id integer NOT NULL,
    analiz_id integer NOT NULL,
    secilen_mahsul_id integer NOT NULL,
    model_skoru numeric(5,2) NOT NULL,
    durum character varying(20) NOT NULL,
    uyari boolean DEFAULT false NOT NULL,
    mesaj text NOT NULL,
    CONSTRAINT mahsul_degerlendirmeleri_durum_check CHECK (((durum)::text = ANY ((ARRAY['yuksek'::character varying, 'orta'::character varying, 'dusuk'::character varying])::text[]))),
    CONSTRAINT mahsul_degerlendirmeleri_model_skoru_check CHECK (((model_skoru >= (0)::numeric) AND (model_skoru <= (100)::numeric)))
);


--
-- Name: mahsul_degerlendirmeleri_degerlendirme_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.mahsul_degerlendirmeleri ALTER COLUMN degerlendirme_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.mahsul_degerlendirmeleri_degerlendirme_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: mahsul_onerileri; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mahsul_onerileri (
    oneri_id integer NOT NULL,
    analiz_id integer NOT NULL,
    mahsul_id integer NOT NULL,
    skor numeric(5,2) NOT NULL,
    sira integer NOT NULL,
    CONSTRAINT mahsul_onerileri_sira_check CHECK ((sira > 0)),
    CONSTRAINT mahsul_onerileri_skor_check CHECK (((skor >= (0)::numeric) AND (skor <= (100)::numeric)))
);


--
-- Name: mahsul_onerileri_oneri_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.mahsul_onerileri ALTER COLUMN oneri_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.mahsul_onerileri_oneri_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: mahsul_rehberleri; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mahsul_rehberleri (
    rehber_id integer NOT NULL,
    mahsul_id integer NOT NULL,
    muhendis_id integer NOT NULL,
    baslik character varying(150) NOT NULL,
    ekim_bilgisi text NOT NULL,
    hasat_bilgisi text NOT NULL,
    sulama_bilgisi text NOT NULL,
    toprak_gereksinimi text NOT NULL,
    gubreleme_bilgisi text,
    hastalik_ve_zararlilar text,
    genel_aciklama text,
    kaynaklar text NOT NULL,
    onay_durumu character varying(20) DEFAULT 'taslak'::character varying NOT NULL,
    onaylayan_id integer,
    onay_tarihi timestamp with time zone,
    red_nedeni text,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT mahsul_rehberleri_check CHECK ((((onay_durumu)::text <> 'reddedildi'::text) OR ((red_nedeni IS NOT NULL) AND (length(TRIM(BOTH FROM red_nedeni)) > 0)))),
    CONSTRAINT mahsul_rehberleri_check1 CHECK ((((onay_durumu)::text <> ALL ((ARRAY['onaylandi'::character varying, 'reddedildi'::character varying])::text[])) OR ((onaylayan_id IS NOT NULL) AND (onay_tarihi IS NOT NULL)))),
    CONSTRAINT mahsul_rehberleri_onay_durumu_check CHECK (((onay_durumu)::text = ANY ((ARRAY['taslak'::character varying, 'bekliyor'::character varying, 'onaylandi'::character varying, 'reddedildi'::character varying])::text[])))
);


--
-- Name: mahsul_rehberleri_rehber_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.mahsul_rehberleri ALTER COLUMN rehber_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.mahsul_rehberleri_rehber_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: mahsuller; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.mahsuller (
    mahsul_id integer NOT NULL,
    mahsul_kodu character varying(50) NOT NULL,
    mahsul_adi character varying(100) NOT NULL,
    aciklama text,
    gorsel_yolu character varying(255) NOT NULL,
    aktif boolean DEFAULT true NOT NULL
);


--
-- Name: mahsuller_mahsul_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.mahsuller ALTER COLUMN mahsul_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.mahsuller_mahsul_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: roller; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roller (
    rol_id integer NOT NULL,
    rol_kodu character varying(20) NOT NULL,
    rol_adi character varying(50) NOT NULL,
    aciklama text,
    CONSTRAINT roller_rol_kodu_check CHECK (((rol_kodu)::text = ANY ((ARRAY['CIFTCI'::character varying, 'MUHENDIS'::character varying, 'ADMIN'::character varying])::text[])))
);


--
-- Name: roller_rol_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.roller ALTER COLUMN rol_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.roller_rol_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: sulama_planlari; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sulama_planlari (
    plan_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer NOT NULL,
    mahsul_id integer NOT NULL,
    toprak_nemi double precision NOT NULL,
    sicaklik double precision NOT NULL,
    beklenen_yagis double precision NOT NULL,
    sulama_gerekli boolean NOT NULL,
    onerilen_su_litre numeric(14,2) NOT NULL,
    planlanan_tarih date NOT NULL,
    oneri_metni text NOT NULL,
    durum character varying(20) DEFAULT 'planlandi'::character varying NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT sulama_planlari_beklenen_yagis_check CHECK (((beklenen_yagis >= (0)::double precision) AND (beklenen_yagis < 'Infinity'::double precision))),
    CONSTRAINT sulama_planlari_check CHECK (((sulama_gerekli = true) OR (onerilen_su_litre = (0)::numeric))),
    CONSTRAINT sulama_planlari_durum_check CHECK (((durum)::text = ANY ((ARRAY['planlandi'::character varying, 'tamamlandi'::character varying, 'iptal_edildi'::character varying])::text[]))),
    CONSTRAINT sulama_planlari_onerilen_su_litre_check CHECK (((onerilen_su_litre >= (0)::numeric) AND (onerilen_su_litre <> 'NaN'::numeric))),
    CONSTRAINT sulama_planlari_sicaklik_check CHECK (((sicaklik > '-Infinity'::double precision) AND (sicaklik < 'Infinity'::double precision))),
    CONSTRAINT sulama_planlari_toprak_nemi_check CHECK (((toprak_nemi >= (0)::double precision) AND (toprak_nemi <= (100)::double precision)))
);


--
-- Name: sulama_planlari_plan_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.sulama_planlari ALTER COLUMN plan_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.sulama_planlari_plan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tarim_takvimi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tarim_takvimi (
    etkinlik_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    baslik character varying(150) NOT NULL,
    etkinlik_turu character varying(30) NOT NULL,
    aciklama text,
    baslangic_tarihi date NOT NULL,
    bitis_tarihi date,
    tamamlandi boolean DEFAULT false NOT NULL,
    hatirlatma_aktif boolean DEFAULT false NOT NULL,
    hatirlatma_zamani timestamp with time zone,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT tarim_takvimi_check CHECK (((bitis_tarihi IS NULL) OR (bitis_tarihi >= baslangic_tarihi))),
    CONSTRAINT tarim_takvimi_check1 CHECK ((((hatirlatma_aktif = true) AND (hatirlatma_zamani IS NOT NULL)) OR ((hatirlatma_aktif = false) AND (hatirlatma_zamani IS NULL)))),
    CONSTRAINT tarim_takvimi_etkinlik_turu_check CHECK (((etkinlik_turu)::text = ANY ((ARRAY['ekim'::character varying, 'hasat'::character varying, 'sulama'::character varying, 'gubreleme'::character varying, 'ilaclama'::character varying, 'bakim'::character varying, 'diger'::character varying])::text[])))
);


--
-- Name: tarim_takvimi_etkinlik_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tarim_takvimi ALTER COLUMN etkinlik_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tarim_takvimi_etkinlik_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tarimsal_uyarilar; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tarimsal_uyarilar (
    uyari_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    uyari_turu character varying(30) NOT NULL,
    risk_seviyesi character varying(10) NOT NULL,
    il character varying(50) NOT NULL,
    ilce character varying(50),
    olculen_deger double precision NOT NULL,
    esik_deger double precision NOT NULL,
    birim character varying(20) NOT NULL,
    veri_kaynagi character varying(100) NOT NULL,
    baslik character varying(150) NOT NULL,
    mesaj text NOT NULL,
    baslangic_zamani timestamp with time zone NOT NULL,
    bitis_zamani timestamp with time zone NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT tarimsal_uyarilar_check CHECK ((bitis_zamani > baslangic_zamani)),
    CONSTRAINT tarimsal_uyarilar_esik_deger_check CHECK (((esik_deger > '-Infinity'::double precision) AND (esik_deger < 'Infinity'::double precision))),
    CONSTRAINT tarimsal_uyarilar_olculen_deger_check CHECK (((olculen_deger > '-Infinity'::double precision) AND (olculen_deger < 'Infinity'::double precision))),
    CONSTRAINT tarimsal_uyarilar_risk_seviyesi_check CHECK (((risk_seviyesi)::text = ANY ((ARRAY['dusuk'::character varying, 'orta'::character varying, 'yuksek'::character varying])::text[]))),
    CONSTRAINT tarimsal_uyarilar_uyari_turu_check CHECK (((uyari_turu)::text = ANY ((ARRAY['don'::character varying, 'yuksek_sicaklik'::character varying, 'yogun_yagis'::character varying])::text[])))
);


--
-- Name: tarimsal_uyarilar_uyari_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tarimsal_uyarilar ALTER COLUMN uyari_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tarimsal_uyarilar_uyari_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: tarlalar; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.tarlalar (
    tarla_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    mahsul_id integer,
    tarla_adi character varying(100) NOT NULL,
    il character varying(50) NOT NULL,
    ilce character varying(50),
    alan_dekar numeric(12,2) NOT NULL,
    aciklama text,
    aktif boolean DEFAULT true NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT tarlalar_alan_dekar_check CHECK ((alan_dekar > (0)::numeric))
);


--
-- Name: tarlalar_tarla_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.tarlalar ALTER COLUMN tarla_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.tarlalar_tarla_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: toprak_analizleri; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.toprak_analizleri (
    analiz_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    tarla_id integer,
    azot double precision NOT NULL,
    fosfor double precision NOT NULL,
    potasyum double precision NOT NULL,
    sicaklik double precision NOT NULL,
    nem double precision NOT NULL,
    ph double precision NOT NULL,
    yagis double precision NOT NULL,
    algoritma character varying(100) NOT NULL,
    analiz_turu character varying(30) NOT NULL,
    analiz_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT toprak_analizleri_analiz_turu_check CHECK (((analiz_turu)::text = ANY ((ARRAY['toprak_analizi'::character varying, 'mahsul_kontrolu'::character varying])::text[]))),
    CONSTRAINT toprak_analizleri_azot_check CHECK (((azot >= (0)::double precision) AND (azot < 'Infinity'::double precision))),
    CONSTRAINT toprak_analizleri_fosfor_check CHECK (((fosfor >= (0)::double precision) AND (fosfor < 'Infinity'::double precision))),
    CONSTRAINT toprak_analizleri_nem_check CHECK (((nem >= (0)::double precision) AND (nem <= (100)::double precision))),
    CONSTRAINT toprak_analizleri_ph_check CHECK (((ph >= (0)::double precision) AND (ph <= (14)::double precision))),
    CONSTRAINT toprak_analizleri_potasyum_check CHECK (((potasyum >= (0)::double precision) AND (potasyum < 'Infinity'::double precision))),
    CONSTRAINT toprak_analizleri_sicaklik_check CHECK (((sicaklik > '-Infinity'::double precision) AND (sicaklik < 'Infinity'::double precision))),
    CONSTRAINT toprak_analizleri_yagis_check CHECK (((yagis >= (0)::double precision) AND (yagis < 'Infinity'::double precision)))
);


--
-- Name: toprak_analizleri_analiz_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.toprak_analizleri ALTER COLUMN analiz_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.toprak_analizleri_analiz_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: uzman_tavsiyeleri; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.uzman_tavsiyeleri (
    tavsiye_id integer NOT NULL,
    talep_id integer NOT NULL,
    muhendis_id integer NOT NULL,
    baslik character varying(150) NOT NULL,
    tavsiye_metni text NOT NULL,
    olusturma_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    guncelleme_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT uzman_tavsiyeleri_baslik_check CHECK ((length(TRIM(BOTH FROM baslik)) > 0)),
    CONSTRAINT uzman_tavsiyeleri_tavsiye_metni_check CHECK ((length(TRIM(BOTH FROM tavsiye_metni)) > 0))
);


--
-- Name: uzman_tavsiyeleri_tavsiye_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.uzman_tavsiyeleri ALTER COLUMN tavsiye_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.uzman_tavsiyeleri_tavsiye_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: ziraat_muhendisleri; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ziraat_muhendisleri (
    kullanici_id integer NOT NULL,
    uzmanlik_alani character varying(150) NOT NULL,
    diploma_numarasi character varying(50) NOT NULL,
    onay_durumu character varying(20) DEFAULT 'bekliyor'::character varying NOT NULL,
    onaylayan_id integer,
    onay_tarihi timestamp with time zone,
    red_nedeni text,
    CONSTRAINT ziraat_muhendisleri_check CHECK ((((onay_durumu)::text <> 'reddedildi'::text) OR ((red_nedeni IS NOT NULL) AND (length(TRIM(BOTH FROM red_nedeni)) > 0)))),
    CONSTRAINT ziraat_muhendisleri_check1 CHECK ((((onay_durumu)::text = 'bekliyor'::text) OR ((onaylayan_id IS NOT NULL) AND (onay_tarihi IS NOT NULL)))),
    CONSTRAINT ziraat_muhendisleri_onay_durumu_check CHECK (((onay_durumu)::text = ANY ((ARRAY['bekliyor'::character varying, 'onaylandi'::character varying, 'reddedildi'::character varying])::text[])))
);


--
-- Name: besin_degerlendirmeleri besin_degerlendirmeleri_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_pkey PRIMARY KEY (degerlendirme_id);


--
-- Name: bildirimler bildirimler_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bildirimler
    ADD CONSTRAINT bildirimler_pkey PRIMARY KEY (bildirim_id);


--
-- Name: ciftciler ciftciler_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ciftciler
    ADD CONSTRAINT ciftciler_pkey PRIMARY KEY (kullanici_id);


--
-- Name: danismanlik_talepleri danismanlik_talepleri_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_pkey PRIMARY KEY (talep_id);


--
-- Name: gelir_gider gelir_gider_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gelir_gider
    ADD CONSTRAINT gelir_gider_pkey PRIMARY KEY (kayit_id);


--
-- Name: iptal_edilen_tokenlar iptal_edilen_tokenlar_jti_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_jti_key UNIQUE (jti);


--
-- Name: iptal_edilen_tokenlar iptal_edilen_tokenlar_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_pkey PRIMARY KEY (iptal_id);


--
-- Name: kullanicilar kullanicilar_eposta_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanicilar
    ADD CONSTRAINT kullanicilar_eposta_key UNIQUE (eposta);


--
-- Name: kullanicilar kullanicilar_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanicilar
    ADD CONSTRAINT kullanicilar_pkey PRIMARY KEY (kullanici_id);


--
-- Name: mahsul_degerlendirmeleri mahsul_degerlendirmeleri_analiz_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_analiz_id_key UNIQUE (analiz_id);


--
-- Name: mahsul_degerlendirmeleri mahsul_degerlendirmeleri_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_pkey PRIMARY KEY (degerlendirme_id);


--
-- Name: mahsul_onerileri mahsul_onerileri_analiz_id_mahsul_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_mahsul_id_key UNIQUE (analiz_id, mahsul_id);


--
-- Name: mahsul_onerileri mahsul_onerileri_analiz_id_sira_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_sira_key UNIQUE (analiz_id, sira);


--
-- Name: mahsul_onerileri mahsul_onerileri_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_pkey PRIMARY KEY (oneri_id);


--
-- Name: mahsul_rehberleri mahsul_rehberleri_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_pkey PRIMARY KEY (rehber_id);


--
-- Name: mahsuller mahsuller_mahsul_kodu_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsuller
    ADD CONSTRAINT mahsuller_mahsul_kodu_key UNIQUE (mahsul_kodu);


--
-- Name: mahsuller mahsuller_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsuller
    ADD CONSTRAINT mahsuller_pkey PRIMARY KEY (mahsul_id);


--
-- Name: roller roller_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roller
    ADD CONSTRAINT roller_pkey PRIMARY KEY (rol_id);


--
-- Name: roller roller_rol_kodu_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roller
    ADD CONSTRAINT roller_rol_kodu_key UNIQUE (rol_kodu);


--
-- Name: sulama_planlari sulama_planlari_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sulama_planlari
    ADD CONSTRAINT sulama_planlari_pkey PRIMARY KEY (plan_id);


--
-- Name: tarim_takvimi tarim_takvimi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_pkey PRIMARY KEY (etkinlik_id);


--
-- Name: tarimsal_uyarilar tarimsal_uyarilar_kullanici_id_tarla_id_uyari_turu_baslangi_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_kullanici_id_tarla_id_uyari_turu_baslangi_key UNIQUE NULLS NOT DISTINCT (kullanici_id, tarla_id, uyari_turu, baslangic_zamani);


--
-- Name: tarimsal_uyarilar tarimsal_uyarilar_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_pkey PRIMARY KEY (uyari_id);


--
-- Name: tarlalar tarlalar_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarlalar
    ADD CONSTRAINT tarlalar_pkey PRIMARY KEY (tarla_id);


--
-- Name: toprak_analizleri toprak_analizleri_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_pkey PRIMARY KEY (analiz_id);


--
-- Name: uzman_tavsiyeleri uzman_tavsiyeleri_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_pkey PRIMARY KEY (tavsiye_id);


--
-- Name: ziraat_muhendisleri ziraat_muhendisleri_diploma_numarasi_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_diploma_numarasi_key UNIQUE (diploma_numarasi);


--
-- Name: ziraat_muhendisleri ziraat_muhendisleri_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_pkey PRIMARY KEY (kullanici_id);


--
-- Name: idx_analizler_kullanici_tarih; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_analizler_kullanici_tarih ON public.toprak_analizleri USING btree (kullanici_id, analiz_tarihi DESC);


--
-- Name: idx_analizler_tarla; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_analizler_tarla ON public.toprak_analizleri USING btree (tarla_id);


--
-- Name: idx_besin_kullanici_tarih; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_besin_kullanici_tarih ON public.besin_degerlendirmeleri USING btree (kullanici_id, olusturma_tarihi DESC);


--
-- Name: idx_bildirim_kullanici_okundu; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_bildirim_kullanici_okundu ON public.bildirimler USING btree (kullanici_id, okundu);


--
-- Name: idx_bildirim_kullanici_tarih; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_bildirim_kullanici_tarih ON public.bildirimler USING btree (kullanici_id, olusturma_tarihi DESC);


--
-- Name: idx_gelir_gider_kullanici_tarih; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_gelir_gider_kullanici_tarih ON public.gelir_gider USING btree (kullanici_id, islem_tarihi);


--
-- Name: idx_iptal_token_kullanici; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_iptal_token_kullanici ON public.iptal_edilen_tokenlar USING btree (kullanici_id);


--
-- Name: idx_iptal_token_sona_erme; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_iptal_token_sona_erme ON public.iptal_edilen_tokenlar USING btree (sona_erme_tarihi);


--
-- Name: idx_kullanicilar_eposta; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_kullanicilar_eposta ON public.kullanicilar USING btree (lower((eposta)::text));


--
-- Name: idx_kullanicilar_rol; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_kullanicilar_rol ON public.kullanicilar USING btree (rol_id);


--
-- Name: idx_rehber_mahsul_durum; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rehber_mahsul_durum ON public.mahsul_rehberleri USING btree (mahsul_id, onay_durumu);


--
-- Name: idx_rehber_muhendis; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_rehber_muhendis ON public.mahsul_rehberleri USING btree (muhendis_id);


--
-- Name: idx_sulama_kullanici_tarih; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_sulama_kullanici_tarih ON public.sulama_planlari USING btree (kullanici_id, planlanan_tarih);


--
-- Name: idx_takvim_kullanici_tarih; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_takvim_kullanici_tarih ON public.tarim_takvimi USING btree (kullanici_id, baslangic_tarihi);


--
-- Name: idx_talepler_ciftci; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_talepler_ciftci ON public.danismanlik_talepleri USING btree (ciftci_id, durum);


--
-- Name: idx_talepler_muhendis; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_talepler_muhendis ON public.danismanlik_talepleri USING btree (muhendis_id, durum);


--
-- Name: idx_tarlalar_kullanici; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tarlalar_kullanici ON public.tarlalar USING btree (kullanici_id);


--
-- Name: idx_tavsiyeler_talep; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_tavsiyeler_talep ON public.uzman_tavsiyeleri USING btree (talep_id);


--
-- Name: idx_uyarilar_kullanici_zaman; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_uyarilar_kullanici_zaman ON public.tarimsal_uyarilar USING btree (kullanici_id, bitis_zamani);


--
-- Name: besin_degerlendirmeleri besin_degerlendirmeleri_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: besin_degerlendirmeleri besin_degerlendirmeleri_mahsul_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES public.mahsuller(mahsul_id) ON DELETE RESTRICT;


--
-- Name: besin_degerlendirmeleri besin_degerlendirmeleri_tarla_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES public.tarlalar(tarla_id) ON DELETE SET NULL;


--
-- Name: bildirimler bildirimler_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bildirimler
    ADD CONSTRAINT bildirimler_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: ciftciler ciftciler_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ciftciler
    ADD CONSTRAINT ciftciler_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE CASCADE;


--
-- Name: danismanlik_talepleri danismanlik_talepleri_analiz_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES public.toprak_analizleri(analiz_id) ON DELETE RESTRICT;


--
-- Name: danismanlik_talepleri danismanlik_talepleri_ciftci_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_ciftci_id_fkey FOREIGN KEY (ciftci_id) REFERENCES public.ciftciler(kullanici_id) ON DELETE RESTRICT;


--
-- Name: danismanlik_talepleri danismanlik_talepleri_muhendis_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES public.ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;


--
-- Name: gelir_gider gelir_gider_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gelir_gider
    ADD CONSTRAINT gelir_gider_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: gelir_gider gelir_gider_tarla_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.gelir_gider
    ADD CONSTRAINT gelir_gider_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES public.tarlalar(tarla_id) ON DELETE SET NULL;


--
-- Name: iptal_edilen_tokenlar iptal_edilen_tokenlar_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE CASCADE;


--
-- Name: kullanicilar kullanicilar_rol_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kullanicilar
    ADD CONSTRAINT kullanicilar_rol_id_fkey FOREIGN KEY (rol_id) REFERENCES public.roller(rol_id) ON DELETE RESTRICT;


--
-- Name: mahsul_degerlendirmeleri mahsul_degerlendirmeleri_analiz_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES public.toprak_analizleri(analiz_id) ON DELETE CASCADE;


--
-- Name: mahsul_degerlendirmeleri mahsul_degerlendirmeleri_secilen_mahsul_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_secilen_mahsul_id_fkey FOREIGN KEY (secilen_mahsul_id) REFERENCES public.mahsuller(mahsul_id) ON DELETE RESTRICT;


--
-- Name: mahsul_onerileri mahsul_onerileri_analiz_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES public.toprak_analizleri(analiz_id) ON DELETE CASCADE;


--
-- Name: mahsul_onerileri mahsul_onerileri_mahsul_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES public.mahsuller(mahsul_id) ON DELETE RESTRICT;


--
-- Name: mahsul_rehberleri mahsul_rehberleri_mahsul_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES public.mahsuller(mahsul_id) ON DELETE RESTRICT;


--
-- Name: mahsul_rehberleri mahsul_rehberleri_muhendis_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES public.ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;


--
-- Name: mahsul_rehberleri mahsul_rehberleri_onaylayan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_onaylayan_id_fkey FOREIGN KEY (onaylayan_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: sulama_planlari sulama_planlari_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sulama_planlari
    ADD CONSTRAINT sulama_planlari_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: sulama_planlari sulama_planlari_mahsul_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sulama_planlari
    ADD CONSTRAINT sulama_planlari_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES public.mahsuller(mahsul_id) ON DELETE RESTRICT;


--
-- Name: sulama_planlari sulama_planlari_tarla_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sulama_planlari
    ADD CONSTRAINT sulama_planlari_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES public.tarlalar(tarla_id) ON DELETE RESTRICT;


--
-- Name: tarim_takvimi tarim_takvimi_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: tarim_takvimi tarim_takvimi_tarla_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES public.tarlalar(tarla_id) ON DELETE SET NULL;


--
-- Name: tarimsal_uyarilar tarimsal_uyarilar_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: tarimsal_uyarilar tarimsal_uyarilar_tarla_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES public.tarlalar(tarla_id) ON DELETE SET NULL;


--
-- Name: tarlalar tarlalar_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarlalar
    ADD CONSTRAINT tarlalar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: tarlalar tarlalar_mahsul_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.tarlalar
    ADD CONSTRAINT tarlalar_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES public.mahsuller(mahsul_id) ON DELETE SET NULL;


--
-- Name: toprak_analizleri toprak_analizleri_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- Name: toprak_analizleri toprak_analizleri_tarla_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES public.tarlalar(tarla_id) ON DELETE SET NULL;


--
-- Name: uzman_tavsiyeleri uzman_tavsiyeleri_muhendis_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES public.ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;


--
-- Name: uzman_tavsiyeleri uzman_tavsiyeleri_talep_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_talep_id_fkey FOREIGN KEY (talep_id) REFERENCES public.danismanlik_talepleri(talep_id) ON DELETE RESTRICT;


--
-- Name: ziraat_muhendisleri ziraat_muhendisleri_kullanici_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE CASCADE;


--
-- Name: ziraat_muhendisleri ziraat_muhendisleri_onaylayan_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_onaylayan_id_fkey FOREIGN KEY (onaylayan_id) REFERENCES public.kullanicilar(kullanici_id) ON DELETE RESTRICT;


--
-- PostgreSQL database dump complete
--

\unrestrict K97aYrHwm4KxOm1D9YEOQw8G7FvLBzEwSFl1rsAHV9dG1gagR5JyG79aUfGTHLj

