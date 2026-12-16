SET client_encoding = 'UTF8';

BEGIN;

-- ==================================================
-- 1. ROLLER
-- ==================================================

CREATE TABLE IF NOT EXISTS roller (
    rol_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    rol_kodu VARCHAR(20) NOT NULL UNIQUE
        CHECK (rol_kodu IN ('CIFTCI', 'MUHENDIS', 'ADMIN')),
    rol_adi VARCHAR(50) NOT NULL,
    aciklama TEXT
);

INSERT INTO roller (rol_kodu, rol_adi, aciklama)
VALUES
    ('CIFTCI', 'Çiftçi', 'Tarımsal faaliyetlerini yönetir.'),
    ('MUHENDIS', 'Ziraat Mühendisi', 'Tarımsal danışmanlık sağlar.'),
    ('ADMIN', 'Sistem Yöneticisi', 'Sistemi ve kullanıcıları yönetir.')
ON CONFLICT (rol_kodu) DO UPDATE
SET
    rol_adi = EXCLUDED.rol_adi,
    aciklama = EXCLUDED.aciklama;


-- ==================================================
-- 2. KULLANICILAR TABLOSUNUN GUNCELLENMESI
-- ==================================================

ALTER TABLE kullanicilar
    ADD COLUMN IF NOT EXISTS rol_id INTEGER
        REFERENCES roller(rol_id) ON DELETE RESTRICT,

    ADD COLUMN IF NOT EXISTS bildirim_izni BOOLEAN
        NOT NULL DEFAULT TRUE,

    ADD COLUMN IF NOT EXISTS guncelleme_tarihi TIMESTAMPTZ
        NOT NULL DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE kullanicilar
    ALTER COLUMN rol_id SET NOT NULL,
    ALTER COLUMN telefon SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS idx_kullanicilar_eposta
    ON kullanicilar(LOWER(eposta));

CREATE INDEX IF NOT EXISTS idx_kullanicilar_rol
    ON kullanicilar(rol_id);


-- ==================================================
-- 3. CIFTCILER
-- ==================================================

CREATE TABLE IF NOT EXISTS ciftciler (
    kullanici_id INTEGER PRIMARY KEY
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE CASCADE,

    il VARCHAR(50) NOT NULL,
    ilce VARCHAR(50) NOT NULL
);


-- ==================================================
-- 4. ZIRAAT MUHENDISLERI
-- ==================================================

CREATE TABLE IF NOT EXISTS ziraat_muhendisleri (
    kullanici_id INTEGER PRIMARY KEY
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE CASCADE,

    uzmanlik_alani VARCHAR(150) NOT NULL,
    diploma_numarasi VARCHAR(50) NOT NULL UNIQUE,

    onay_durumu VARCHAR(20) NOT NULL DEFAULT 'bekliyor'
        CHECK (
            onay_durumu IN (
                'bekliyor', 'onaylandi', 'reddedildi'
            )
        ),

    onaylayan_id INTEGER
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE RESTRICT,

    onay_tarihi TIMESTAMPTZ,
    red_nedeni TEXT,

    CHECK (
        onay_durumu <> 'reddedildi'
        OR (
            red_nedeni IS NOT NULL
            AND LENGTH(TRIM(red_nedeni)) > 0
        )
    ),

    CHECK (
        onay_durumu = 'bekliyor'
        OR (
            onaylayan_id IS NOT NULL
            AND onay_tarihi IS NOT NULL
        )
    )
);


-- ==================================================
-- 5. MAHSULLER TABLOSUNUN GUNCELLENMESI
-- ==================================================

ALTER TABLE mahsuller
    ADD COLUMN IF NOT EXISTS aktif BOOLEAN
        NOT NULL DEFAULT TRUE;


-- ==================================================
-- 6. DANISMANLIK TALEPLERI
-- ==================================================

CREATE TABLE IF NOT EXISTS danismanlik_talepleri (
    talep_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    ciftci_id INTEGER NOT NULL
        REFERENCES ciftciler(kullanici_id)
        ON DELETE RESTRICT,

    muhendis_id INTEGER NOT NULL
        REFERENCES ziraat_muhendisleri(kullanici_id)
        ON DELETE RESTRICT,

    analiz_id INTEGER
        REFERENCES toprak_analizleri(analiz_id)
        ON DELETE RESTRICT,

    baslik VARCHAR(150) NOT NULL,
    aciklama TEXT NOT NULL,

    durum VARCHAR(20) NOT NULL DEFAULT 'bekliyor'
        CHECK (
            durum IN (
                'bekliyor',
                'kabul_edildi',
                'reddedildi',
                'tamamlandi',
                'iptal_edildi'
            )
        ),

    red_nedeni TEXT,

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    guncelleme_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CHECK (
        durum <> 'reddedildi'
        OR (
            red_nedeni IS NOT NULL
            AND LENGTH(TRIM(red_nedeni)) > 0
        )
    )
);


-- ==================================================
-- 7. UZMAN TAVSIYELERI
-- ==================================================

CREATE TABLE IF NOT EXISTS uzman_tavsiyeleri (
    tavsiye_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    talep_id INTEGER NOT NULL
        REFERENCES danismanlik_talepleri(talep_id)
        ON DELETE RESTRICT,

    muhendis_id INTEGER NOT NULL
        REFERENCES ziraat_muhendisleri(kullanici_id)
        ON DELETE RESTRICT,

    baslik VARCHAR(150) NOT NULL
        CHECK (LENGTH(TRIM(baslik)) > 0),

    tavsiye_metni TEXT NOT NULL
        CHECK (LENGTH(TRIM(tavsiye_metni)) > 0),

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    guncelleme_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP
);


-- ==================================================
-- 8. TARIM TAKVIMI
-- ==================================================

CREATE TABLE IF NOT EXISTS tarim_takvimi (
    etkinlik_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    kullanici_id INTEGER NOT NULL
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE RESTRICT,

    tarla_id INTEGER
        REFERENCES tarlalar(tarla_id)
        ON DELETE SET NULL,

    baslik VARCHAR(150) NOT NULL,

    etkinlik_turu VARCHAR(30) NOT NULL
        CHECK (
            etkinlik_turu IN (
                'ekim',
                'hasat',
                'sulama',
                'gubreleme',
                'ilaclama',
                'bakim',
                'diger'
            )
        ),

    aciklama TEXT,
    baslangic_tarihi DATE NOT NULL,
    bitis_tarihi DATE,

    tamamlandi BOOLEAN NOT NULL DEFAULT FALSE,
    hatirlatma_aktif BOOLEAN NOT NULL DEFAULT FALSE,
    hatirlatma_zamani TIMESTAMPTZ,

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    guncelleme_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CHECK (
        bitis_tarihi IS NULL
        OR bitis_tarihi >= baslangic_tarihi
    ),

    CHECK (
        (hatirlatma_aktif = TRUE
            AND hatirlatma_zamani IS NOT NULL)
        OR
        (hatirlatma_aktif = FALSE
            AND hatirlatma_zamani IS NULL)
    )
);


-- ==================================================
-- 9. GELIR GIDER
-- ==================================================

CREATE TABLE IF NOT EXISTS gelir_gider (
    kayit_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    kullanici_id INTEGER NOT NULL
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE RESTRICT,

    tarla_id INTEGER
        REFERENCES tarlalar(tarla_id)
        ON DELETE SET NULL,

    islem_turu VARCHAR(10) NOT NULL
        CHECK (islem_turu IN ('gelir', 'gider')),

    kategori VARCHAR(30) NOT NULL,

    tutar NUMERIC(14,2) NOT NULL
        CHECK (tutar > 0 AND tutar <> 'NaN'::NUMERIC),

    aciklama TEXT,
    islem_tarihi DATE NOT NULL,

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    guncelleme_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CHECK (
        (
            islem_turu = 'gelir'
            AND kategori IN (
                'mahsul_satisi',
                'devlet_destegi',
                'diger_gelir'
            )
        )
        OR
        (
            islem_turu = 'gider'
            AND kategori IN (
                'tohum',
                'gubre',
                'ilac',
                'sulama',
                'yakit',
                'iscilik',
                'ekipman',
                'diger_gider'
            )
        )
    )
);


-- ==================================================
-- 10. SULAMA PLANLARI
-- ==================================================

CREATE TABLE IF NOT EXISTS sulama_planlari (
    plan_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    kullanici_id INTEGER NOT NULL
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE RESTRICT,

    tarla_id INTEGER NOT NULL
        REFERENCES tarlalar(tarla_id)
        ON DELETE RESTRICT,

    mahsul_id INTEGER NOT NULL
        REFERENCES mahsuller(mahsul_id)
        ON DELETE RESTRICT,

    toprak_nemi DOUBLE PRECISION NOT NULL
        CHECK (toprak_nemi BETWEEN 0 AND 100),

    sicaklik DOUBLE PRECISION NOT NULL
        CHECK (
            sicaklik > '-Infinity'::DOUBLE PRECISION
            AND sicaklik < 'Infinity'::DOUBLE PRECISION
        ),

    beklenen_yagis DOUBLE PRECISION NOT NULL
        CHECK (
            beklenen_yagis >= 0
            AND beklenen_yagis < 'Infinity'::DOUBLE PRECISION
        ),

    sulama_gerekli BOOLEAN NOT NULL,

    onerilen_su_litre NUMERIC(14,2) NOT NULL
        CHECK (
            onerilen_su_litre >= 0
            AND onerilen_su_litre <> 'NaN'::NUMERIC
        ),

    planlanan_tarih DATE NOT NULL,
    oneri_metni TEXT NOT NULL,

    durum VARCHAR(20) NOT NULL DEFAULT 'planlandi'
        CHECK (
            durum IN (
                'planlandi',
                'tamamlandi',
                'iptal_edildi'
            )
        ),

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    guncelleme_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CHECK (
        sulama_gerekli = TRUE
        OR onerilen_su_litre = 0
    )
);


-- ==================================================
-- 11. BESIN DEGERLENDIRMELERI
-- ==================================================

CREATE TABLE IF NOT EXISTS besin_degerlendirmeleri (
    degerlendirme_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    kullanici_id INTEGER NOT NULL
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE RESTRICT,

    tarla_id INTEGER
        REFERENCES tarlalar(tarla_id)
        ON DELETE SET NULL,

    mahsul_id INTEGER NOT NULL
        REFERENCES mahsuller(mahsul_id)
        ON DELETE RESTRICT,

    azot DOUBLE PRECISION NOT NULL
        CHECK (
            azot >= 0
            AND azot < 'Infinity'::DOUBLE PRECISION
        ),

    fosfor DOUBLE PRECISION NOT NULL
        CHECK (
            fosfor >= 0
            AND fosfor < 'Infinity'::DOUBLE PRECISION
        ),

    potasyum DOUBLE PRECISION NOT NULL
        CHECK (
            potasyum >= 0
            AND potasyum < 'Infinity'::DOUBLE PRECISION
        ),

    azot_durumu VARCHAR(10) NOT NULL
        CHECK (azot_durumu IN ('dusuk', 'yeterli', 'yuksek')),

    fosfor_durumu VARCHAR(10) NOT NULL
        CHECK (fosfor_durumu IN ('dusuk', 'yeterli', 'yuksek')),

    potasyum_durumu VARCHAR(10) NOT NULL
        CHECK (potasyum_durumu IN ('dusuk', 'yeterli', 'yuksek')),

    oneri_metni TEXT NOT NULL,

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP
);


-- ==================================================
-- 12. BILDIRIMLER
-- ==================================================

CREATE TABLE IF NOT EXISTS bildirimler (
    bildirim_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    kullanici_id INTEGER NOT NULL
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE RESTRICT,

    baslik VARCHAR(150) NOT NULL,
    mesaj TEXT NOT NULL,

    bildirim_turu VARCHAR(30) NOT NULL
        CHECK (
            bildirim_turu IN (
                'sistem',
                'danismanlik',
                'uzman_tavsiyesi',
                'muhendis_onayi',
                'mahsul_rehberi',
                'tarim_takvimi',
                'tarimsal_uyari',
                'sulama'
            )
        ),

    okundu BOOLEAN NOT NULL DEFAULT FALSE,

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    okunma_tarihi TIMESTAMPTZ,

    CHECK (
        (okundu = TRUE AND okunma_tarihi IS NOT NULL)
        OR
        (okundu = FALSE AND okunma_tarihi IS NULL)
    )
);


-- ==================================================
-- 13. TARIMSAL UYARILAR
-- ==================================================

CREATE TABLE IF NOT EXISTS tarimsal_uyarilar (
    uyari_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    kullanici_id INTEGER NOT NULL
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE RESTRICT,

    tarla_id INTEGER
        REFERENCES tarlalar(tarla_id)
        ON DELETE SET NULL,

    uyari_turu VARCHAR(30) NOT NULL
        CHECK (
            uyari_turu IN (
                'don',
                'yuksek_sicaklik',
                'yogun_yagis'
            )
        ),

    risk_seviyesi VARCHAR(10) NOT NULL
        CHECK (
            risk_seviyesi IN ('dusuk', 'orta', 'yuksek')
        ),

    il VARCHAR(50) NOT NULL,
    ilce VARCHAR(50),

    olculen_deger DOUBLE PRECISION NOT NULL
        CHECK (
            olculen_deger > '-Infinity'::DOUBLE PRECISION
            AND olculen_deger < 'Infinity'::DOUBLE PRECISION
        ),

    esik_deger DOUBLE PRECISION NOT NULL
        CHECK (
            esik_deger > '-Infinity'::DOUBLE PRECISION
            AND esik_deger < 'Infinity'::DOUBLE PRECISION
        ),

    birim VARCHAR(20) NOT NULL,
    veri_kaynagi VARCHAR(100) NOT NULL,
    baslik VARCHAR(150) NOT NULL,
    mesaj TEXT NOT NULL,

    baslangic_zamani TIMESTAMPTZ NOT NULL,
    bitis_zamani TIMESTAMPTZ NOT NULL,

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CHECK (bitis_zamani > baslangic_zamani),

    UNIQUE NULLS NOT DISTINCT (
        kullanici_id,
        tarla_id,
        uyari_turu,
        baslangic_zamani
    )
);


-- ==================================================
-- 14. MAHSUL REHBERLERI
-- ==================================================

CREATE TABLE IF NOT EXISTS mahsul_rehberleri (
    rehber_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    mahsul_id INTEGER NOT NULL
        REFERENCES mahsuller(mahsul_id)
        ON DELETE RESTRICT,

    muhendis_id INTEGER NOT NULL
        REFERENCES ziraat_muhendisleri(kullanici_id)
        ON DELETE RESTRICT,

    baslik VARCHAR(150) NOT NULL,
    ekim_bilgisi TEXT NOT NULL,
    hasat_bilgisi TEXT NOT NULL,
    sulama_bilgisi TEXT NOT NULL,
    toprak_gereksinimi TEXT NOT NULL,
    gubreleme_bilgisi TEXT,
    hastalik_ve_zararlilar TEXT,
    genel_aciklama TEXT,
    kaynaklar TEXT NOT NULL,

    onay_durumu VARCHAR(20) NOT NULL DEFAULT 'taslak'
        CHECK (
            onay_durumu IN (
                'taslak',
                'bekliyor',
                'onaylandi',
                'reddedildi'
            )
        ),

    onaylayan_id INTEGER
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE RESTRICT,

    onay_tarihi TIMESTAMPTZ,
    red_nedeni TEXT,

    olusturma_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    guncelleme_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CHECK (
        onay_durumu <> 'reddedildi'
        OR (
            red_nedeni IS NOT NULL
            AND LENGTH(TRIM(red_nedeni)) > 0
        )
    ),

    CHECK (
        onay_durumu NOT IN ('onaylandi', 'reddedildi')
        OR (
            onaylayan_id IS NOT NULL
            AND onay_tarihi IS NOT NULL
        )
    )
);


-- ==================================================
-- 15. IPTAL EDILEN TOKENLAR
-- ==================================================

CREATE TABLE IF NOT EXISTS iptal_edilen_tokenlar (
    iptal_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    kullanici_id INTEGER NOT NULL
        REFERENCES kullanicilar(kullanici_id)
        ON DELETE CASCADE,

    jti VARCHAR(36) NOT NULL UNIQUE,

    iptal_nedeni VARCHAR(30) NOT NULL
        CHECK (
            iptal_nedeni IN (
                'cikis',
                'guvenlik',
                'sifre_degisikligi'
            )
        ),

    iptal_tarihi TIMESTAMPTZ NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    sona_erme_tarihi TIMESTAMPTZ NOT NULL
);


-- ==================================================
-- 16. PERFORMANS INDEKSLERI
-- ==================================================

CREATE INDEX IF NOT EXISTS idx_talepler_ciftci
    ON danismanlik_talepleri(ciftci_id, durum);

CREATE INDEX IF NOT EXISTS idx_talepler_muhendis
    ON danismanlik_talepleri(muhendis_id, durum);

CREATE INDEX IF NOT EXISTS idx_tavsiyeler_talep
    ON uzman_tavsiyeleri(talep_id);

CREATE INDEX IF NOT EXISTS idx_takvim_kullanici_tarih
    ON tarim_takvimi(kullanici_id, baslangic_tarihi);

CREATE INDEX IF NOT EXISTS idx_gelir_gider_kullanici_tarih
    ON gelir_gider(kullanici_id, islem_tarihi);

CREATE INDEX IF NOT EXISTS idx_sulama_kullanici_tarih
    ON sulama_planlari(kullanici_id, planlanan_tarih);

CREATE INDEX IF NOT EXISTS idx_besin_kullanici_tarih
    ON besin_degerlendirmeleri(
        kullanici_id,
        olusturma_tarihi DESC
    );

CREATE INDEX IF NOT EXISTS idx_bildirim_kullanici_tarih
    ON bildirimler(
        kullanici_id,
        olusturma_tarihi DESC
    );

CREATE INDEX IF NOT EXISTS idx_bildirim_kullanici_okundu
    ON bildirimler(kullanici_id, okundu);

CREATE INDEX IF NOT EXISTS idx_uyarilar_kullanici_zaman
    ON tarimsal_uyarilar(kullanici_id, bitis_zamani);

CREATE INDEX IF NOT EXISTS idx_rehber_mahsul_durum
    ON mahsul_rehberleri(mahsul_id, onay_durumu);

CREATE INDEX IF NOT EXISTS idx_rehber_muhendis
    ON mahsul_rehberleri(muhendis_id);

CREATE INDEX IF NOT EXISTS idx_iptal_token_sona_erme
    ON iptal_edilen_tokenlar(sona_erme_tarihi);

CREATE INDEX IF NOT EXISTS idx_iptal_token_kullanici
    ON iptal_edilen_tokenlar(kullanici_id);

COMMIT;