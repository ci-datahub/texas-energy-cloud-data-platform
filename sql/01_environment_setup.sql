-- ============================================================
-- PROJECT: Texas Energy Cloud Data Platform
-- FILE: 01_environment_setup.sql
-- PURPOSE: Provision and configure Snowflake infrastructure
-- ============================================================


-- ============================================================
-- 1. DATABASE AND SCHEMA CONFIGURATION
-- ============================================================

-- Switch to the administrative role
USE ROLE ACCOUNTADMIN;

-- Create the central project database
CREATE DATABASE IF NOT EXISTS TEXAS_ENERGY_DB
    COMMENT = 'Central database for the Texas Energy Cloud Data Platform';

-- Set the active database
USE DATABASE TEXAS_ENERGY_DB;

-- Create the raw source data layer
CREATE SCHEMA IF NOT EXISTS RAW
    COMMENT = 'Raw source data ingestion and storage';

-- Create the data cleaning and standardization layer
CREATE SCHEMA IF NOT EXISTS STAGING
    COMMENT = 'Data cleaning, validation and standardization layer';

-- Create the business-ready analytical layer
CREATE SCHEMA IF NOT EXISTS ANALYTICS
    COMMENT = 'Business-ready fact tables, dimensions and analytical views';

-- Create the operational monitoring layer
CREATE SCHEMA IF NOT EXISTS AUDIT
    COMMENT = 'Pipeline execution logs, ingestion history and data quality monitoring';


-- ============================================================
-- 2. VIRTUAL WAREHOUSE CONFIGURATION
-- ============================================================

-- Create a dedicated compute warehouse for the project
CREATE WAREHOUSE IF NOT EXISTS TEXAS_ENERGY_WH
    WAREHOUSE_TYPE = 'STANDARD'
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    COMMENT = 'Dedicated compute resources for the Texas Energy Cloud Data Platform';


-- ============================================================
-- 3. RESOURCE MONITOR AND COST CONTROL
-- ============================================================

-- Create a cumulative resource monitor with a 20-credit quota
CREATE RESOURCE MONITOR IF NOT EXISTS TEXAS_ENERGY_RM
    WITH CREDIT_QUOTA = 20
    FREQUENCY = NEVER
    START_TIMESTAMP = IMMEDIATELY
    TRIGGERS
        ON 50 PERCENT DO NOTIFY
        ON 75 PERCENT DO NOTIFY
        ON 90 PERCENT DO NOTIFY
        ON 100 PERCENT DO SUSPEND
        ON 110 PERCENT DO SUSPEND_IMMEDIATE;

-- Associate the resource monitor with the project warehouse
ALTER WAREHOUSE TEXAS_ENERGY_WH
    SET RESOURCE_MONITOR = TEXAS_ENERGY_RM;


-- ============================================================
-- 4. AWS S3 STORAGE INTEGRATION
-- ============================================================

-- Replace the placeholders with environment-specific values.
-- AWS cross-account authentication remains pending validation.

CREATE STORAGE INTEGRATION IF NOT EXISTS TEXAS_ENERGY_S3_INTEGRATION
    TYPE = EXTERNAL_STAGE
    STORAGE_PROVIDER = 'S3'
    ENABLED = TRUE
    STORAGE_AWS_ROLE_ARN = '<AWS_ROLE_ARN>'
    STORAGE_ALLOWED_LOCATIONS = ('s3://<S3_BUCKET_NAME>/raw/')
    COMMENT = 'Read-only S3 integration for the Texas Energy Cloud Data Platform';

-- Retrieve the Snowflake-generated AWS identity and external ID
-- These values are required to configure the AWS IAM trust policy
DESC INTEGRATION TEXAS_ENERGY_S3_INTEGRATION;


-- ============================================================
-- 5. EXTERNAL STAGE CONFIGURATION
-- ============================================================

-- Create an external stage referencing the S3 raw data location
CREATE STAGE IF NOT EXISTS TEXAS_ENERGY_DB.RAW.RRC_S3_STAGE
    URL = 's3://<S3_BUCKET_NAME>/raw/'
    STORAGE_INTEGRATION = TEXAS_ENERGY_S3_INTEGRATION
    COMMENT = 'External stage for RRC source data stored in Amazon S3';

-- Validate external stage connectivity after AWS trust configuration
-- LIST @TEXAS_ENERGY_DB.RAW.RRC_S3_STAGE;


-- ============================================================
-- 6. ROLE-BASED ACCESS CONTROL (RBAC)
-- ============================================================

-- Switch to the security administration role
USE ROLE SECURITYADMIN;

-- Create the ingestion role
CREATE ROLE IF NOT EXISTS TEXAS_ENERGY_INGESTION_ROLE
    COMMENT = 'Loads source data and records ingestion activity';

-- Create the engineering role
CREATE ROLE IF NOT EXISTS TEXAS_ENERGY_ENGINEER_ROLE
    COMMENT = 'Transforms data, builds analytical models and monitors pipelines';

-- Create the analyst role
CREATE ROLE IF NOT EXISTS TEXAS_ENERGY_ANALYST_ROLE
    COMMENT = 'Read-only access to business-ready analytical data';

-- Establish the custom role hierarchy under SYSADMIN
GRANT ROLE TEXAS_ENERGY_INGESTION_ROLE TO ROLE SYSADMIN;
GRANT ROLE TEXAS_ENERGY_ENGINEER_ROLE TO ROLE SYSADMIN;
GRANT ROLE TEXAS_ENERGY_ANALYST_ROLE TO ROLE SYSADMIN;


-- ============================================================
-- 7. INGESTION ROLE PRIVILEGES
-- ============================================================

-- Grant access to compute resources
GRANT USAGE ON WAREHOUSE TEXAS_ENERGY_WH
    TO ROLE TEXAS_ENERGY_INGESTION_ROLE;

-- Grant access to the project database
GRANT USAGE ON DATABASE TEXAS_ENERGY_DB
    TO ROLE TEXAS_ENERGY_INGESTION_ROLE;

-- Grant access to the raw ingestion schema
GRANT USAGE ON SCHEMA TEXAS_ENERGY_DB.RAW
    TO ROLE TEXAS_ENERGY_INGESTION_ROLE;

-- Grant access to the operational monitoring schema
GRANT USAGE ON SCHEMA TEXAS_ENERGY_DB.AUDIT
    TO ROLE TEXAS_ENERGY_INGESTION_ROLE;

-- Grant access to the existing external stage
GRANT USAGE ON STAGE TEXAS_ENERGY_DB.RAW.RRC_S3_STAGE
    TO ROLE TEXAS_ENERGY_INGESTION_ROLE;


-- ============================================================
-- 8. ENGINEERING ROLE PRIVILEGES
-- ============================================================

-- Grant access to compute resources
GRANT USAGE ON WAREHOUSE TEXAS_ENERGY_WH
    TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;

-- Grant access to the project database
GRANT USAGE ON DATABASE TEXAS_ENERGY_DB
    TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;

-- Grant access to the raw data layer
GRANT USAGE ON SCHEMA TEXAS_ENERGY_DB.RAW
    TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;

-- Grant access to the transformation layer
GRANT USAGE ON SCHEMA TEXAS_ENERGY_DB.STAGING
    TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;

-- Grant access to the analytical layer
GRANT USAGE ON SCHEMA TEXAS_ENERGY_DB.ANALYTICS
    TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;

-- Grant access to the operational monitoring layer
GRANT USAGE ON SCHEMA TEXAS_ENERGY_DB.AUDIT
    TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;

-- Grant access to the external stage
GRANT USAGE ON STAGE TEXAS_ENERGY_DB.RAW.RRC_S3_STAGE
    TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;

-- Grant permission to use the storage integration
GRANT USAGE ON INTEGRATION TEXAS_ENERGY_S3_INTEGRATION
    TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;


-- ============================================================
-- 9. ANALYST ROLE PRIVILEGES
-- ============================================================

-- Grant access to compute resources
GRANT USAGE ON WAREHOUSE TEXAS_ENERGY_WH
    TO ROLE TEXAS_ENERGY_ANALYST_ROLE;

-- Grant access to the project database
GRANT USAGE ON DATABASE TEXAS_ENERGY_DB
    TO ROLE TEXAS_ENERGY_ANALYST_ROLE;

-- Restrict schema access to the analytical layer
GRANT USAGE ON SCHEMA TEXAS_ENERGY_DB.ANALYTICS
    TO ROLE TEXAS_ENERGY_ANALYST_ROLE;


-- ============================================================
-- 10. USER ROLE ASSIGNMENTS
-- ============================================================

-- Replace PROJECT_USERNAME with the appropriate Snowflake user.
-- All three roles are assigned to one user for development purposes.

-- GRANT ROLE TEXAS_ENERGY_INGESTION_ROLE TO USER PROJECT_USERNAME;
-- GRANT ROLE TEXAS_ENERGY_ENGINEER_ROLE TO USER PROJECT_USERNAME;
-- GRANT ROLE TEXAS_ENERGY_ANALYST_ROLE TO USER PROJECT_USERNAME;


-- ============================================================
-- 11. INFRASTRUCTURE VERIFICATION
-- ============================================================

-- Verify database, schemas, warehouse and resource monitor
USE ROLE ACCOUNTADMIN;

SHOW DATABASES LIKE 'TEXAS_ENERGY_DB';

SHOW SCHEMAS IN DATABASE TEXAS_ENERGY_DB;

SHOW WAREHOUSES LIKE 'TEXAS_ENERGY_WH';

SHOW RESOURCE MONITORS LIKE 'TEXAS_ENERGY_RM';

-- Verify storage integration and external stage
SHOW STORAGE INTEGRATIONS LIKE 'TEXAS_ENERGY_S3_INTEGRATION';

SHOW STAGES IN SCHEMA TEXAS_ENERGY_DB.RAW;

-- Verify custom roles and their assigned privileges
USE ROLE SECURITYADMIN;

SHOW ROLES LIKE 'TEXAS_ENERGY_%';

SHOW GRANTS TO ROLE TEXAS_ENERGY_INGESTION_ROLE;

SHOW GRANTS TO ROLE TEXAS_ENERGY_ENGINEER_ROLE;

SHOW GRANTS TO ROLE TEXAS_ENERGY_ANALYST_ROLE;


-- ============================================================
-- 12. ENGINEERING SESSION VALIDATION
-- ============================================================

-- Switch to the engineering role
USE ROLE TEXAS_ENERGY_ENGINEER_ROLE;

-- Disable secondary roles to isolate assigned privileges
USE SECONDARY ROLES NONE;

-- Select the project warehouse and database
USE WAREHOUSE TEXAS_ENERGY_WH;

USE DATABASE TEXAS_ENERGY_DB;

-- Verify the active session configuration
SELECT
    CURRENT_USER(),
    CURRENT_ROLE(),
    CURRENT_WAREHOUSE(),
    CURRENT_DATABASE();

