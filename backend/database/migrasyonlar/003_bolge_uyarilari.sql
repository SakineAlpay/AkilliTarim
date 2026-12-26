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
