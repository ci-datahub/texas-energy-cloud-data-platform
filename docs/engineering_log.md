# Engineering Log

## Texas Energy Cloud Data Platform

**Project Start Date:** December 3, 2026

## Purpose

This engineering log documents the development of the Texas Energy Cloud Data Platform, including implementation progress,
technical decisions, engineering challenges, troubleshooting, and key learning outcomes.

---

## December 3–16, 2026 — Phase 1: Requirements and Source Data Profiling

### Objective

Define the project requirements, understand the source data, identify relevant datasets, and establish a foundation for
cloud-based data engineering implementation.

### Completed Activities

#### Project Initialization

- Established the local project directory.
- Initialized Git version control.
- Created the GitHub repository.
- Configured .gitignore to exclude credentials, raw datasets,
  environment files, and other unnecessary local files.
- Established the initial project documentation structure.

#### Requirements Definition

- Defined the business problem and project objectives.
- Established functional and non-functional requirements.
- Defined project scope and success criteria.
- Identified the proposed technology stack.
- Established the initial implementation roadmap.

#### Source Data Inventory

- Reviewed the Texas Railroad Commission (RRC) PDQ data dump.
- Reviewed source data documentation and table definitions.
- Identified 16 available source datasets.
- Classified datasets as required, optional, or excluded.
- Identified approximately 36 GB of uncompressed source data.
- Established the available production reporting period
  from January 1993 through June 2026.
- Identified relationships between production, lease,
  operator, field, and district datasets.

#### Source Data Profiling

- Profiled the 2025 production dataset containing 2,865,983 records and 32 columns.
- Validated record structure across the entire 2025 dataset.
- Confirmed zero malformed records based on field count.
- Identified the source delimiter as a closing curly brace.
- Identified data type inference risks, including the loss of leading zeros in business identifiers.
- Validated explicit string data types for identifiers.
- Examined production reporting periods and date conversion.
- Identified the production dataset's business grain and composite business key.

### Engineering Decisions

- Reuse validated findings from the previous Texas Energy Operations PostgreSQL Database project where applicable.
- Avoid unnecessary repetition of source data analysis.
- Implement automated data quality checks during pipeline development.
- Preserve original source identifiers during raw ingestion.
- Begin implementation with the 2025 production dataset before expanding to larger historical datasets.
- Use incremental processing and idempotent loading to support recurring source snapshots and corrections.
- Avoid loading the complete historical dataset into local memory at once.

### Engineering Challenges

- Large source archive and uncompressed dataset sizes.
- Preservation of leading zeros in business identifiers.
- Distinguishing production reporting periods from source extraction and ingestion dates.
- Handling recurring source snapshots and historical production corrections.

### Key Learning Outcomes

- Requirements engineering.
- Source data discovery and inventory.
- Large dataset profiling.
- Memory-efficient file validation.
- Explicit data type management.
- Business grain and composite key identification.
- Incremental processing and idempotency.
- Data engineering project scoping.

### Deliverables

- README.md
- docs/project_requirements.md
- docs/source_data_inventory.md
- docs/source_data_profiling.md
- notebooks/01_source_data_profiling.ipynb

### Status

Phase 1: Completed.


## December 16–17, 2026 — Cloud Infrastructure and Environment Setup

### Objective

Establish a secure, scalable, cost-conscious cloud environment to support automated data ingestion, transformation, analytical
processing, and operational monitoring.

#### AWS Infrastructure

- Created a dedicated Amazon S3 bucket in us-east-2.
- Configured private storage and server-side encryption.
- Established the raw data storage prefix.
- Created a dedicated read-only IAM policy for Snowflake.
- Created an IAM role for cross-account authentication.
- Configured the IAM trust relationship using Snowflake's
  generated AWS identity and external ID.

#### Snowflake Infrastructure

- Created the TEXAS_ENERGY_DB database.
- Established RAW, STAGING, ANALYTICS, and AUDIT schemas.
- Created a dedicated X-Small virtual warehouse.
- Configured automatic warehouse suspension and resumption.
- Created and assigned a 20-credit resource monitor.
- Created the S3 storage integration.
- Created the external stage referencing Amazon S3.

#### Security and Access Management

- Created custom ingestion, engineering, and analyst roles.
- Established the custom role hierarchy under SYSADMIN.
- Configured infrastructure-level privileges.
- Assigned custom roles to the development user.
- Successfully validated engineering role access with secondary roles disabled.

#### Documentation

- Created sql/01_environment_setup.sql.
- Created docs/infrastructure_setup.md.
- Consolidated infrastructure provisioning commands.
- Sanitized environment-specific identifiers for public repository publication.
- Documented architectural decisions, security controls, cost management, and implementation limitations.

### Engineering Challenge

Snowflake external stage connectivity validation failed because AWS denied the cross-account sts:AssumeRole request.

Troubleshooting included:

- IAM permission policy review.
- IAM trust relationship verification.
- Snowflake identity and external ID verification.
- AWS and Snowflake region verification.
- Repeated external stage connectivity testing.
- Snowflake storage integration validation.

An AWS Support request was submitted on December 16, 2026.

A potential AWS Free Account Plan restriction is being investigated. The root cause remains unconfirmed.

### Engineering Decision

Continue independent infrastructure and pipeline development while awaiting AWS Support.

If external connectivity cannot be established within the development timeline, implement an alternative ingestion
workflow using a Snowflake internal stage, Python-based file uploads, and COPY INTO operations.

This prevents an external dependency from blocking the entire project.

### Current Status

Phase 2: In progress

AWS-to-Snowflake connectivity remains unresolved. Full RBAC validation and object-level permissions will
continue during pipeline implementation.

### Next Steps

- Perform repository security validation.
- Commit infrastructure configuration and documentation.
- Finalize the ingestion architecture.
- Begin Phase 3: Data Extraction and Automated Ingestion.
---