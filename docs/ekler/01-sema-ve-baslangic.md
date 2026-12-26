# PostgreSQL 15 • Kurulum sözleşmesi

Bu ek sadece boş veritabanı içindir. İlk 19 tablodan sonra bölgesel uyarı ve okuma tablolarını oluştur. Anahtarları, kimlik sütunlarını, indeksleri, CHECK ve silme kurallarını koru. Üç rol ve 22 model mahsulü başlangıç verisidir. Hesap veya parola ekleme. Kurulu veritabanına bu bloğu ikinci kez uygulama.

```sql
SET search_path TO public;
CREATE TABLE besin_degerlendirmeleri (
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
ALTER TABLE besin_degerlendirmeleri ALTER COLUMN degerlendirme_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME besin_degerlendirmeleri_degerlendirme_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE bildirimler (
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
ALTER TABLE bildirimler ALTER COLUMN bildirim_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME bildirimler_bildirim_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE ciftciler (
    kullanici_id integer NOT NULL,
    il character varying(50) NOT NULL,
    ilce character varying(50) NOT NULL
);
CREATE TABLE danismanlik_talepleri (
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
ALTER TABLE danismanlik_talepleri ALTER COLUMN talep_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME danismanlik_talepleri_talep_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE gelir_gider (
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
ALTER TABLE gelir_gider ALTER COLUMN kayit_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME gelir_gider_kayit_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE iptal_edilen_tokenlar (
    iptal_id integer NOT NULL,
    kullanici_id integer NOT NULL,
    jti character varying(36) NOT NULL,
    iptal_nedeni character varying(30) NOT NULL,
    iptal_tarihi timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    sona_erme_tarihi timestamp with time zone NOT NULL,
    CONSTRAINT iptal_edilen_tokenlar_iptal_nedeni_check CHECK (((iptal_nedeni)::text = ANY ((ARRAY['cikis'::character varying, 'guvenlik'::character varying, 'sifre_degisikligi'::character varying])::text[])))
);
ALTER TABLE iptal_edilen_tokenlar ALTER COLUMN iptal_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME iptal_edilen_tokenlar_iptal_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE kullanicilar (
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
ALTER TABLE kullanicilar ALTER COLUMN kullanici_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME kullanicilar_kullanici_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE mahsul_degerlendirmeleri (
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
ALTER TABLE mahsul_degerlendirmeleri ALTER COLUMN degerlendirme_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME mahsul_degerlendirmeleri_degerlendirme_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE mahsul_onerileri (
    oneri_id integer NOT NULL,
    analiz_id integer NOT NULL,
    mahsul_id integer NOT NULL,
    skor numeric(5,2) NOT NULL,
    sira integer NOT NULL,
    CONSTRAINT mahsul_onerileri_sira_check CHECK ((sira > 0)),
    CONSTRAINT mahsul_onerileri_skor_check CHECK (((skor >= (0)::numeric) AND (skor <= (100)::numeric)))
);
ALTER TABLE mahsul_onerileri ALTER COLUMN oneri_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME mahsul_onerileri_oneri_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE mahsul_rehberleri (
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
ALTER TABLE mahsul_rehberleri ALTER COLUMN rehber_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME mahsul_rehberleri_rehber_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE mahsuller (
    mahsul_id integer NOT NULL,
    mahsul_kodu character varying(50) NOT NULL,
    mahsul_adi character varying(100) NOT NULL,
    aciklama text,
    gorsel_yolu character varying(255) NOT NULL,
    aktif boolean DEFAULT true NOT NULL
);
ALTER TABLE mahsuller ALTER COLUMN mahsul_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME mahsuller_mahsul_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE roller (
    rol_id integer NOT NULL,
    rol_kodu character varying(20) NOT NULL,
    rol_adi character varying(50) NOT NULL,
    aciklama text,
    CONSTRAINT roller_rol_kodu_check CHECK (((rol_kodu)::text = ANY ((ARRAY['CIFTCI'::character varying, 'MUHENDIS'::character varying, 'ADMIN'::character varying])::text[])))
);
ALTER TABLE roller ALTER COLUMN rol_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME roller_rol_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE sulama_planlari (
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
ALTER TABLE sulama_planlari ALTER COLUMN plan_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME sulama_planlari_plan_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE tarim_takvimi (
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
ALTER TABLE tarim_takvimi ALTER COLUMN etkinlik_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME tarim_takvimi_etkinlik_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE tarimsal_uyarilar (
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
ALTER TABLE tarimsal_uyarilar ALTER COLUMN uyari_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME tarimsal_uyarilar_uyari_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE tarlalar (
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
ALTER TABLE tarlalar ALTER COLUMN tarla_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME tarlalar_tarla_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE toprak_analizleri (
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
ALTER TABLE toprak_analizleri ALTER COLUMN analiz_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME toprak_analizleri_analiz_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE uzman_tavsiyeleri (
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
ALTER TABLE uzman_tavsiyeleri ALTER COLUMN tavsiye_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME uzman_tavsiyeleri_tavsiye_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
CREATE TABLE ziraat_muhendisleri (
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
ALTER TABLE ONLY besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_pkey PRIMARY KEY (degerlendirme_id);
ALTER TABLE ONLY bildirimler
    ADD CONSTRAINT bildirimler_pkey PRIMARY KEY (bildirim_id);
ALTER TABLE ONLY ciftciler
    ADD CONSTRAINT ciftciler_pkey PRIMARY KEY (kullanici_id);
ALTER TABLE ONLY danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_pkey PRIMARY KEY (talep_id);
ALTER TABLE ONLY gelir_gider
    ADD CONSTRAINT gelir_gider_pkey PRIMARY KEY (kayit_id);
ALTER TABLE ONLY iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_jti_key UNIQUE (jti);
ALTER TABLE ONLY iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_pkey PRIMARY KEY (iptal_id);
ALTER TABLE ONLY kullanicilar
    ADD CONSTRAINT kullanicilar_eposta_key UNIQUE (eposta);
ALTER TABLE ONLY kullanicilar
    ADD CONSTRAINT kullanicilar_pkey PRIMARY KEY (kullanici_id);
ALTER TABLE ONLY mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_analiz_id_key UNIQUE (analiz_id);
ALTER TABLE ONLY mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_pkey PRIMARY KEY (degerlendirme_id);
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_mahsul_id_key UNIQUE (analiz_id, mahsul_id);
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_sira_key UNIQUE (analiz_id, sira);
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_pkey PRIMARY KEY (oneri_id);
ALTER TABLE ONLY mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_pkey PRIMARY KEY (rehber_id);
ALTER TABLE ONLY mahsuller
    ADD CONSTRAINT mahsuller_mahsul_kodu_key UNIQUE (mahsul_kodu);
ALTER TABLE ONLY mahsuller
    ADD CONSTRAINT mahsuller_pkey PRIMARY KEY (mahsul_id);
ALTER TABLE ONLY roller
    ADD CONSTRAINT roller_pkey PRIMARY KEY (rol_id);
ALTER TABLE ONLY roller
    ADD CONSTRAINT roller_rol_kodu_key UNIQUE (rol_kodu);
ALTER TABLE ONLY sulama_planlari
    ADD CONSTRAINT sulama_planlari_pkey PRIMARY KEY (plan_id);
ALTER TABLE ONLY tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_pkey PRIMARY KEY (etkinlik_id);
ALTER TABLE ONLY tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_kullanici_id_tarla_id_uyari_turu_baslangi_key UNIQUE NULLS NOT DISTINCT (kullanici_id, tarla_id, uyari_turu, baslangic_zamani);
ALTER TABLE ONLY tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_pkey PRIMARY KEY (uyari_id);
ALTER TABLE ONLY tarlalar
    ADD CONSTRAINT tarlalar_pkey PRIMARY KEY (tarla_id);
ALTER TABLE ONLY toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_pkey PRIMARY KEY (analiz_id);
ALTER TABLE ONLY uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_pkey PRIMARY KEY (tavsiye_id);
ALTER TABLE ONLY ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_diploma_numarasi_key UNIQUE (diploma_numarasi);
ALTER TABLE ONLY ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_pkey PRIMARY KEY (kullanici_id);
CREATE INDEX idx_analizler_kullanici_tarih ON toprak_analizleri USING btree (kullanici_id, analiz_tarihi DESC);
CREATE INDEX idx_analizler_tarla ON toprak_analizleri USING btree (tarla_id);
CREATE INDEX idx_besin_kullanici_tarih ON besin_degerlendirmeleri USING btree (kullanici_id, olusturma_tarihi DESC);
CREATE INDEX idx_bildirim_kullanici_okundu ON bildirimler USING btree (kullanici_id, okundu);
CREATE INDEX idx_bildirim_kullanici_tarih ON bildirimler USING btree (kullanici_id, olusturma_tarihi DESC);
CREATE INDEX idx_gelir_gider_kullanici_tarih ON gelir_gider USING btree (kullanici_id, islem_tarihi);
CREATE INDEX idx_iptal_token_kullanici ON iptal_edilen_tokenlar USING btree (kullanici_id);
CREATE INDEX idx_iptal_token_sona_erme ON iptal_edilen_tokenlar USING btree (sona_erme_tarihi);
CREATE UNIQUE INDEX idx_kullanicilar_eposta ON kullanicilar USING btree (lower((eposta)::text));
CREATE INDEX idx_kullanicilar_rol ON kullanicilar USING btree (rol_id);
CREATE INDEX idx_rehber_mahsul_durum ON mahsul_rehberleri USING btree (mahsul_id, onay_durumu);
CREATE INDEX idx_rehber_muhendis ON mahsul_rehberleri USING btree (muhendis_id);
CREATE INDEX idx_sulama_kullanici_tarih ON sulama_planlari USING btree (kullanici_id, planlanan_tarih);
CREATE INDEX idx_takvim_kullanici_tarih ON tarim_takvimi USING btree (kullanici_id, baslangic_tarihi);
CREATE INDEX idx_talepler_ciftci ON danismanlik_talepleri USING btree (ciftci_id, durum);
CREATE INDEX idx_talepler_muhendis ON danismanlik_talepleri USING btree (muhendis_id, durum);
CREATE INDEX idx_tarlalar_kullanici ON tarlalar USING btree (kullanici_id);
CREATE INDEX idx_tavsiyeler_talep ON uzman_tavsiyeleri USING btree (talep_id);
CREATE INDEX idx_uyarilar_kullanici_zaman ON tarimsal_uyarilar USING btree (kullanici_id, bitis_zamani);
ALTER TABLE ONLY besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY besin_degerlendirmeleri
    ADD CONSTRAINT besin_degerlendirmeleri_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY bildirimler
    ADD CONSTRAINT bildirimler_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY ciftciler
    ADD CONSTRAINT ciftciler_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE;
ALTER TABLE ONLY danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES toprak_analizleri(analiz_id) ON DELETE RESTRICT;
ALTER TABLE ONLY danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_ciftci_id_fkey FOREIGN KEY (ciftci_id) REFERENCES ciftciler(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY danismanlik_talepleri
    ADD CONSTRAINT danismanlik_talepleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY gelir_gider
    ADD CONSTRAINT gelir_gider_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY gelir_gider
    ADD CONSTRAINT gelir_gider_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY iptal_edilen_tokenlar
    ADD CONSTRAINT iptal_edilen_tokenlar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE;
ALTER TABLE ONLY kullanicilar
    ADD CONSTRAINT kullanicilar_rol_id_fkey FOREIGN KEY (rol_id) REFERENCES roller(rol_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES toprak_analizleri(analiz_id) ON DELETE CASCADE;
ALTER TABLE ONLY mahsul_degerlendirmeleri
    ADD CONSTRAINT mahsul_degerlendirmeleri_secilen_mahsul_id_fkey FOREIGN KEY (secilen_mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_analiz_id_fkey FOREIGN KEY (analiz_id) REFERENCES toprak_analizleri(analiz_id) ON DELETE CASCADE;
ALTER TABLE ONLY mahsul_onerileri
    ADD CONSTRAINT mahsul_onerileri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY mahsul_rehberleri
    ADD CONSTRAINT mahsul_rehberleri_onaylayan_id_fkey FOREIGN KEY (onaylayan_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY sulama_planlari
    ADD CONSTRAINT sulama_planlari_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY sulama_planlari
    ADD CONSTRAINT sulama_planlari_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE RESTRICT;
ALTER TABLE ONLY sulama_planlari
    ADD CONSTRAINT sulama_planlari_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE RESTRICT;
ALTER TABLE ONLY tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY tarim_takvimi
    ADD CONSTRAINT tarim_takvimi_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY tarimsal_uyarilar
    ADD CONSTRAINT tarimsal_uyarilar_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY tarlalar
    ADD CONSTRAINT tarlalar_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY tarlalar
    ADD CONSTRAINT tarlalar_mahsul_id_fkey FOREIGN KEY (mahsul_id) REFERENCES mahsuller(mahsul_id) ON DELETE SET NULL;
ALTER TABLE ONLY toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY toprak_analizleri
    ADD CONSTRAINT toprak_analizleri_tarla_id_fkey FOREIGN KEY (tarla_id) REFERENCES tarlalar(tarla_id) ON DELETE SET NULL;
ALTER TABLE ONLY uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_muhendis_id_fkey FOREIGN KEY (muhendis_id) REFERENCES ziraat_muhendisleri(kullanici_id) ON DELETE RESTRICT;
ALTER TABLE ONLY uzman_tavsiyeleri
    ADD CONSTRAINT uzman_tavsiyeleri_talep_id_fkey FOREIGN KEY (talep_id) REFERENCES danismanlik_talepleri(talep_id) ON DELETE RESTRICT;
ALTER TABLE ONLY ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_kullanici_id_fkey FOREIGN KEY (kullanici_id) REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE;
ALTER TABLE ONLY ziraat_muhendisleri
    ADD CONSTRAINT ziraat_muhendisleri_onaylayan_id_fkey FOREIGN KEY (onaylayan_id) REFERENCES kullanicilar(kullanici_id) ON DELETE RESTRICT;
CREATE TABLE bolge_uyarilari (
    id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    admin_id integer REFERENCES kullanicilar(kullanici_id) ON DELETE SET NULL,
    il varchar(50) NOT NULL,
    ilce varchar(50),
    seviye varchar(10) NOT NULL CHECK (seviye IN ('dusuk','orta','yuksek')),
    baslik varchar(150) NOT NULL,
    mesaj varchar(1500) NOT NULL,
    bitis date NOT NULL,
    surum integer NOT NULL DEFAULT 1,
    guncelleme timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE bolge_okumalari (
    uyari_id integer REFERENCES bolge_uyarilari(id) ON DELETE CASCADE,
    kullanici_id integer REFERENCES kullanicilar(kullanici_id) ON DELETE CASCADE,
    surum integer NOT NULL,
    PRIMARY KEY (uyari_id,kullanici_id)
);

SET client_encoding = 'UTF8';

BEGIN;

-- ============================================
-- 1. KULLANICI ROLLERI
-- ============================================

INSERT INTO roller (
    rol_kodu,
    rol_adi,
    aciklama
)
VALUES
    ('CIFTCI', 'Çiftçi', 'Tarımsal faaliyetlerini yönetir.'),
    ('MUHENDIS', 'Ziraat Mühendisi', 'Tarımsal danışmanlık sağlar.'),
    ('ADMIN', 'Sistem Yöneticisi', 'Sistemi ve kullanıcıları yönetir.')

ON CONFLICT (rol_kodu) DO UPDATE SET
    rol_adi = EXCLUDED.rol_adi,
    aciklama = EXCLUDED.aciklama;


-- ============================================
-- 2. MAHSULLER
-- ============================================

INSERT INTO mahsuller (
    mahsul_kodu,
    mahsul_adi,
    gorsel_yolu
)
VALUES
    ('rice', 'Pirinç', 'assets/images/mahsuller/rice.jpg'),
    ('maize', 'Mısır', 'assets/images/mahsuller/maize.jpg'),
    ('chickpea', 'Nohut', 'assets/images/mahsuller/chickpea.jpg'),
    ('kidneybeans', 'Barbunya', 'assets/images/mahsuller/kidneybeans.jpg'),
    ('pigeonpeas', 'Güvercin Bezelyesi', 'assets/images/mahsuller/pigeonpeas.jpg'),
    ('mothbeans', 'Moth Fasulyesi', 'assets/images/mahsuller/mothbeans.jpg'),
    ('mungbean', 'Maş Fasulyesi', 'assets/images/mahsuller/mungbean.jpg'),
    ('blackgram', 'Siyah Maş Fasulyesi', 'assets/images/mahsuller/blackgram.jpg'),
    ('lentil', 'Mercimek', 'assets/images/mahsuller/lentil.jpg'),
    ('pomegranate', 'Nar', 'assets/images/mahsuller/pomegranate.jpg'),
    ('banana', 'Muz', 'assets/images/mahsuller/banana.jpg'),
    ('mango', 'Mango', 'assets/images/mahsuller/mango.jpg'),
    ('grapes', 'Üzüm', 'assets/images/mahsuller/grapes.jpg'),
    ('watermelon', 'Karpuz', 'assets/images/mahsuller/watermelon.jpg'),
    ('muskmelon', 'Kavun', 'assets/images/mahsuller/muskmelon.jpg'),
    ('apple', 'Elma', 'assets/images/mahsuller/apple.jpg'),
    ('orange', 'Portakal', 'assets/images/mahsuller/orange.jpg'),
    ('papaya', 'Papaya', 'assets/images/mahsuller/papaya.jpg'),
    ('coconut', 'Hindistan Cevizi', 'assets/images/mahsuller/coconut.jpg'),
    ('cotton', 'Pamuk', 'assets/images/mahsuller/cotton.jpg'),
    ('jute', 'Jüt', 'assets/images/mahsuller/jute.jpg'),
    ('coffee', 'Kahve', 'assets/images/mahsuller/coffee.jpg')

ON CONFLICT (mahsul_kodu) DO UPDATE SET
    mahsul_adi = EXCLUDED.mahsul_adi,
    gorsel_yolu = EXCLUDED.gorsel_yolu;

COMMIT;
```
