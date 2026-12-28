---
layout: default
title: Optum EHR Drug Exposure 
nav_order: 8
parent: Optum EHR
description: "Drug Exposure End Date Imputation"

---

# Optum EHR Drug Exposure End Date Imputation

Due to the nature of EHR data most days_supply fields are input as zero.

DRUG_EXPOSURE_END_DATE is therefore imputed using a hierarchy of record-level and average-based placeholders. The approach was developed by Patrick and Mitch, and the SQL is available in this repo: [optum_ehr_drug_exposure_end_date_imputation.sql](sql/optum_ehr_drug_exposure_end_date_imputation.sql).

**Imputation hierarchy** - DRUG_EXPOSURE_END_DATE = DRUG_EXPOSURE_START_DATE + *N days*, where *N* is the first available of the following. **In every step, a value is only used if 0 < N <= 365**; otherwise that step is skipped and the next is tried.
1. The record's own DAYS_SUPPLY (**> 0 and <= 365**)
2. Average DAYS_SUPPLY for the same drug_concept_id in Optum EHR (**average > 0 and <= 365**, based on >= 10 records)
3. Average DAYS_SUPPLY for the drug's ingredient in Optum EHR (**average > 0 and <= 365**, based on >= 10 records)
4. Average DAYS_SUPPLY for the same drug_concept_id in Optum Extended DOD (**average > 0 and <= 365**, based on >= 10 records)
5. The record's own QUANTITY (**> 0 and <= 365**)
6. Average QUANTITY for the same drug_concept_id in Optum EHR (**average > 0 and <= 365**, based on >= 10 records)
7. Average QUANTITY for the drug's ingredient in Optum EHR (**average > 0 and <= 365**, based on >= 10 records)
8. If none are available, DRUG_EXPOSURE_END_DATE = DRUG_EXPOSURE_START_DATE

Values greater than 365 are never used, to handle implausible values and prevent them from making the DRUG_ERAs too long. No "- 1" adjustment is applied: the end date is the start date plus *N* days. Only DRUG_EXPOSURE_END_DATE is updated; all other fields are unchanged.

We apply this imputation strategy after data has been moved to the DRUG_EXPOSURE table from the STEM table as detailed below. Once completed the DRUG_ERA logic is run to create DRUG_ERAs using the imputed dates.

<ins>**Optum EHR Days Supply Filtering**</ins> <br>
Some records from source tables for cdm.DRUG_EXPOSURE have very high days_supply values, which are likely inaccurate (most states in the US require prescriptions to be renewed at least annually). 
Reocrds with days_supply >= 365 are excluded from cdm.DRUG_EXPOSURE.

## Table name: drug_exposure

| Destination Field | Source field | Logic | Comment field |
| --- | --- | --- | --- |
| drug_exposure_id | id |  |  |
| person_id | person_id |  |  |
| drug_concept_id | concept_id |  |  |
| drug_exposure_start_date | start_date |  |  |
| drug_exposure_start_datetime | start_datetime |  |  |
| drug_exposure_end_date | end_date | If zero, apply imputation hierarchy described above (days_supply, then quantity, using record value, drug average, ingredient average, Optum DOD average) |  |
| drug_exposure_end_datetime | end_datetime |  |  |
| verbatim_end_date |  |  |  |
| drug_type_concept_id | type_concept_id |  |  |
| stop_reason | stop_reason |  |  |
| refills | refills |  |  |
| quantity | quantity | Allowed number of refills up to 24. if this number is higher, set drug_expusure.refills = NULL |  |
| days_supply | days_supply |  |  |
| sig | sig |  |  |
| route_concept_id | route_concept_id |  |  |
| lot_number | lot_number |  |  |
| provider_id | provider_id |  |  |
| visit_occurrence_id | visit_occurrence_id |  |  |
| visit_detail_id |  |  |  |
| drug_source_value | source_value |  |  |
| drug_source_concept_id | source_concept_id |  |  |
| route_source_value | route_source_value |  |  |
| dose_unit_source_value | dose_unit_source_value |  |  |

### Change log
- 3-Nov-2026
Updated drug_exposure_end_date imputation logic to the hierarchy described above. SQL added to the repo.

- 12-Dec-2023
Set max allowed refills up to 24

