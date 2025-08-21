-- =====================================================================
-- RiwiCommunity – PostgreSQL schema (fixed)
-- =====================================================================

BEGIN;

-- --------------------------------------------------
-- Drop (safe re-run)
-- --------------------------------------------------
DROP TABLE IF EXISTS event_registrations CASCADE;
DROP TABLE IF EXISTS events CASCADE;

DROP TABLE IF EXISTS project_votes CASCADE;
DROP TABLE IF EXISTS project_comments CASCADE;
DROP TABLE IF EXISTS project_submissions CASCADE;
DROP TABLE IF EXISTS project_templates CASCADE;

DROP TABLE IF EXISTS hackathon_scores CASCADE;
DROP TABLE IF EXISTS hackathon_participants CASCADE;
DROP TABLE IF EXISTS hackathons CASCADE;

DROP TABLE IF EXISTS submissions CASCADE;

DROP TABLE IF EXISTS group_members CASCADE;
DROP TABLE IF EXISTS groups CASCADE;

DROP TABLE IF EXISTS clans CASCADE;

DROP TABLE IF EXISTS user_badges CASCADE;
DROP TABLE IF EXISTS badges CASCADE;

DROP TABLE IF EXISTS user_skills CASCADE;
DROP TABLE IF EXISTS skills CASCADE;

DROP TABLE IF EXISTS user_roles CASCADE;
DROP TABLE IF EXISTS tl_areas CASCADE;
DROP TABLE IF EXISTS roles CASCADE;

DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS cohorts CASCADE;
DROP TABLE IF EXISTS cities CASCADE;

-- ======================== // STRONG TABLES // ========================

CREATE TABLE cities(
    id_city SERIAL PRIMARY KEY,
    name VARCHAR(30) NOT NULL UNIQUE
);

CREATE TABLE cohorts(
    id_cohort SERIAL PRIMARY KEY,
    start_date DATE,
    end_date DATE,
    CONSTRAINT cohorts_date_chk CHECK (
      start_date IS NULL OR end_date IS NULL OR end_date >= start_date
    )
);

CREATE TABLE roles(
    id_role SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE           -- e.g. 'coder','tutor','tl'
);

CREATE TABLE tl_areas(
    id_tl_area SERIAL PRIMARY KEY,
    name VARCHAR(20) NOT NULL UNIQUE    -- e.g. 'english','development','life_skills'
);

CREATE TABLE skills(
    id_skill SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE badges(
    id_badge SERIAL PRIMARY KEY,
    name TEXT UNIQUE NOT NULL,
    description TEXT,
    points INT DEFAULT 0
);

CREATE TABLE challenges(
    id_challenge SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT,
    difficulty TEXT CHECK (difficulty IN ('beginner','intermediate','advanced')),
    start_date DATE,
    end_date DATE,
    CONSTRAINT challenges_date_chk CHECK (
      start_date IS NULL OR end_date IS NULL OR end_date >= start_date
    )
);

CREATE TABLE project_templates (
    id_template SERIAL PRIMARY KEY,
    title TEXT NOT NULL,
    description TEXT,
    requirements JSONB, -- ["CRUD tasks","Drag&Drop support"]
    tech JSONB          -- ["javascript","node","css"]
);

-- ======================== // WEAK TABLES // ========================

-- users SIN id_clan (lo añadimos luego de crear clans)
CREATE TABLE users(
    id_user SERIAL PRIMARY KEY,
    id_city INT REFERENCES cities(id_city) ON DELETE SET NULL,
    id_cohort INT REFERENCES cohorts(id_cohort) ON DELETE SET NULL,
    first_name VARCHAR(20) NOT NULL,
    middle_name VARCHAR(20),
    first_surname VARCHAR(20) NOT NULL,
    second_surname VARCHAR(20),
    email VARCHAR(200) NOT NULL,
    password_user VARCHAR(256) NOT NULL, -- guardar HASH
    photo_url TEXT,
    bio TEXT
);
-- unicidad de email (case-insensitive)
CREATE UNIQUE INDEX ux_users_email_lower ON users ((lower(email)));

-- Ad-hoc Groups (antes que submissions)
CREATE TABLE groups (
    id_group SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    id_creator INT REFERENCES users(id_user) ON DELETE SET NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE group_members (
    id_group INT REFERENCES groups(id_group) ON DELETE CASCADE,
    id_user INT REFERENCES users(id_user) ON DELETE CASCADE,
    role TEXT CHECK (role IN ('leader','member')) DEFAULT 'member',
    joined_at TIMESTAMPTZ DEFAULT NOW(),
    PRIMARY KEY (id_group, id_user)
);

-- Clanes (después de users para FK de tutor)
CREATE TABLE clans (
    id_clan SERIAL PRIMARY KEY,
    name TEXT UNIQUE NOT NULL, -- 'Macondo','Tayrona'
    shift TEXT CHECK (shift IN ('AM','PM')),
    id_tutor INT REFERENCES users(id_user) ON DELETE SET NULL, -- 1 tutor
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Ahora sí, enlazar users -> clans
ALTER TABLE users
  ADD COLUMN id_clan INT REFERENCES clans(id_clan) ON DELETE SET NULL;

-- ================== // REVISAR CON DETENIMIENTO // =========================

CREATE TABLE submissions (
    id_submission SERIAL PRIMARY KEY,
    id_challenge INT REFERENCES challenges(id_challenge) ON DELETE CASCADE,
    id_user INT REFERENCES users(id_user),        -- individual
    id_group INT REFERENCES groups(id_group),     -- group
    CHECK ((id_user IS NOT NULL) <> (id_group IS NOT NULL)),  -- XOR
    repo_url TEXT,
    screenshots JSONB,                        -- array of image URLs
    notes TEXT,
    status TEXT CHECK (status IN ('submitted','pending')) DEFAULT 'submitted',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE hackathons (
    id_hackathon SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    description TEXT,
    start_at TIMESTAMPTZ,
    end_at TIMESTAMPTZ,
    status TEXT CHECK (status IN ('upcoming','ongoing','finished')) DEFAULT 'upcoming',
    created_by INT REFERENCES users(id_user) ON DELETE SET NULL, -- (ideal: TL)
    allow_teams BOOLEAN DEFAULT TRUE,
    CONSTRAINT hackathons_time_chk CHECK (
      start_at IS NULL OR end_at IS NULL OR end_at >= start_at
    )
);

CREATE TABLE hackathon_participants (
    id_participant SERIAL PRIMARY KEY,
    id_hackathon INT REFERENCES hackathons(id_hackathon) ON DELETE CASCADE,
    id_user INT REFERENCES users(id_user),
    id_group INT REFERENCES groups(id_group),
    CHECK ((id_user IS NOT NULL) <> (id_group IS NOT NULL)),
    UNIQUE (id_hackathon, id_user),
    UNIQUE (id_hackathon, id_group)
);

CREATE TABLE hackathon_scores (
    id_score SERIAL PRIMARY KEY,
    id_hackathon INT REFERENCES hackathons(id_hackathon) ON DELETE CASCADE,
    id_participant INT REFERENCES hackathon_participants(id_participant) ON DELETE CASCADE,
    scores JSONB, -- { "functionality": 40, "design": 35 }
    total NUMERIC NOT NULL,
    UNIQUE (id_hackathon, id_participant)
);

CREATE TABLE project_submissions (
    id_submission SERIAL PRIMARY KEY,
    id_template INT REFERENCES project_templates(id_template) ON DELETE CASCADE,
    id_user INT REFERENCES users(id_user),
    id_group INT REFERENCES groups(id_group),
    CHECK ((id_user IS NOT NULL) <> (id_group IS NOT NULL)),
    repo_url TEXT,
    demo_url TEXT,
    screenshots JSONB,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE project_comments (
    id_comment SERIAL PRIMARY KEY,
    id_submission INT REFERENCES project_submissions(id_submission) ON DELETE CASCADE,
    id_user INT REFERENCES users(id_user),
    body TEXT NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE project_votes (
    id_vote SERIAL PRIMARY KEY,
    id_submission INT REFERENCES project_submissions(id_submission) ON DELETE CASCADE,
    id_user INT REFERENCES users(id_user),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (id_submission, id_user)
);

CREATE TABLE events (
    id_event SERIAL PRIMARY KEY,
    type TEXT CHECK (type IN ('tutoring','life_skills','english')) NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    event_date DATE NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    id_tutor INT REFERENCES users(id_user) ON DELETE SET NULL, -- tutor o TL
    created_at TIMESTAMPTZ DEFAULT NOW(),
    CONSTRAINT events_time_chk CHECK (end_time > start_time)
);

CREATE TABLE event_registrations (
    registration_id SERIAL PRIMARY KEY,
    id_event INT REFERENCES events(id_event) ON DELETE CASCADE,
    id_user INT REFERENCES users(id_user) ON DELETE CASCADE,
    status TEXT CHECK (status IN ('registered','attended','missed')) DEFAULT 'registered',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (id_event, id_user)
);

-- ======================== // PIVOT TABLES // ========================

-- user_roles: usar PK artificial + unicidad parcial
CREATE TABLE user_roles(
    id_user_role SERIAL PRIMARY KEY,
    id_user INT REFERENCES users(id_user) ON DELETE CASCADE,
    id_role INT REFERENCES roles(id_role) ON DELETE CASCADE,
    id_tl_area INT REFERENCES tl_areas(id_tl_area)
);

-- único (user,role) cuando id_tl_area IS NULL
CREATE UNIQUE INDEX ux_user_roles_user_role
  ON user_roles (id_user, id_role)
  WHERE id_tl_area IS NULL;

-- único (user,role,area) cuando area NO es NULL
CREATE UNIQUE INDEX ux_user_roles_user_role_area
  ON user_roles (id_user, id_role, id_tl_area)
  WHERE id_tl_area IS NOT NULL;

CREATE TABLE user_skills(
    id_user INT REFERENCES users(id_user) ON DELETE CASCADE,
    id_skill INT REFERENCES skills(id_skill) ON DELETE CASCADE,
    level SMALLINT CHECK (level BETWEEN 1 AND 5),
    PRIMARY KEY (id_user, id_skill)
);

CREATE TABLE user_badges(
    id_user INT REFERENCES users(id_user) ON DELETE CASCADE,
    id_badge INT REFERENCES badges(id_badge) ON DELETE CASCADE,
    awarded_at TIMESTAMPTZ DEFAULT NOW(),
    awarded_by INT REFERENCES users(id_user),
    PRIMARY KEY (id_user, id_badge)
);

-- ======================== // TRIGGERS // ========================

-- Enforce max 5 members per group
CREATE OR REPLACE FUNCTION trg_group_members_limit()
RETURNS TRIGGER AS $$
DECLARE
  member_count INT;
BEGIN
  SELECT COUNT(*) INTO member_count FROM group_members WHERE id_group = NEW.id_group;
  IF member_count >= 5 THEN
    RAISE EXCEPTION 'Group % already has 5 members', NEW.id_group;
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_group_members_cap ON group_members;
CREATE TRIGGER trg_group_members_cap
BEFORE INSERT ON group_members
FOR EACH ROW EXECUTE FUNCTION trg_group_members_limit();

-- ======================== // INDEXES UTILES // ========================

CREATE INDEX idx_submissions_challenge_created
  ON submissions (id_challenge, created_at DESC);

CREATE INDEX idx_proj_submissions_template_created
  ON project_submissions (id_template, created_at DESC);

CREATE INDEX idx_hk_scores_total
  ON hackathon_scores (id_hackathon, total DESC);

CREATE INDEX idx_events_date
  ON events (event_date);

CREATE INDEX idx_group_members_group
  ON group_members (id_group);

CREATE INDEX idx_user_skills_user
  ON user_skills (id_user);

COMMIT;
