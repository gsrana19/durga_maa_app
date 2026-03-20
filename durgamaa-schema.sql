-- DurgaMaa PostgreSQL schema
-- Run with: psql -U <user> -d <db_name> -f durgamaa-schema.sql

BEGIN;

-- 1) Master location tables
CREATE TABLE IF NOT EXISTS countries (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    code VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS states (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    code VARCHAR(50),
    country_id BIGINT NOT NULL,
    CONSTRAINT fk_states_country
        FOREIGN KEY (country_id) REFERENCES countries (id) ON DELETE RESTRICT
);

CREATE INDEX IF NOT EXISTS idx_states_country_id ON states (country_id);

CREATE TABLE IF NOT EXISTS districts (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    state_id BIGINT NOT NULL,
    CONSTRAINT fk_districts_state
        FOREIGN KEY (state_id) REFERENCES states (id) ON DELETE RESTRICT
);

CREATE INDEX IF NOT EXISTS idx_districts_state_id ON districts (state_id);

CREATE TABLE IF NOT EXISTS thanas (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    district_id BIGINT NOT NULL,
    CONSTRAINT fk_thanas_district
        FOREIGN KEY (district_id) REFERENCES districts (id) ON DELETE RESTRICT
);

CREATE INDEX IF NOT EXISTS idx_thanas_district_id ON thanas (district_id);

CREATE TABLE IF NOT EXISTS villages (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    thana_id BIGINT NOT NULL,
    active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_villages_thana
        FOREIGN KEY (thana_id) REFERENCES thanas (id) ON DELETE RESTRICT
);

CREATE INDEX IF NOT EXISTS idx_villages_thana_id ON villages (thana_id);

-- 2) Auth/admin
CREATE TABLE IF NOT EXISTS users (
    id BIGSERIAL PRIMARY KEY,
    user_id VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL,
    last_login_time TIMESTAMP
);

-- 3) Donations
CREATE TABLE IF NOT EXISTS donations (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(50) NOT NULL,
    amount NUMERIC(19,2) NOT NULL CHECK (amount > 0),
    country_id BIGINT NOT NULL,
    state_id BIGINT NOT NULL,
    district_id BIGINT NOT NULL,
    thana_id BIGINT NOT NULL,
    village_id BIGINT,
    custom_village_name VARCHAR(255),
    city VARCHAR(255),
    show_public BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL,
    CONSTRAINT fk_donations_country FOREIGN KEY (country_id) REFERENCES countries (id) ON DELETE RESTRICT,
    CONSTRAINT fk_donations_state FOREIGN KEY (state_id) REFERENCES states (id) ON DELETE RESTRICT,
    CONSTRAINT fk_donations_district FOREIGN KEY (district_id) REFERENCES districts (id) ON DELETE RESTRICT,
    CONSTRAINT fk_donations_thana FOREIGN KEY (thana_id) REFERENCES thanas (id) ON DELETE RESTRICT,
    CONSTRAINT fk_donations_village FOREIGN KEY (village_id) REFERENCES villages (id) ON DELETE RESTRICT
);

CREATE INDEX IF NOT EXISTS idx_donations_country_id ON donations (country_id);
CREATE INDEX IF NOT EXISTS idx_donations_state_id ON donations (state_id);
CREATE INDEX IF NOT EXISTS idx_donations_district_id ON donations (district_id);
CREATE INDEX IF NOT EXISTS idx_donations_thana_id ON donations (thana_id);
CREATE INDEX IF NOT EXISTS idx_donations_village_id ON donations (village_id);
CREATE INDEX IF NOT EXISTS idx_donations_created_at ON donations (created_at);

CREATE TABLE IF NOT EXISTS donation_confirmations (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255),
    mobile VARCHAR(50),
    amount NUMERIC(19,2) NOT NULL CHECK (amount > 0),
    method VARCHAR(100) NOT NULL,
    utr VARCHAR(255) UNIQUE,
    transaction_screenshot VARCHAR(500),
    message TEXT,
    purpose VARCHAR(255),
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL,
    verified_at TIMESTAMP,
    verified_by VARCHAR(255),
    admin_note TEXT,
    CONSTRAINT chk_donation_confirmation_status CHECK (status IN ('PENDING', 'VERIFIED', 'REJECTED'))
);

CREATE INDEX IF NOT EXISTS idx_donation_confirmations_status ON donation_confirmations (status);
CREATE INDEX IF NOT EXISTS idx_donation_confirmations_created_at ON donation_confirmations (created_at);

-- 4) Updates and media
CREATE TABLE IF NOT EXISTS updates (
    id BIGSERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    image_url VARCHAR(500),
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    is_published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS update_images (
    update_id BIGINT NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    CONSTRAINT fk_update_images_update FOREIGN KEY (update_id) REFERENCES updates (id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_update_images_update_id ON update_images (update_id);

CREATE TABLE IF NOT EXISTS events (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    name_hi VARCHAR(255) NOT NULL,
    date_range VARCHAR(255) NOT NULL,
    date_range_hi VARCHAR(255) NOT NULL,
    short_description TEXT NOT NULL,
    short_description_hi TEXT NOT NULL,
    morning_schedule TEXT NOT NULL,
    morning_schedule_hi TEXT NOT NULL,
    afternoon_schedule TEXT NOT NULL,
    afternoon_schedule_hi TEXT NOT NULL,
    evening_schedule TEXT NOT NULL,
    evening_schedule_hi TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS event_media (
    id BIGSERIAL PRIMARY KEY,
    event_id BIGINT NOT NULL,
    media_url VARCHAR(500) NOT NULL,
    media_type VARCHAR(20) NOT NULL,
    original_name VARCHAR(255),
    created_at TIMESTAMP NOT NULL,
    deleted BOOLEAN NOT NULL DEFAULT FALSE,
    deleted_at TIMESTAMP,
    CONSTRAINT fk_event_media_event FOREIGN KEY (event_id) REFERENCES events (id) ON DELETE CASCADE,
    CONSTRAINT chk_event_media_type CHECK (media_type IN ('IMAGE', 'VIDEO'))
);

CREATE INDEX IF NOT EXISTS idx_event_media_event_id ON event_media (event_id);
CREATE INDEX IF NOT EXISTS idx_event_media_deleted ON event_media (deleted);

-- 5) Temple management tables
CREATE TABLE IF NOT EXISTS expenses (
    id BIGSERIAL PRIMARY KEY,
    description VARCHAR(255) NOT NULL,
    amount NUMERIC(19,2) NOT NULL,
    category VARCHAR(255),
    notes TEXT,
    purchase_date DATE NOT NULL,
    supporting_document VARCHAR(500),
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS team_members (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    position VARCHAR(255) NOT NULL,
    mobile_number VARCHAR(50),
    image_url VARCHAR(500) NOT NULL,
    original_file_name VARCHAR(255),
    display_order INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS sankalpam (
    id BIGSERIAL PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    gotra VARCHAR(255),
    city VARCHAR(255),
    prayer TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS prasad_sponsorships (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    occasion VARCHAR(255),
    preferred_date DATE NOT NULL,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

-- 6) Booking/service tables
CREATE TABLE IF NOT EXISTS seva_bookings (
    id BIGSERIAL PRIMARY KEY,
    seva_name VARCHAR(255) NOT NULL,
    booking_date DATE NOT NULL,
    devotee_name VARCHAR(255) NOT NULL,
    gotra VARCHAR(255),
    phone_or_email VARCHAR(255) NOT NULL,
    special_intentions TEXT,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS special_pujas (
    id BIGSERIAL PRIMARY KEY,
    puja_type VARCHAR(255) NOT NULL,
    devotee_name VARCHAR(255) NOT NULL,
    gotra VARCHAR(255),
    city VARCHAR(255),
    preferred_date DATE NOT NULL,
    time_slot VARCHAR(100) NOT NULL,
    intention TEXT NOT NULL,
    status VARCHAR(50) DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS abhishekam_bookings (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    gotra VARCHAR(255),
    preferred_date DATE NOT NULL,
    family_members INTEGER,
    status VARCHAR(50) DEFAULT 'PENDING',
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS flower_offerings (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    date DATE NOT NULL,
    flower_type VARCHAR(255),
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS morning_aarti_visits (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    visit_date DATE NOT NULL,
    family_members INTEGER,
    created_at TIMESTAMP NOT NULL,
    updated_at TIMESTAMP NOT NULL
);

-- 7) Seed data for core master tables (idempotent)
-- Countries
INSERT INTO countries (name, code)
SELECT 'India', 'IN'
WHERE NOT EXISTS (
    SELECT 1 FROM countries WHERE name = 'India'
);

-- States (under India)
INSERT INTO states (name, code, country_id)
SELECT 'Jharkhand', 'JH', c.id
FROM countries c
WHERE c.name = 'India'
  AND NOT EXISTS (
      SELECT 1 FROM states s
      WHERE s.name = 'Jharkhand' AND s.country_id = c.id
  );

INSERT INTO states (name, code, country_id)
SELECT 'Bihar', 'BR', c.id
FROM countries c
WHERE c.name = 'India'
  AND NOT EXISTS (
      SELECT 1 FROM states s
      WHERE s.name = 'Bihar' AND s.country_id = c.id
  );

INSERT INTO states (name, code, country_id)
SELECT 'West Bengal', 'WB', c.id
FROM countries c
WHERE c.name = 'India'
  AND NOT EXISTS (
      SELECT 1 FROM states s
      WHERE s.name = 'West Bengal' AND s.country_id = c.id
  );

INSERT INTO states (name, code, country_id)
SELECT 'Uttar Pradesh', 'UP', c.id
FROM countries c
WHERE c.name = 'India'
  AND NOT EXISTS (
      SELECT 1 FROM states s
      WHERE s.name = 'Uttar Pradesh' AND s.country_id = c.id
  );

-- Districts
INSERT INTO districts (name, state_id)
SELECT 'Hazaribag', s.id
FROM states s
WHERE s.name = 'Jharkhand'
  AND NOT EXISTS (
      SELECT 1 FROM districts d
      WHERE d.name = 'Hazaribag' AND d.state_id = s.id
  );

INSERT INTO districts (name, state_id)
SELECT 'Ranchi', s.id
FROM states s
WHERE s.name = 'Jharkhand'
  AND NOT EXISTS (
      SELECT 1 FROM districts d
      WHERE d.name = 'Ranchi' AND d.state_id = s.id
  );

INSERT INTO districts (name, state_id)
SELECT 'Dhanbad', s.id
FROM states s
WHERE s.name = 'Jharkhand'
  AND NOT EXISTS (
      SELECT 1 FROM districts d
      WHERE d.name = 'Dhanbad' AND d.state_id = s.id
  );

INSERT INTO districts (name, state_id)
SELECT 'Patna', s.id
FROM states s
WHERE s.name = 'Bihar'
  AND NOT EXISTS (
      SELECT 1 FROM districts d
      WHERE d.name = 'Patna' AND d.state_id = s.id
  );

INSERT INTO districts (name, state_id)
SELECT 'Gaya', s.id
FROM states s
WHERE s.name = 'Bihar'
  AND NOT EXISTS (
      SELECT 1 FROM districts d
      WHERE d.name = 'Gaya' AND d.state_id = s.id
  );

-- Thanas
INSERT INTO thanas (name, district_id)
SELECT 'Ichak', d.id
FROM districts d
WHERE d.name = 'Hazaribag'
  AND NOT EXISTS (
      SELECT 1 FROM thanas t
      WHERE t.name = 'Ichak' AND t.district_id = d.id
  );

INSERT INTO thanas (name, district_id)
SELECT 'Hazaribag', d.id
FROM districts d
WHERE d.name = 'Hazaribag'
  AND NOT EXISTS (
      SELECT 1 FROM thanas t
      WHERE t.name = 'Hazaribag' AND t.district_id = d.id
  );

INSERT INTO thanas (name, district_id)
SELECT 'Kanke', d.id
FROM districts d
WHERE d.name = 'Ranchi'
  AND NOT EXISTS (
      SELECT 1 FROM thanas t
      WHERE t.name = 'Kanke' AND t.district_id = d.id
  );

INSERT INTO thanas (name, district_id)
SELECT 'Ranchi', d.id
FROM districts d
WHERE d.name = 'Ranchi'
  AND NOT EXISTS (
      SELECT 1 FROM thanas t
      WHERE t.name = 'Ranchi' AND t.district_id = d.id
  );

-- Villages
INSERT INTO villages (name, thana_id, active)
SELECT 'Mangura', t.id, TRUE
FROM thanas t
WHERE t.name = 'Ichak'
  AND NOT EXISTS (
      SELECT 1 FROM villages v
      WHERE v.name = 'Mangura' AND v.thana_id = t.id
  );

INSERT INTO villages (name, thana_id, active)
SELECT 'Ichak', t.id, TRUE
FROM thanas t
WHERE t.name = 'Ichak'
  AND NOT EXISTS (
      SELECT 1 FROM villages v
      WHERE v.name = 'Ichak' AND v.thana_id = t.id
  );

INSERT INTO villages (name, thana_id, active)
SELECT 'Katkamsandi', t.id, TRUE
FROM thanas t
WHERE t.name = 'Ichak'
  AND NOT EXISTS (
      SELECT 1 FROM villages v
      WHERE v.name = 'Katkamsandi' AND v.thana_id = t.id
  );

COMMIT;

