# Fixed Broadband Customer Deactivation Analysis

An End-to-End Data Analytics Project using Python, SQL Server, and Power BI.

## Project Overview

This project analyzes fixed broadband customer deactivation records to understand customer behavior, internet usage patterns, payment activity, and factors associated with service deactivation.

The project follows an end-to-end analytics workflow, starting with Exploratory Data Analysis (EDA) in Python, followed by data cleaning and data warehouse development using SQL Server, and finally building an interactive Power BI dashboard to deliver business insights and actionable recommendations.

## Business Objectives

- Explore customer deactivation patterns and trends.
- Analyze customer distribution across channels and rate plans.
- Examine internet usage and payment behavior.
- Understand the relationship between customer tenure, suspension activity, and deactivation.
- Translate analytical findings into business insights and recommendations.

## Tools & Technologies

| Tool | Purpose |
|---|---|
| Python | Exploratory Data Analysis |
| Pandas & NumPy | Data manipulation and analysis |
| Matplotlib & Seaborn | Data visualization |
| SQL Server | Data cleaning and data warehouse development |
| Power BI | Interactive dashboards and business insights |
| DAX | Measures and business calculations |
| Power Query | Data transformation |

## Project Workflow

### 1. Exploratory Data Analysis (Python)

- Inspected the dataset structure and data types.
- Analyzed missing values and duplicate records.
- Explored customer deactivation patterns.
- Investigated usage and payment behavior.
- Identified relationships and patterns relevant to the business problem.

### 2. Data Warehouse Development (SQL Server)

Designed a structured Data Warehouse using a Medallion Architecture:

- **Bronze Layer:** Stores the original source data.
- **Silver Layer:** Handles data cleaning and transformation.
- **Gold Layer:** Organizes business-ready data using fact and dimension tables.

The Gold Layer includes analytical structures designed to support reporting and dashboard development.

### 3. Power BI Dashboard

Connected Power BI to SQL Server using Import Mode and developed an interactive dashboard consisting of four analytical pages:

**Page 1 – Churn Overview**
- Overall deactivation overview.
- Key performance indicators.
- Deactivation trends and patterns.

**Page 2 – Customer & Product Analysis**
- Customer distribution by channel.
- Rate plan analysis.
- Customer segmentation and product-related patterns.

**Page 3 – Usage & Payment Behavior**
- Monthly internet usage analysis.
- Payment behavior indicators.
- Suspension-related analysis.

**Page 4 – Business Insights & Recommendations**
- Key analytical findings.
- Business impact.
- Recommended actions.

## Data Warehouse Architecture

The project follows a three-layer architecture:

`Source Dataset → Bronze → Silver → Gold → Power BI`

This structure separates raw data, cleaned data, and business-ready analytical data.

## Business Insights

The analysis focuses on identifying patterns in:

- Customer deactivation behavior.
- Rate plan and channel distribution.
- Internet consumption patterns.
- Payment behavior.
- Customer tenure and suspension activity.

Detailed findings and recommendations are included in the EDA report and the Power BI dashboard.

## Project Files

```text
Fixed-Broadband-Customer-Deactivation-Analysis/
│
├── Data_Warehouse/
│
├── EDA-PYTHON & Report/
│
├── End_to_End_Project_Walkthrough.mp4
│
├── VF DASH.pbix
│
├── VF_Churn Case.csv
│
└── README.md
```

## Project Walkthrough

[Watch the End-to-End Project Walkthrough](End_to_End_Project_Walkthrough.mp4)

The walkthrough explains the complete workflow, from Python EDA and SQL Server Data Warehouse development to Power BI reporting and business insights.

## Important Note

This dataset contains customer deactivation records rather than the complete active customer base. Therefore, this project focuses on analyzing deactivation patterns and customer behavior, not calculating the overall customer churn rate or building a predictive churn model.

---

**Developed as a Data Analytics Portfolio Project.**
