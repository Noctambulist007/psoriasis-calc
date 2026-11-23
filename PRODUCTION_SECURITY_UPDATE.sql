-- PAC Easy production security update (2026-10-26)
-- Run ONCE in phpMyAdmin on database kernostu_paceasy_db, AFTER the new backend is deployed.
-- Contains only a bcrypt hash; the plaintext password is not stored anywhere.

-- 1. New strong password for the admin panel account, and make sure it has the ADMIN role
--    (admin-only API routes now reject non-ADMIN accounts).
UPDATE `User`
   SET `password` = '$2b$10$1kVOmWU2spobCmllJQo5j.PMkQVB04NygSzihM4c6UMhQrmdE.SEO',
       `role` = 'ADMIN',
       `isActive` = 1,
       `updatedAt` = NOW(3)
 WHERE `email` = 'admin@example.com';

-- 2. Retire the public test registration code. Doctors who already registered with it are unaffected.
DELETE FROM `DoctorVerificationCode` WHERE `code` = 'DOC-2026';

-- 3. Check: expect 1 ADMIN row and 0 codes.
SELECT `email`, `role`, `isActive` FROM `User` WHERE `email` = 'admin@example.com';
SELECT COUNT(*) AS doc2026_remaining FROM `DoctorVerificationCode` WHERE `code` = 'DOC-2026';
