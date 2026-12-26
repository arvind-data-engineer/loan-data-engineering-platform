# Loan Data Engineering Platform – Architecture

## 1. Overview

This project demonstrates an end-to-end financial data engineering platform using Azure Databricks, PySpark, Delta Lake and Medallion Architecture.

The solution processes multiple data formats and transforms raw financial information into reliable, business-ready datasets.

## 2. Source Systems

The project demonstrates multiple data sources:

- CRM customer data – CSV
- Loan origination data – JSON
- Payment gateway data – Parquet
- Credit risk data – JSON

Synthetic data is generated for repeatable project demonstrations.

## 3. Architecture Layers

### Bronze Layer

- Raw data ingestion.
- Source tracking.
- Ingestion timestamps.
- Run ID tracking.
- Delta Lake storage.

### Silver Layer

- Data cleansing.
- Data type conversion.
- Deduplication.
- Referential integrity validation.
- Invalid record quarantine.
- Incremental data processing.
- SCD Type 2 implementation.

### Gold Layer

- Loan portfolio analytics.
- Customer 360-degree view.
- Payment aggregations.
- Outstanding loan calculations.
- Business reporting datasets.

## 4. Technologies

- Azure Databricks
- Apache Spark
- PySpark
- Python
- SQL
- Delta Lake
- Azure Data Factory integration
- ADLS Gen2 deployment target
- GitHub

## 5. Data Quality

The platform includes:

- Primary key validation.
- Duplicate detection.
- Null checks.
- Referential integrity checks.
- Payment reconciliation.
- SCD Type 2 validation.

## 6. Business Benefits

- Reliable financial data processing.
- Improved data consistency.
- Historical customer tracking.
- Scalable data transformations.
- Better financial reporting.
- Automated data validation.

## 7. Project Repository

https://github.com/arvind-data-engineer/loan-data-engineering-platform

Author: Arvind Chauhan

Azure Data Engineer
