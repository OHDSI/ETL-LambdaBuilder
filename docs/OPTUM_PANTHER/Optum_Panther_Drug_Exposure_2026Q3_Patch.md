---
layout: default
title: Optum EHR Drug Exposure 2026 Q3 Patch
nav_order: 9
parent: Optum EHR
description: "Optum EHR drug exposure patch in the 2026 Q3 data release"

---

# Optum EHR Drug Exposure 2026 Q3 Patch

The following drug exposure end-date imputation was applied as a patch in the
2026 Q3 release of the Optum EHR data. It is documented separately from the
baseline [Optum EHR Drug Exposure](Optum_Panther_Drug_Exposure.md) mapping because
it describes a release-specific data change.

The patch updates `DRUG_EXPOSURE_END_DATE` when the source end date is missing or
zero. The end date is calculated as `DRUG_EXPOSURE_START_DATE + N days`, using the
first available value in this hierarchy. A value is used only when $0 < N \leq
365$; otherwise the next step is evaluated.

1. The record's own `DAYS_SUPPLY`.
2. Average `DAYS_SUPPLY` for the same `drug_concept_id` in Optum EHR, based on at
   least 10 records.
3. Average `DAYS_SUPPLY` for the drug's ingredient in Optum EHR, based on at
   least 10 records.
4. Average `DAYS_SUPPLY` for the same `drug_concept_id` in Optum Extended DOD,
   based on at least 10 records.
5. The record's own `QUANTITY`.
6. Average `QUANTITY` for the same `drug_concept_id` in Optum EHR, based on at
   least 10 records.
7. Average `QUANTITY` for the drug's ingredient in Optum EHR, based on at least
   10 records.
8. If no eligible value is available, `DRUG_EXPOSURE_END_DATE` is set to
   `DRUG_EXPOSURE_START_DATE`.

Values greater than 365 are not used, preventing implausible values from making
the `DRUG_ERAs` too long. No `- 1` adjustment is applied: the end date is the
start date plus $N$ days. Only `DRUG_EXPOSURE_END_DATE` is changed; all other
fields remain unchanged.

The patch is applied after data is moved from the STEM table to the
`DRUG_EXPOSURE` table and before `DRUG_ERA` logic is run. The implementation is
available in [optum_ehr_drug_exposure_end_date_imputation.sql](sql/optum_ehr_drug_exposure_end_date_imputation.sql).

## Release note

- **Release:** 2026 Q3
- **Change type:** Drug exposure end-date imputation patch