PRAGMA foreign_keys = ON;

-- Lookup tables
CREATE TABLE farm (
  farm_id   INTEGER PRIMARY KEY,
  name      TEXT NOT NULL,
  location  TEXT
);

CREATE TABLE pasture (
  pasture_id   INTEGER PRIMARY KEY,
  farm_id      INTEGER NOT NULL REFERENCES farm(farm_id),
  pasture_code TEXT NOT NULL,
  UNIQUE (farm_id, pasture_code)
);

CREATE TABLE treatment (
  treatment_id INTEGER PRIMARY KEY,
  name TEXT NOT NULL CHECK (name IN ('light','moderate','heavy')),
  UNIQUE (name)
);

-- Animals
CREATE TABLE animal (
  animal_id   INTEGER PRIMARY KEY,
  tag_number  TEXT NOT NULL,        -- Tag (keep TEXT; some tags look numeric but treat as string)
  tag_color   TEXT NOT NULL,        -- Tag.Color
  animal_type TEXT NOT NULL CHECK (animal_type IN ('heifer','steer','cow','bull','unknown')) DEFAULT 'unknown',
  owner       TEXT CHECK (owner IN ('Local','Non-local')),
  UNIQUE (tag_number, tag_color)
);

-- Season (per Year x Pasture x Treatment)
CREATE TABLE season (
  season_id     INTEGER PRIMARY KEY,
  year          INTEGER NOT NULL,
  pasture_id    INTEGER NOT NULL REFERENCES pasture(pasture_id),
  treatment_id  INTEGER NOT NULL REFERENCES treatment(treatment_id),
  allocation_no INTEGER,            -- Allocation.number
  season_on     TEXT NOT NULL,      -- Season.on.date  (YYYY-MM-DD)
  season_off    TEXT NOT NULL,      -- Season.off.date
  season_days   INTEGER NOT NULL,   -- Season.Days
  UNIQUE (year, pasture_id, treatment_id),
  CHECK (date(season_off) >= date(season_on))
);

-- Per-animal participation with weights
CREATE TABLE grazing_assignment (
  assignment_id INTEGER PRIMARY KEY,
  animal_id     INTEGER NOT NULL REFERENCES animal(animal_id),
  season_id     INTEGER NOT NULL REFERENCES season(season_id),
  actual_on     TEXT NOT NULL,      -- Actual.on.date
  actual_off    TEXT NOT NULL,      -- Actual.off.date
  on_weight     REAL NOT NULL,
  on_shrink     REAL NOT NULL DEFAULT 0,
  off_weight    REAL NOT NULL,
  off_shrink    REAL NOT NULL DEFAULT 0,
  gain_shrunk   REAL,
  adg_shrunk    REAL,
  qaqc_notes    TEXT,
  use_flag      INTEGER NOT NULL DEFAULT 1,  -- 1=use, 0=exclude
  UNIQUE (animal_id, season_id),
  CHECK (date(actual_off) >= date(actual_on))
);

CREATE INDEX idx_season_year ON season(year);
CREATE INDEX idx_ga_season   ON grazing_assignment(season_id);
CREATE INDEX idx_ga_animal   ON grazing_assignment(animal_id);


-- Staging table that mirrors the CSV header exactly
CREATE TABLE stage_cper (
  "Concatenate"       TEXT,
  "Year"              INTEGER,
  "Pasture"           TEXT,
  "Treatment"         TEXT,
  "Allocation.number" INTEGER,
  "Type"              TEXT,
  "Owner"             TEXT,
  "Tag.Color"         TEXT,
  "Tag"               TEXT,
  "QAQC.Notes"        TEXT,
  "Actual.on.date"    TEXT,
  "Actual.off.date"   TEXT,
  "Season.on.date"    TEXT,
  "Season.off.date"   TEXT,
  "Season.Days"       INTEGER,
  "on_Weight"         REAL,
  "on_Shrink"         REAL,
  "off_Weight"        REAL,
  "off_Shrink"        REAL,
  "Gain_shrunk"       REAL,
  "ADG_shrunk"        REAL,
  "Use.Flag"          INTEGER
);
