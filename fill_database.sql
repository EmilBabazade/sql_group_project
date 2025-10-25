INSERT INTO farm (name, location) VALUES ('USDA ARS CPER','Nunn, CO');

INSERT OR IGNORE INTO pasture (farm_id, pasture_code)
SELECT 1, Pasture FROM (SELECT DISTINCT "Pasture" AS Pasture FROM stage_cper);

INSERT OR IGNORE INTO treatment (name)
SELECT DISTINCT lower("Treatment") FROM stage_cper;

INSERT OR IGNORE INTO animal (tag_number, tag_color, animal_type, owner)
SELECT DISTINCT
  "Tag",
  COALESCE("Tag.Color",''),
  CASE lower("Type")
       WHEN 'heifer' THEN 'heifer' WHEN 'steer' THEN 'steer'
       WHEN 'cow' THEN 'cow' WHEN 'bull' THEN 'bull' ELSE 'unknown' END,
  CASE when "Owner" in ('Local','Non-local') then "Owner" end
FROM stage_cper;

INSERT OR IGNORE INTO season (
  year, pasture_id, treatment_id, allocation_no, season_on, season_off, season_days
)
SELECT s."Year", p.pasture_id, t.treatment_id, s."Allocation.number",
       s."Season.on.date", s."Season.off.date", s."Season.Days"
FROM (SELECT DISTINCT "Year","Pasture","Treatment","Allocation.number",
                     "Season.on.date","Season.off.date","Season.Days"
      FROM stage_cper) s
JOIN pasture   p ON p.pasture_code = s."Pasture" AND p.farm_id = 1
JOIN treatment t ON t.name = lower(s."Treatment");

INSERT OR REPLACE INTO grazing_assignment (
  animal_id, season_id, actual_on, actual_off,
  on_weight, on_shrink, off_weight, off_shrink,
  gain_shrunk, adg_shrunk, qaqc_notes, use_flag
)
SELECT a.animal_id, se.season_id, sc."Actual.on.date", sc."Actual.off.date",
       sc."on_Weight", sc."on_Shrink", sc."off_Weight", sc."off_Shrink",
       sc."Gain_shrunk", sc."ADG_shrunk", sc."QAQC.Notes", COALESCE(sc."Use.Flag",1)
FROM stage_cper sc
JOIN animal a   ON a.tag_number = sc."Tag" AND a.tag_color = COALESCE(sc."Tag.Color",'')
JOIN pasture p  ON p.pasture_code = sc."Pasture" AND p.farm_id = 1
JOIN treatment t ON t.name = lower(sc."Treatment")
JOIN season se  ON se.year = sc."Year" AND se.pasture_id = p.pasture_id AND se.treatment_id = t.treatment_id;