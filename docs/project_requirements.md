# Texas Energy Cloud Data Platform

## Project Information

- Project: Data Engineering Portfolio Project #3
- Start Date: December 3, 2026
- Status: In Progress
- Domain: Energy - Oil and Gas

## 1. Project Overview
This project aims to design and implement a comprehensive cloud-based data platform for ingesting, transforming, validating, storing, and analyzing oil and gas production data obtained from the Railroad Commission of Texas (RRC).

The platform will provide a scalable, automated, and reproducible data pipeline for processing historical production records and incorporating newly published data.

## 2. Business Problem
Energy companies and analytics teams need to process large volumes of oil and gas production data distributed across multiple source datasets. Manual data collection, transformation, integration, and validation can lead to operational inefficiencies, inconsistent reporting, and delays in generating insights.

A centralized data platform is needed to provide reliable, standardized, and analysis-ready datasets that enable business analysts, data scientists, and other stakeholders to make informed business decisions.

## 3. Business Objectives
Provide energy analysts with reliable, standardized, and analysis-ready oil and gas production data.

Enable historical production trend analysis and performance comparisons across leases, operators, fields, and districts.

Support operations managers in monitoring production performance, identifying anomalies, and making informed operational decisions.

Provide business stakeholders with consistent reporting and insights to support strategic planning and decision-making.

Enable data scientists to develop, train, and evaluate machine learning models for production forecasting and anomaly detection.

Reduce manual data preparation efforts through automated and reproducible data processing workflows.

## 4. Functional Requirements
FR-01 — Data Extraction: The system must extract relevant oil and gas production data and supporting datasets from the Railroad Commission of Texas (RRC).

FR-02 — Data Ingestion: The system must ingest source data in supported file formats and identify unsupported or malformed files.

FR-03 — Data Storage: The system must store and preserve original source data in a designated raw data storage layer and maintain separate storage for transformed and analytical datasets.

FR-04 — Automated Ingestion: The system must check for and ingest newly published source data at defined intervals.

FR-05 — Incremental Processing: The system must process new and updated records, accommodate historical corrections, and prevent duplicate records from being introduced during repeated ingestion.

FR-06 — Data Transformation: The system must standardize data types, formats, column names, and identifiers, integrate related datasets, and handle duplicate records and missing values according to defined business rules.

FR-07 — Data Validation: The system must validate incoming and transformed data against established data quality rules, including schema conformity, uniqueness, completeness, referential integrity, and production value checks.

FR-08 — Data Modeling: The system must organize validated data into structured analytical models that support efficient querying, aggregation, and reporting.

FR-09 — Data Delivery: The system must provide analysis-ready datasets, tables, and views for business intelligence, production analysis, and machine learning applications.

FR-10 — Error Handling and Monitoring: The system must capture and report ingestion failures, transformation errors, and data quality violations to support troubleshooting and reprocessing.

## 5. Non-Functional Requirements
NFR-01 — Scalability: The platform must accommodate increasing data volumes and processing workloads without requiring significant architectural changes.

NFR-02 — Performance: The platform must efficiently ingest, transform, validate, and serve large volumes of production data while minimizing unnecessary processing and resource consumption.

NFR-03 — Consistency and Idempotency: Repeated processing of the same source data must produce consistent results without introducing unintended duplicate records or data inconsistencies.

NFR-04 — Reliability and Recoverability: The platform must detect, log, and report processing failures, isolate invalid data where appropriate, prevent unreliable data from reaching downstream users, and support recovery and reprocessing.

NFR-05 — Security: The platform must enforce role-based access control and the principle of least privilege, protect sensitive credentials through secure credential management, and use encryption for data in transit and at rest.

NFR-06 — Maintainability: Pipeline components must be modular, documented, and version-controlled to enable engineers to understand, troubleshoot, maintain, and extend the platform.

NFR-07 — Cost Efficiency: The platform must minimize unnecessary cloud storage and compute consumption through appropriate resource sizing, usage monitoring, cost alerts, and controlled scaling.

NFR-08 — Data Lifecycle Management: The platform must implement defined data retention, archival, and deletion policies while preserving historical data required for analysis, auditing, and reprocessing.

## 6. Project Scope

### 6.1 In Scope

- Extraction and exploration of historical and newly published oil and gas production data from the Railroad Commission of Texas (RRC).
- Development of reusable Python scripts for data extraction, processing, and validation.
- Implementation of cloud-based raw data storage using AWS S3.
- Automated data ingestion into Snowflake using Snowpipe.
- Development of separate raw, staging, and analytical data layers within Snowflake.
- Data transformation, standardization, deduplication, and validation using SQL and Snowpark Python where appropriate.
- Implementation of incremental data processing and historical record correction mechanisms.
- Development of a dimensional data warehouse using fact and dimension tables.
- Workflow orchestration, scheduling, and monitoring using Snowflake-native capabilities and Apache Airflow where appropriate.
- Implementation of data quality checks, error handling, access controls, and cloud resource monitoring.
- Development of analytical queries, reusable datasets, and business intelligence dashboards.
- Project development and exploration using VS Code and Jupyter Notebook.
- Version control, technical documentation, and reproducibility using Git and GitHub.
- Preservation of essential datasets, scripts, and analytical outputs to support continuity beyond the Snowflake trial period.

### 6.2 Out of Scope

- Development of commercial mobile applications.
- Deployment of containerized applications using Snowpark Container Services.
- Real-time streaming of oilfield sensor or IoT data.
- Enterprise-scale production deployment and multi-cloud infrastructure.
- Replication of the entire Snowflake platform in PostgreSQL.

### 6.3 Future Extensions

- Development and evaluation of machine learning models for oil and gas production forecasting.
- Implementation of anomaly detection models to identify unusual production patterns.
- Exploration of machine learning algorithms, including XGBoost, using Snowpark ML.
- Integration of Snowflake Cortex AI to generate insights grounded in validated production data.
- Development of an interactive Streamlit application to provide users with simplified access to production analytics, forecasts, and insights.

## 7. Success Criteria
The core data engineering platform will be considered successfully implemented when the following criteria are met:

SC-01 — Automated Ingestion: A valid source file uploaded to the designated cloud storage location is automatically ingested into Snowflake without manual intervention.

SC-02 — Incremental Processing and Idempotency: Newly published records are inserted, corrected historical records are updated, and repeated processing of the same source data does not introduce duplicate business records.

SC-03 — Access Control: Users assigned an analyst role can query authorized analytical datasets but cannot modify or delete underlying raw or analytical records.

SC-04 — Documentation and Reproducibility: Another engineer can understand, configure, and reproduce the pipeline using the version-controlled source code, configuration instructions, and technical documentation.

SC-05 — Data Layer Separation: Original source data, intermediate transformed data, and analysis-ready datasets are maintained in clearly defined and separate data layers.

SC-06 — Data Freshness: All eligible source data available through the latest scheduled refresh is successfully processed and reflected in the analytical datasets.

SC-07 — Data Quality: Analytical datasets pass established validation checks for schema conformity, business-key uniqueness, referential integrity, completeness, and production value accuracy against the source.

SC-08 — Failure Recovery: Simulated ingestion or transformation failures are detected and logged, invalid data is prevented from reaching analytical datasets, and failed processing can be successfully recovered or reprocessed.