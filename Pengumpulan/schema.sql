-- =====================================================================
-- Edu Course (VideoBelajar) - Skema Database
-- Mission 9 BE Intermediate 1 (Mission Card 1.1)
-- RDBMS  : MySQL 8.0.16+ (butuh CHECK constraint)
-- Engine : InnoDB, charset utf8mb4
--
-- Naming convention:
--   tabel   : snake_case, jamak          -> users, order_items
--   kolom   : snake_case                 -> full_name, created_at
--   PK      : id
--   FK      : <tabel_tunggal>_id         -> user_id, course_id
--   boolean : is_ / has_                 -> is_active
--   waktu   : akhiran _at                -> paid_at
--   index   : idx_<tabel>_<kolom>
--   unique  : uq_<tabel>_<kolom>
--   FK name : fk_<tabel_anak>_<tabel_induk>
--   check   : chk_<tabel>_<aturan>
-- =====================================================================

CREATE DATABASE IF NOT EXISTS edu_course
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE edu_course;

-- ---------------------------------------------------------------------
-- 1. users : akun student (dan admin)
-- ---------------------------------------------------------------------
CREATE TABLE users (
  id                BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
  full_name         VARCHAR(100)     NOT NULL,
  email             VARCHAR(255)     NOT NULL,
  password_hash     CHAR(60)         NOT NULL,
  gender            ENUM('male', 'female') NULL,
  country_code      VARCHAR(5)       NOT NULL DEFAULT '+62',
  phone_number      VARCHAR(15)      NULL,
  avatar_url        VARCHAR(500)     NULL,
  role              ENUM('student', 'admin') NOT NULL DEFAULT 'student',
  is_active         BOOLEAN          NOT NULL DEFAULT TRUE,
  email_verified_at DATETIME         NULL,
  created_at        DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_users_email UNIQUE (email),
  CONSTRAINT uq_users_phone UNIQUE (country_code, phone_number)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 2. categories : Kategori Kelas (Pemasaran, Desain, Bisnis, ...)
-- ---------------------------------------------------------------------
CREATE TABLE categories (
  id          SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
  name        VARCHAR(50)       NOT NULL,
  slug        VARCHAR(60)       NOT NULL,
  description VARCHAR(255)      NULL,
  created_at  DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_categories_name UNIQUE (name),
  CONSTRAINT uq_categories_slug UNIQUE (slug)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 3. tutors : pengajar kelas
-- ---------------------------------------------------------------------
CREATE TABLE tutors (
  id           INT UNSIGNED  NOT NULL AUTO_INCREMENT,
  full_name    VARCHAR(100)  NOT NULL,
  job_title    VARCHAR(100)  NOT NULL,
  company_name VARCHAR(100)  NULL,
  bio          TEXT          NULL,
  avatar_url   VARCHAR(500)  NULL,
  is_active    BOOLEAN       NOT NULL DEFAULT TRUE,
  created_at   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_tutors_full_name (full_name)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 4. courses : Produk/Kelas yang dijual
-- ---------------------------------------------------------------------
CREATE TABLE courses (
  id                INT UNSIGNED      NOT NULL AUTO_INCREMENT,
  category_id       SMALLINT UNSIGNED NOT NULL,
  tutor_id          INT UNSIGNED      NOT NULL,
  title             VARCHAR(150)      NOT NULL,
  slug              VARCHAR(170)      NOT NULL,
  short_description VARCHAR(255)      NOT NULL,
  description       TEXT              NULL,
  thumbnail_url     VARCHAR(500)      NULL,
  price             DECIMAL(12, 2)    NOT NULL DEFAULT 0.00,
  discount_price    DECIMAL(12, 2)    NULL,
  language          VARCHAR(30)       NOT NULL DEFAULT 'Bahasa Indonesia',
  level             ENUM('beginner', 'intermediate', 'advanced') NOT NULL DEFAULT 'beginner',
  duration_minutes  SMALLINT UNSIGNED NOT NULL DEFAULT 0,
  rating_average    DECIMAL(2, 1)     NOT NULL DEFAULT 0.0,
  review_count      INT UNSIGNED      NOT NULL DEFAULT 0,
  is_published      BOOLEAN           NOT NULL DEFAULT FALSE,
  published_at      DATETIME          NULL,
  created_at        DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at        DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_courses_slug UNIQUE (slug),
  INDEX idx_courses_category_id_is_published (category_id, is_published),
  INDEX idx_courses_tutor_id (tutor_id),
  INDEX idx_courses_price (price),
  FULLTEXT INDEX ftx_courses_title_short_description (title, short_description),
  CONSTRAINT fk_courses_categories FOREIGN KEY (category_id)
    REFERENCES categories (id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_courses_tutors FOREIGN KEY (tutor_id)
    REFERENCES tutors (id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_courses_price CHECK (price >= 0),
  CONSTRAINT chk_courses_discount_price CHECK (discount_price IS NULL OR (discount_price >= 0 AND discount_price < price)),
  CONSTRAINT chk_courses_rating_average CHECK (rating_average BETWEEN 0 AND 5)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 5. modules : Modul Kelas (bab/section di dalam kelas)
-- ---------------------------------------------------------------------
CREATE TABLE modules (
  id          INT UNSIGNED      NOT NULL AUTO_INCREMENT,
  course_id   INT UNSIGNED      NOT NULL,
  title       VARCHAR(150)      NOT NULL,
  description VARCHAR(500)      NULL,
  position    SMALLINT UNSIGNED NOT NULL,
  created_at  DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at  DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_modules_course_id_position UNIQUE (course_id, position),
  CONSTRAINT fk_modules_courses FOREIGN KEY (course_id)
    REFERENCES courses (id) ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 6. materials : Material (Rangkuman / Video / Quiz) di dalam modul
-- ---------------------------------------------------------------------
CREATE TABLE materials (
  id               INT UNSIGNED      NOT NULL AUTO_INCREMENT,
  module_id        INT UNSIGNED      NOT NULL,
  title            VARCHAR(150)      NOT NULL,
  material_type    ENUM('video', 'summary', 'quiz') NOT NULL,
  position         SMALLINT UNSIGNED NOT NULL,
  video_url        VARCHAR(500)      NULL,
  duration_seconds MEDIUMINT UNSIGNED NULL,
  content          MEDIUMTEXT        NULL,
  quiz_questions   JSON              NULL,
  passing_score    TINYINT UNSIGNED  NULL,
  is_preview       BOOLEAN           NOT NULL DEFAULT FALSE,
  created_at       DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME          NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_materials_module_id_position UNIQUE (module_id, position),
  INDEX idx_materials_material_type (material_type),
  CONSTRAINT fk_materials_modules FOREIGN KEY (module_id)
    REFERENCES modules (id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_materials_video_url CHECK (material_type <> 'video' OR video_url IS NOT NULL),
  CONSTRAINT chk_materials_quiz_questions CHECK (material_type <> 'quiz' OR quiz_questions IS NOT NULL),
  CONSTRAINT chk_materials_passing_score CHECK (passing_score IS NULL OR passing_score <= 100)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 7. pretests : Pretest sebelum mulai kelas (1 kelas = 1 pretest)
-- ---------------------------------------------------------------------
CREATE TABLE pretests (
  id               INT UNSIGNED     NOT NULL AUTO_INCREMENT,
  course_id        INT UNSIGNED     NOT NULL,
  title            VARCHAR(150)     NOT NULL,
  instructions     TEXT             NULL,
  duration_minutes SMALLINT UNSIGNED NOT NULL DEFAULT 15,
  passing_score    TINYINT UNSIGNED NOT NULL DEFAULT 80,
  questions        JSON             NOT NULL,
  created_at       DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_pretests_course_id UNIQUE (course_id),
  CONSTRAINT fk_pretests_courses FOREIGN KEY (course_id)
    REFERENCES courses (id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_pretests_passing_score CHECK (passing_score <= 100)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 8. orders : Order pembelian kelas (1 order = 1 kelas)
-- ---------------------------------------------------------------------
CREATE TABLE orders (
  id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id        BIGINT UNSIGNED NOT NULL,
  course_id      INT UNSIGNED    NOT NULL,
  invoice_number VARCHAR(30)     NOT NULL,
  course_price   DECIMAL(12, 2)  NOT NULL,
  admin_fee      DECIMAL(12, 2)  NOT NULL DEFAULT 0.00,
  total_amount   DECIMAL(12, 2)  NOT NULL,
  status         ENUM('pending', 'paid', 'failed', 'expired', 'cancelled') NOT NULL DEFAULT 'pending',
  expired_at     DATETIME        NOT NULL,
  paid_at        DATETIME        NULL,
  created_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at     DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_orders_invoice_number UNIQUE (invoice_number),
  INDEX idx_orders_user_id_status_created_at (user_id, status, created_at),
  INDEX idx_orders_course_id (course_id),
  CONSTRAINT fk_orders_users FOREIGN KEY (user_id)
    REFERENCES users (id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_orders_courses FOREIGN KEY (course_id)
    REFERENCES courses (id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_orders_total_amount CHECK (total_amount = course_price + admin_fee AND total_amount >= 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 9. payments : Pembayaran untuk satu order (bisa coba ulang -> 1:N)
-- ---------------------------------------------------------------------
CREATE TABLE payments (
  id                 BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id           BIGINT UNSIGNED NOT NULL,
  payment_method     ENUM('bank_transfer', 'virtual_account', 'e_wallet', 'credit_card') NOT NULL,
  payment_channel    VARCHAR(30)     NOT NULL,
  provider_reference VARCHAR(100)    NULL,
  va_number          VARCHAR(30)     NULL,
  amount             DECIMAL(12, 2)  NOT NULL,
  status             ENUM('pending', 'success', 'failed', 'expired') NOT NULL DEFAULT 'pending',
  paid_at            DATETIME        NULL,
  created_at         DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at         DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_payments_provider_reference UNIQUE (provider_reference),
  INDEX idx_payments_order_id_status (order_id, status),
  CONSTRAINT fk_payments_orders FOREIGN KEY (order_id)
    REFERENCES orders (id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_payments_amount CHECK (amount >= 0)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 10. enrollments : Kelas Saya (user yang sudah punya akses ke kelas)
-- ---------------------------------------------------------------------
CREATE TABLE enrollments (
  id               BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
  user_id          BIGINT UNSIGNED  NOT NULL,
  course_id        INT UNSIGNED     NOT NULL,
  order_id         BIGINT UNSIGNED  NULL,
  status           ENUM('in_progress', 'completed') NOT NULL DEFAULT 'in_progress',
  progress_percent TINYINT UNSIGNED NOT NULL DEFAULT 0,
  enrolled_at      DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_accessed_at DATETIME         NULL,
  completed_at     DATETIME         NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_enrollments_user_id_course_id UNIQUE (user_id, course_id),
  CONSTRAINT uq_enrollments_order_id UNIQUE (order_id),
  INDEX idx_enrollments_course_id (course_id),
  INDEX idx_enrollments_user_id_status (user_id, status),
  CONSTRAINT fk_enrollments_users FOREIGN KEY (user_id)
    REFERENCES users (id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_enrollments_courses FOREIGN KEY (course_id)
    REFERENCES courses (id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_enrollments_orders FOREIGN KEY (order_id)
    REFERENCES orders (id) ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT chk_enrollments_progress_percent CHECK (progress_percent <= 100)
) ENGINE = InnoDB;

-- ---------------------------------------------------------------------
-- 11. reviews : ulasan + rating kelas dari user
-- ---------------------------------------------------------------------
CREATE TABLE reviews (
  id         BIGINT UNSIGNED  NOT NULL AUTO_INCREMENT,
  user_id    BIGINT UNSIGNED  NOT NULL,
  course_id  INT UNSIGNED     NOT NULL,
  rating     TINYINT UNSIGNED NOT NULL,
  comment    TEXT             NULL,
  created_at DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  CONSTRAINT uq_reviews_user_id_course_id UNIQUE (user_id, course_id),
  INDEX idx_reviews_course_id_created_at (course_id, created_at),
  CONSTRAINT fk_reviews_users FOREIGN KEY (user_id)
    REFERENCES users (id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_reviews_courses FOREIGN KEY (course_id)
    REFERENCES courses (id) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5)
) ENGINE = InnoDB;
