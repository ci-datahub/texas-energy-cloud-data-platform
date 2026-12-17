# Infrastructure Setup

## 1. Overview

The Texas Energy Cloud Data Platform uses a cloud-based architecture designed to support scalable data ingestion, transformation, analytical
processing, and operational monitoring of Texas oil and gas production data.

The infrastructure separates storage, compute, data processing, and access management to support maintainability, security, scalability,
and cost efficiency.

## 2. Cloud Architecture

The intended data flow is:

Texas RRC Source Data
    |
    v
Python Extraction and Upload
    |
    v
Amazon S3 - Raw Data Storage
    |
    v
Snowflake External Stage
    |
    v
Snowflake RAW Layer
    |
    v
Snowflake STAGING Layer
    |
    v
Snowflake ANALYTICS Layer
    |
    v
Business Intelligence, Machine Learning and AI Applications

The AUDIT layer supports operational monitoring, ingestion tracking, pipeline execution logging, and data quality monitoring across the
platform.

This represents the target architecture. Automated ingestion and downstream processing have not yet been implemented.

## 3. AWS Infrastructure

### 3.1 Amazon S3

Amazon S3 was selected as the external storage layer for raw source data.

Configuration:

| Parameter | Configuration |
|---|---|
| AWS Region | US East (Ohio), us-east-2 |
| Bucket Type | General Purpose |
| Storage Class | S3 Standard |
| Public Access | Blocked |
| Object Ownership | Bucket Owner Enforced |
| Encryption | Server-side encryption with S3-managed keys |
| Versioning | Disabled |
| Environment | Development |

The AWS region was selected to align with the Snowflake deployment region and minimize unnecessary cross-region data transfers.

### 3.2 Raw Data Organization

The proposed S3 directory structure separates source datasets by entity and snapshot date.

```text
raw/
├── production/
├── leases/
├── operators/
├── fields/
├── districts/
└── metadata/
```

Each dataset will be organized using snapshot-based prefixes.

Example:

```text
raw/production/snapshot_date=YYYY-MM-DD/
```

This structure supports:

- Source data traceability.
- Historical snapshot retention.
- Incremental ingestion.
- Reprocessing and recovery.
- Separation of source extraction and production reporting dates.

Snapshot dates represent source acquisition dates rather than production reporting periods.

### 3.3 AWS Identity and Access Management

A dedicated IAM policy and IAM role were created to support Snowflake's access to the S3 raw data location.

| Resource | Name |
|---|---|
| IAM Policy | TexasEnergySnowflakeS3ReadPolicy |
| IAM Role | TexasEnergySnowflakeS3Role |

The IAM policy follows the principle of least privilege.

Permitted operations:

- List objects within the raw data prefix.
- Retrieve raw source data objects.
- Retrieve object versions.
- Retrieve bucket location information.

Snowflake is not granted permission to upload, modify, or delete source data objects.

A separate access mechanism will be configured for Python-based source data uploads.

Cross-account authentication uses an IAM trust relationship with the Snowflake-generated AWS identity and external ID.

## 4. Snowflake Infrastructure

### 4.1 Database

A dedicated database was created to centralize the project'sdata processing and analytical workloads.

Database: `TEXAS_ENERGY_DB`

### 4.2 Schema Architecture

The platform adopts a layered architecture inspired by the medallion architecture pattern.

| Schema | Layer | Responsibility |
|---|---|---|
| RAW | Bronze | Source data ingestion and storage |
| STAGING | Silver | Cleaning, validation and standardization |
| ANALYTICS | Gold | Fact tables, dimensions and analytical views |
| AUDIT | Operational | Logging, monitoring and data quality tracking |

Separating these responsibilities supports:

- Preservation of original source data.
- Independent transformation processes.
- Improved data lineage.
- Simplified troubleshooting.
- Controlled access to business-ready datasets.

The AUDIT schema operates across the data processing layers rather than representing a separate medallion layer.

### 4.3 Virtual Warehouse

A dedicated Snowflake virtual warehouse was created for project compute workloads.

| Parameter | Configuration |
|---|---|
| Warehouse Name | TEXAS_ENERGY_WH |
| Warehouse Type | Standard |
| Warehouse Size | X-Small |
| Auto Suspend | 60 seconds |
| Auto Resume | Enabled |
| Initially Suspended | True |

An X-Small warehouse was selected as the initial configuration to balance development performance and compute cost.

Warehouse sizing may be adjusted based on observed workload performance and resource consumption.

### 4.4 Resource Monitor

A dedicated resource monitor was configured to control warehouse credit consumption.

Resource Monitor: `TEXAS_ENERGY_RM`

Credit Quota: 20 credits

Frequency: Never (cumulative quota without periodic reset)

| Consumption Threshold | Action |
|---|---|
| 50% | Notify |
| 75% | Notify |
| 90% | Notify |
| 100% | Suspend |
| 110% | Suspend Immediately |

The resource monitor is associated with `TEXAS_ENERGY_WH`.

## 5. Storage Integration and External Stage

### 5.1 Storage Integration

A Snowflake storage integration was created to establish credential-free access to Amazon S3 through IAM role assumption.

Integration: `TEXAS_ENERGY_S3_INTEGRATION`

The integration restricts access to the designated S3 raw data prefix.


### 5.2 External Stage

An external stage was created within the RAW schema.

Stage: `TEXAS_ENERGY_DB.RAW.RRC_S3_STAGE`

The external stage provides a logical reference to the raw source data stored in Amazon S3.

It is intended to support bulk loading and subsequent automated ingestion processes.

## 6. Role-Based Access Control (RBAC)

Custom roles were created to separate ingestion, engineering, and analytical responsibilities.

### 6.1 Role Hierarchy

```text
ACCOUNTADMIN
    |
    └── SYSADMIN
          |
          ├── TEXAS_ENERGY_INGESTION_ROLE
          ├── TEXAS_ENERGY_ENGINEER_ROLE
          └── TEXAS_ENERGY_ANALYST_ROLE
```

The SECURITYADMIN system role is used to manage role creation and privilege assignments.

### 6.2 Role Responsibilities

| Role | Responsibility |
|---|---|
| TEXAS_ENERGY_INGESTION_ROLE | Source data loading and ingestion logging |
| TEXAS_ENERGY_ENGINEER_ROLE | Pipeline development, transformations, modeling and monitoring |
| TEXAS_ENERGY_ANALYST_ROLE | Read-only access to business-ready analytical data |

### 6.3 Infrastructure Privilege Matrix

| Resource | Ingestion | Engineer | Analyst |
|---|---|---|---|
| Warehouse | Yes | Yes | Yes |
| Database | Yes | Yes | Yes |
| RAW Schema | Yes | Yes | No |
| STAGING Schema | No | Yes | No |
| ANALYTICS Schema | No | Yes | Yes |
| AUDIT Schema | Yes | Yes | No |
| External Stage | Yes | Yes | No |
| Storage Integration | No | Yes | No |

The matrix represents infrastructure-level privileges.

Table-level permissions, object creation privileges, and pipeline execution permissions will be configured during
subsequent implementation phases.

### 6.4 Development User Configuration

All three custom roles are assigned to a single development user to support independent implementation and testing.

Secondary roles are disabled during isolated permission testing to prevent unrelated privileges from masking
access restrictions.

The engineering role's database and warehouse access has been successfully validated.

## 7. Security and Cost Management

The following principles guide infrastructure implementation:

- Principle of least privilege.
- Role-based access control.
- Separation of storage and compute.
- Private cloud storage.
- IAM-based cross-account authentication.
- No hardcoded credentials.
- Environment-specific configuration placeholders.
- Automated warehouse suspension.
- Resource consumption monitoring.
- Incremental infrastructure provisioning.

## 8. Known Infrastructure Issue

### AWS Cross-Account Authentication

Status: Unresolved

The Snowflake storage integration and external stage were successfully created. However, connectivity validation failed
during AWS IAM role assumption.

Error category:

```text
sts:AssumeRole - Access Denied
```

Troubleshooting performed:

- Reviewed IAM policy permissions.
- Reviewed the IAM role trust relationship.
- Verified the Snowflake-generated AWS identity.
- Verified the external ID configuration.
- Confirmed AWS and Snowflake region alignment.
- Retested external stage connectivity.
- Executed Snowflake storage integration validation.
- Submitted an AWS Support request.

A potential AWS Free Account Plan restriction is under investigation. The root cause has not yet been confirmed.

### Contingency Plan

If external storage integration cannot be established within the project development timeline, a Snowflake internal stage
will be used as an alternative ingestion mechanism.

Python-based file uploads and Snowflake COPY INTO operations will support the alternative ingestion workflow.


## 9. Infrastructure Reproducibility

Snowflake infrastructure provisioning commands are maintained in:

`sql/01_environment_setup.sql`

The script uses placeholders for environment-specific identifiers and excludes credentials.

AWS resources and trust relationships require separate configuration.

## 10. Implementation Status

| Component | Status |
|---|---|
| AWS S3 Bucket | Configured |
| AWS IAM Policy | Configured |
| AWS IAM Role | Configured |
| Snowflake Database | Configured |
| Snowflake Schemas | Configured |
| Snowflake Warehouse | Configured |
| Resource Monitor | Configured |
| Storage Integration | Created |
| External Stage | Created |
| AWS-Snowflake Connectivity | Blocked |
| Custom Roles | Configured |
| Infrastructure Privileges | Configured |
| User Role Assignments | Configured |
| Engineering Role Validation | Passed |
| Full RBAC Validation | Pending |
| Automated Data Ingestion | Pending |
| Object-Level Permissions | Pending |

Last Updated: December 17, 2026