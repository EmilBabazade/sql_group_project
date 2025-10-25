Data from https://agdatacommons.nal.usda.gov/articles/dataset/Data_from_USDA_ARS_Central_Plains_Experimental_Range_CPER_near_Nunn_CO_Cattle_weight_gains_managed_with_light_moderate_and_heavy_grazing_intensities/25217282?utm_source=chatgpt.com&file=44540189

# Cattle Grazing Database (USDA ARS CPER, 2000–2019)

## Overview
Relational database of individual cattle grazing records from the USDA ARS Central Plains Experimental Range (CPER), 2000–2019. 

Each record links an animal to a specific grazing season (year × pasture × treatment) with start/end weights, shrink, and computed gains.
---

## Schema (SQLite)

### farm
- farm_id (PK)
- name
- location

### pasture
- pasture_id (PK)
- farm_id (FK → farm.farm_id)
- pasture_code
- unique: (farm_id, pasture_code)

### treatment
- treatment_id (PK)
- name: 'light' | 'moderate' | 'heavy'
- unique: (name)

### animal
- animal_id (PK)
- tag_number (from CSV “Tag”; keep as TEXT)
- tag_color (from CSV “Tag.Color”)
- animal_type: 'heifer' | 'steer' | 'cow' | 'bull' | 'unknown'
- owner: 'Local' | 'Non-local' | NULL
- unique: (tag_number, tag_color)

### season  (one per year × pasture × treatment)
- season_id (PK)
- year (integer study year)
- pasture_id (FK)
- treatment_id (FK)
- allocation_no (CSV “Allocation.number”)
- season_on (CSV “Season.on.date”, ISO YYYY-MM-DD)
- season_off (CSV “Season.off.date”)
- season_days (CSV “Season.Days”)
- unique: (year, pasture_id, treatment_id)
- check: season_off ≥ season_on

### grazing_assignment  (per animal per season)
- assignment_id (PK)
- animal_id (FK)
- season_id (FK)
- actual_on (CSV “Actual.on.date”)
- actual_off (CSV “Actual.off.date”)
- on_weight, on_shrink
- off_weight, off_shrink
- gain_shrunk, adg_shrunk
- qaqc_notes (CSV “QAQC.Notes”)
- use_flag: 1 = include, 0 = exclude
- unique: (animal_id, season_id)
- check: actual_off ≥ actual_on

### stage_cper
Just the csv data directly injected into an sql table to make inserting data to other tables easier. Its not part of the database, its just for utility sake.
---

## Relationships
farm 1 -- n pasture
pasture 1 -- n season n -- 1 treatment
season 1 -- n grazing_assigment n -- 1 animal

![alt text](image.png)