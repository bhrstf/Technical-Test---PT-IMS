-- -----------------------------------------------------
-- 1. STRUKTUR TABEL
-- -----------------------------------------------------
CREATE TABLE kontrak (
    kontrak_no   VARCHAR(20)   PRIMARY KEY,
    client_name  VARCHAR(100)  NOT NULL,
    otr          NUMERIC(15,2) NOT NULL
);

CREATE TABLE jadwal_angsuran (
    kontrak_no          VARCHAR(20)   NOT NULL REFERENCES kontrak(kontrak_no),
    angsuran_ke         INT           NOT NULL,
    angsuran_per_bulan  NUMERIC(15,2) NOT NULL,
    tanggal_jatuh_tempo DATE          NOT NULL,
    PRIMARY KEY (kontrak_no, angsuran_ke)
);

-- Tabel pembayaran untuk mencatat angsuran yang sudah dibayar 
CREATE TABLE pembayaran (
    kontrak_no    VARCHAR(20)   NOT NULL,
    angsuran_ke   INT           NOT NULL,
    tanggal_bayar DATE          NOT NULL,
    jumlah_bayar  NUMERIC(15,2) NOT NULL,
    PRIMARY KEY (kontrak_no, angsuran_ke),
    FOREIGN KEY (kontrak_no, angsuran_ke)
        REFERENCES jadwal_angsuran(kontrak_no, angsuran_ke)
);

-- -----------------------------------------------------
-- 2. Input Data sesuai Data di Soal
-- -----------------------------------------------------
INSERT INTO kontrak (kontrak_no, client_name, otr) VALUES
('AGR00001', 'SUGUS', 240000000);

INSERT INTO jadwal_angsuran (kontrak_no, angsuran_ke, angsuran_per_bulan, tanggal_jatuh_tempo) VALUES
('AGR00001',  1, 12907000, '2024-01-25'),
('AGR00001',  2, 12907000, '2024-02-25'),
('AGR00001',  3, 12907000, '2024-03-25'),
('AGR00001',  4, 12907000, '2024-04-25'),
('AGR00001',  5, 12907000, '2024-05-25'),
('AGR00001',  6, 12907000, '2024-06-25'),
('AGR00001',  7, 12907000, '2024-07-25'),
('AGR00001',  8, 12907000, '2024-08-25'),
('AGR00001',  9, 12907000, '2024-09-25'),
('AGR00001', 10, 12907000, '2024-10-25'),
('AGR00001', 11, 12907000, '2024-11-25'),
('AGR00001', 12, 12907000, '2024-12-25');

-- Pak Sugus membayar tepat waktu sampai angsuran Mei 2024 (angsuran ke-1 s/d 5)
INSERT INTO pembayaran (kontrak_no, angsuran_ke, tanggal_bayar, jumlah_bayar)
SELECT kontrak_no, angsuran_ke, tanggal_jatuh_tempo, angsuran_per_bulan
FROM jadwal_angsuran
WHERE kontrak_no = 'AGR00001'
  AND tanggal_jatuh_tempo <= DATE '2024-05-25';

-- -----------------------------------------------------
-- SOAL 2
-- Total angsuran client SUGUS yang sudah jatuh tempo per 14 Agustus 2024
-- Hasil yang diharapkan: 7 x 12.907.000 = 90.349.000
-- -----------------------------------------------------
SELECT
    k.kontrak_no                AS "KONTRAK NO",
    k.client_name               AS "CLIENT NAME",
    SUM(j.angsuran_per_bulan)   AS "TOTAL ANGSURAN JATUH TEMPO"
FROM kontrak k
JOIN jadwal_angsuran j ON j.kontrak_no = k.kontrak_no
WHERE k.client_name = 'SUGUS'
  AND j.tanggal_jatuh_tempo <= DATE '2024-08-14'
GROUP BY k.kontrak_no, k.client_name;

-- -----------------------------------------------------
-- SOAL 3
-- Denda keterlambatan per periode sampai 14 Agustus 2024
-- Denda per hari = 0,1% x angsuran yang belum dibayar
-- Hasil yang diharapkan:
--   Angsuran 6 -> 50 hari -> 645.350
--   Angsuran 7 -> 20 hari -> 258.140
-- -----------------------------------------------------
SELECT
    k.kontrak_no                                          AS "KONTRAK NO",
    k.client_name                                         AS "CLIENT NAME",
    j.angsuran_ke                                         AS "INSTALLMENT NO",
    DATE '2024-08-14' - j.tanggal_jatuh_tempo             AS "HARI KETERLAMBATAN",
    ROUND(j.angsuran_per_bulan * 0.001
          * (DATE '2024-08-14' - j.tanggal_jatuh_tempo), 0) AS "TOTAL DENDA"
FROM kontrak k
JOIN jadwal_angsuran j ON j.kontrak_no = k.kontrak_no
LEFT JOIN pembayaran p
       ON p.kontrak_no = j.kontrak_no
      AND p.angsuran_ke = j.angsuran_ke
WHERE k.client_name = 'SUGUS'
  AND p.kontrak_no IS NULL                          -- belum dibayar
  AND j.tanggal_jatuh_tempo < DATE '2024-08-14'     -- sudah lewat jatuh tempo
ORDER BY j.angsuran_ke;
