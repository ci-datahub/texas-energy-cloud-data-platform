# Source Data Profiling and Validation

## 1. Overview

Source data profiling builds upon the findings of the Texas Energy Operations PostgreSQL Database project.

Previously validated findings are reused to avoid redundant exploratory analysis and allow this project
to focus on cloud architecture, automated ingestion, transformation, and analytical data modeling.

## 2. Current Project Validation

The 2025 lease production dataset was assessed with the following results:

| Metric | Result |
|---|---|
| File size | 469.73 MB |
| Delimiter | `}` |
| Expected columns | 32 |
| Records inspected | 2,865,983 |
| Structurally valid records | 2,865,983 |
| Invalid records | 0 |
| Structural validity | 100% |

Sample-based schema inspection confirmed the need
to explicitly define identifier data types to
preserve leading zeros.

The production period transformation was also prototyped successfully, converting YYYYMM values into monthly dates.

## 3. Previous Project Findings

The previous PostgreSQL implementation established:

- Reporting periods within January–December 2025.
- 242,370 unique leases represented in production.
- 97.03% of leases with 12 monthly records.
- Valid oil and gas classification codes (O and G).
- Valid production report filing flags (Y and N).
- No duplicate production business keys in the final database.
- No negative production volumes in the final database.
- No orphaned lease, operator, or field references in the final database.
- No null operator or field identifiers in the final production table.

## 4. Business Keys and Data Grain

Production grain: One identified lease per reporting month.

Lease business key:
- DISTRICT_NO
- LEASE_NO
- OIL_GAS_CODE

Production business key:
- DISTRICT_NO
- LEASE_NO
- OIL_GAS_CODE
- CYCLE_YEAR_MONTH

Operator and field associations must be preserved at the monthly production level because these
relationships can change over time.

## 5. Transformation and Business Rules

- Preserve identifier formatting and leading zeros.
- Retain original source values in the raw layer.
- Convert production periods into monthly dates in the transformation layer.
- Retain production report filing status.
- Do not interpret zero production as evidence of an unfiled report.
- Do not automatically classify partial-year lease coverage as missing data.

## 6. Validation Strategy

Previous findings provide a baseline for the cloud implementation.

Automated validation will be implemented within the new pipeline to assess:

- Schema conformity
- Business key uniqueness
- Required field completeness
- Referential integrity
- Production value validity
- Reporting period validity
- Incremental load consistency

Previous validation results are limited to the datasets and prepared tables assessed in the
PostgreSQL project.

Full historical datasets and future source deliveries require independent validation.

## 7. Reference

Previous project:
[Texas Energy Operations PostgreSQL Database](https://github.com/ci-datahub/energy-operations-postgresql-database)

Current project notebook:
`notebooks/01_source_data_profiling.ipynb`