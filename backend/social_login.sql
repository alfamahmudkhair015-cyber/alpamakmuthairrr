-- Best practice: Tambahkan kolom provider UID
-- Jalankan manual jika perlu (opsional karena server juga akan mencoba menambah via ALTER TABLE)

ALTER TABLE users ADD COLUMN google_uid TEXT;
ALTER TABLE users ADD COLUMN facebook_uid TEXT;

