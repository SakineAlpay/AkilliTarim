BEGIN;

ALTER TABLE kullanicilar
    ADD COLUMN IF NOT EXISTS token_surumu INTEGER
    NOT NULL DEFAULT 1
    CHECK (token_surumu > 0);

COMMIT;