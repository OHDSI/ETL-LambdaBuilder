---
layout: default
title: Optum EHR Drug Exposure 2026 Q3 Patch
nav_order: 9
parent: Optum EHR
description: "Optum EHR drug exposure patch in the 2026 Q3 data release"

---

# Optum EHR Drug Exposure 2026Q3 Patch

In the 2026Q3 Data Release, a patch was applied to Optum EHR data for `DRUG_EXPOSURE_END_DATE`.

`DRUG_EXPOSURE_END_DATE` was imputed using a hierarchy of record-level and average-based placeholders. 

The approach was developed by Patrick and Mitch, and the SQL is available in this repo: [optum_ehr_drug_exposure_end_date_imputation.sql](sql/optum_ehr_drug_exposure_end_date_imputation.sql).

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

The patch is applied after data is moved from the STEM table to the
`DRUG_EXPOSURE` table and before `DRUG_ERA` logic is run.