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