# Source Data Inventory

**Project:** Texas Energy Cloud Data Platform
**Last Updated:** December 8, 2026

## 1. Source Overview

The project uses publicly available oil and gas production data from the Railroad Commission of Texas (RRC) Production Data Query (PDQ) downloadable dataset.

The dataset contains historical production records and supporting regulatory lease, operator, field, district, and county information.

| Attribute | Description |
|---|---|
| Data provider | Railroad Commission of Texas (RRC) |
| Dataset | Production Data Query (PDQ) Dump |
| Source website | https://www.rrc.texas.gov/ |
| Source database | Oracle |
| Update frequency | Monthly |
| Acquisition date | September 10, 2026 |
| Documentation | Production Data Query Dump User Manual |

The initial source snapshot was previously acquired for the Texas Energy Operations PostgreSQL Database project.

## 2. Source File Structure

The downloaded archive contains an inner ZIP archive with 16 delimited source files.

| Attribute | Value |
|---|---|
| Downloaded archive | PDQ_DSV_20260910.zip |
| Inner archive | PDQ_DSV.zip |
| Compressed size | 3.65 GB |
| Uncompressed size | 36.13 GB |
| Number of source files | 16 |
| File format | Delimited text (.dsv) |
| Field delimiter | `}` |
| Column headers | Included |

The original archive and previously extracted files are currently stored on an external storage device.

A derived 2025 production dataset from the previous PostgreSQL project is available for initial development and testing.

## 3. Temporal Coverage

Inspection of the `GP_DATE_RANGE_CYCLE` table returned the following source metadata:

| Metadata field | Value |
|---|---|
| Oldest production period | January 1993 |
| Latest production period | June 2026 |
| Latest scheduling period | September 2026 |
| Gas extraction date | August 19, 2026 |
| Oil extraction date | August 19, 2026 |

The snapshot indicates 402 months of historical production coverage. Actual record availability and completeness will be validated during data profiling.

The RRC publishes full monthly snapshots, which may contain new production records, historical corrections, late submissions, and changes to reference data.

## 4. Source Table Inventory and Classification

| Source table | Uncompressed size | Description | Classification |
|---|---:|---|---|
| GP_COUNTY | 7.32 KB | County reference data | Optional |
| GP_DATE_RANGE_CYCLE | 163 B | Source coverage metadata | Required |
| GP_DISTRICT | 433 B | District reference data | Required |
| OG_COUNTY_CYCLE | 14.91 MB | Estimated county production | Optional |
| OG_COUNTY_LEASE_CYCLE | 12.72 GB | Estimated lease and county production | Optional |
| OG_DISTRICT_CYCLE | 269.08 KB | District production aggregates | Optional |
| OG_FIELD_CYCLE | 694.46 MB | Field production aggregates | Optional |
| OG_FIELD_DW | 7.86 MB | Field reference data | Required |
| OG_LEASE_CYCLE | 12.84 GB | Monthly lease production | Required |
| OG_LEASE_CYCLE_DISP | 9.30 GB | Lease disposition records | Excluded |
| OG_OPERATOR_CYCLE | 202.21 MB | Operator production aggregates | Optional |
| OG_OPERATOR_DW | 6.85 MB | Operator reference data | Required |
| OG_REGULATORY_LEASE_DW | 52.89 MB | Regulatory lease information | Required |
| OG_SUMMARY_MASTER_LARGE | 120.61 MB | Supporting summary data | Excluded |
| OG_SUMMARY_ONSHORE_LEASE | 116.30 MB | Onshore lease summary data | Excluded |
| OG_WELL_COMPLETION | 58.52 MB | Well completion information | Excluded |

### Selection Rationale

- **Required:** Six tables supporting lease-level production analysis, reference data integration, and source freshness monitoring.
- **Optional:** Six tables supporting additional geographic analysis and reconciliation of production aggregates.
- **Excluded:** Four tables not essential to the initial project objectives.

The required tables have a combined uncompressed size of approximately 12.90 GB.

## 5. Preliminary Data Relationships

The `OG_LEASE_CYCLE` table will serve as the primary production dataset, with an expected granularity of one record per uniquely identified lease and production reporting month.

### Candidate Business Keys

| Source table | Candidate key |
|---|---|
| OG_LEASE_CYCLE | OIL_GAS_CODE, DISTRICT_NO, LEASE_NO, CYCLE_YEAR_MONTH |
| OG_REGULATORY_LEASE_DW | OIL_GAS_CODE, DISTRICT_NO, LEASE_NO |
| OG_OPERATOR_DW | OPERATOR_NO |
| OG_FIELD_DW | FIELD_NO |
| GP_DISTRICT | DISTRICT_NO |

Historical operator and field associations should be preserved using identifiers associated with the production reporting period.

## 6. Preliminary Ingestion Considerations

### Data Volume

The dataset requires memory-efficient processing due to its size. Selective extraction, chunk-based processing, compression, and file partitioning will be evaluated.

### Historical Corrections and Incremental Loading

Processing only the latest production month may result in missing historical corrections and late submissions.

The proposed incremental loading strategy uses composite business keys and hash-based change detection to identify new, modified, and unchanged records.

| Condition | Action |
|---|---|
| No matching business key | INSERT |
| Matching key and different hash | UPDATE |
| Matching key and identical hash | SKIP |

Snowflake's `HASH()` and `MERGE` capabilities will be evaluated during implementation.

### Data Lineage

Original source snapshots will be preserved separately from processed data. Source extraction dates, acquisition dates, and ingestion timestamps will be tracked.

### Cost Considerations

Historical loading scope, cloud storage, processing costs, and snapshot retention requirements will be evaluated before infrastructure provisioning.

## 7. Outstanding Validation Tasks

- Validate source encoding and parsing requirements.
- Determine record counts for required tables.
- Validate candidate business keys and referential integrity.
- Assess missing values, duplicates, and production volume validity.
- Confirm historical coverage and completeness.
- Investigate historical corrections across subsequent snapshots.
- Determine how to handle records removed from subsequent snapshots.
- Determine the initial historical loading scope.

## References

- Railroad Commission of Texas — Production Data Query Dump User Manual.
- RRC Production Data Query downloadable dataset.
- Local source archive and metadata inspection.
- Texas Energy Operations PostgreSQL Database project.