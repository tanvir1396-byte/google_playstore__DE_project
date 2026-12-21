# Google Play Store Data Engineering Pipeline

An end-to-end data engineering project that processes the public Google Play Store dataset using **Python, Pandas, SQL, Google BigQuery, and dbt**, following the **Medallion Architecture**.

The project transforms raw app information and user reviews into structured analytical datasets for app performance, category performance, and review sentiment analysis.

## 🏗️ Project Architecture

This project follows a three-layer data architecture to improve data quality, maintainability, and analytical usability.

### 1. Bronze Layer – Raw Data Ingestion

- Ingests CSV files from the local `raw_data/` directory into Google BigQuery using Python and Pandas.
- Loads app information and user review datasets into separate BigQuery tables.
- Standardizes column names by replacing spaces and special characters with underscores.
- Uses `if_exists='replace'` to replace destination tables during full refreshes.
- Preserves the ingested source data for downstream transformations.

**BigQuery Tables:**
- `extracted_googleplaystore`
- `extracted_googleplaystore_user_reviews`

### 2. Silver Layer – Data Cleaning and Transformation

Uses dbt and BigQuery SQL to clean, standardize, and prepare the Bronze data.

**App Data Transformations:**
- Standardizes column names and data types.
- Converts ratings into FLOAT64 and review counts and installs into INT64.
- Removes non-numeric characters from install counts.
- Converts app sizes from MB and KB into MB.
- Cleans price values by removing currency symbols.
- Converts last-updated values into DATE format.
- Handles invalid and missing values using `SAFE_CAST` and `SAFE.PARSE_DATE`.
- Converts `Varies with device` values into NULL.
- Removes exact duplicate records.
- Excludes a malformed source record from the app dataset.

**User Review Transformations:**
- Filters records with missing translated review text.
- Converts sentiment polarity and subjectivity into numeric data types.
- Removes duplicate review records.
- Preserves sentiment information for downstream analysis.

**dbt Models:**
- `stg_googleplaystore`
- `stg_googleplaystore_user_reviews`

### 3. Gold Layer – Business-Ready Data

Creates analytical models designed for reporting and business analysis.

**App Performance – `mart_app_performance`**

- App names and categories.
- Ratings and install counts.
- Total review counts.
- Positive, negative, and neutral review counts.
- Average sentiment polarity and subjectivity.

**Category Performance – `mart_category_performance`**

- Total apps per category.
- Average app ratings.
- Total installs.
- Total reviews.
- Positive, negative, and neutral review counts.

**Review Sentiment – `mart_review_sentiment`**

- App-level review sentiment counts.
- Positive review percentages.
- Negative review percentages.
- Neutral review percentages.

## 🛠️ Tech Stack

- **Programming Language:** Python
- **Data Processing:** Pandas 3.0.3
- **Python Libraries:**
  - `pandas==3.0.3`
  - `pandas-gbq==0.35.1`
- **Python Standard Libraries:** os, glob
- **Cloud Data Warehouse:** Google BigQuery
- **Query Language:** SQL
- **Data Transformation:** dbt
- **Version Control:** Git and GitHub

## 📂 Project Structure

```text
Google_Play_Store_Data_Engineering_Pipeline/
│
├── raw_data/
│   ├── googleplaystore.csv
│   └── googleplaystore_user_reviews.csv
│
├── models/
│   ├── staging/
│   │   ├── stg_googleplaystore.sql
│   │   ├── stg_googleplaystore_user_reviews.sql
│   │   └── schema.yml
│   │
│   ├── intermediate/
│   │   ├── int_app_review_metrics.sql
│   │   └── schema.yml
│   │
│   └── marts/
│       ├── mart_app_performance.sql
│       ├── mart_category_performance.sql
│       ├── mart_review_sentiment.sql
│       └── schema.yml
│
├── config.example.py
├── .gitignore
├── dbt_project.yml
├── requirements.txt
└── README.md
```

The local `config.py` file is created from `config.example.py` and excluded from GitHub.

## ⚙️ Setup and Installation

### Prerequisites

- Python 3.x
- A Google Cloud account with a BigQuery project.
- BigQuery API enabled.
- Required BigQuery permissions.
- A dbt Cloud account connected to the GitHub repository.
- Git.

### 1. Clone the Repository

```bash
git clone <your-repository-url>

cd Google_Play_Store_Data_Engineering_Pipeline
```

### 2. Prepare the Source Data

Download the Google Play Store dataset from Kaggle:

**Source:** [Google Play Store Apps Dataset – Kaggle](https://www.kaggle.com/datasets/lava18/google-play-store-apps)

The project uses two CSV files:

- `googleplaystore.csv`
- `googleplaystore_user_reviews.csv`

Place both CSV files inside the project's `raw_data/` directory.

The CSV files are excluded from the GitHub repository to keep the repository lightweight.

### 3. Install Dependencies

```bash
pip install -r requirements.txt
```

The `requirements.txt` file contains:

```text
pandas==3.0.3
pandas-gbq==0.35.1
```

### 4. Configure the Project

Create a local copy of the example configuration file.

On Windows:

```bash
copy config.example.py config.py
```

Update the Google Cloud project ID and BigQuery dataset name in `config.py`.

The example configuration uses a relative path to locate the `raw_data/` directory and automatically creates the directory if it does not exist.

Example configuration:

```python
import os
import pandas as pd

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
csv_file = os.path.join(BASE_DIR, 'raw_data')
os.makedirs(csv_file, exist_ok=True)

project_id = 'your-gcp-project-id'
dataset_name = 'raw_data'
```

Do not upload the local `config.py` file to GitHub.

### 5. Prepare BigQuery

Create the `raw_data` dataset in your selected Google Cloud project.

The Python ingestion process loads the source CSV files into this dataset.

The dbt BigQuery connection should use:

- **Database:** Your Google Cloud project ID.
- **Schema:** The appropriate BigQuery dataset.
- **Authentication:** Configured Google Cloud credentials.

The dbt source configuration references the Bronze tables in the `raw_data` dataset.

### 6. Configure dbt Cloud

- Connect the GitHub repository to dbt Cloud.
- Configure the BigQuery connection.
- Set the target dataset for dbt models.
- Verify that the source configuration points to the correct Google Cloud project and Bronze dataset.

## 🚀 Pipeline Execution

Run the pipeline in the following order:

1. **Bronze Layer:** Execute the Python ingestion script to load both CSV files into BigQuery.
2. **Silver and Gold Layers:** Run the dbt models using the dbt Cloud IDE.

Useful dbt commands:

Run all models:

```bash
dbt run
```

Run all configured data quality tests:

```bash
dbt test
```

Generate dbt documentation:

```bash
dbt docs generate
```

**Important:**

- The Bronze ingestion process uses `if_exists='replace'`, replacing the destination tables during a full refresh.
- dbt models use `ref()` and `source()` to maintain model dependencies.
- The project uses dbt views for its transformation models unless otherwise configured.
- Run dbt tests after model execution to validate the transformed datasets.

## 🔍 Data Quality Validation

The project includes SQL-based validation checks and dbt schema tests to verify data integrity and transformation results.

### App Data Validation

| Validation | Result |
|---|---:|
| Total Silver App Records | 10,357 |
| Unique App Names | 9,659 |
| Unique Categories | 33 |
| Minimum Rating | 1.0 |
| Maximum Rating | 5.0 |
| Minimum Installs | 0 |
| Maximum Installs | 1,000,000,000 |
| Minimum Price | $0 |
| Maximum Price | $400 |
| Missing App Names | 0 |
| Negative Install Counts | 0 |
| Negative Prices | 0 |

### User Review Validation

| Validation | Result |
|---|---:|
| Silver Review Records After Deduplication | 29,692 |
| Unique Apps in Review Data | 865 |
| Missing Translated Review Text | 0 |

### Intermediate Data Validation

| Validation | Result |
|---|---:|
| Total App Records | 9,659 |
| Unique App Names | 9,659 |
| Total Matched Reviews | 28,250 |
| Positive Reviews | 18,140 |
| Negative Reviews | 6,057 |
| Neutral Reviews | 4,053 |

### Gold Data Validation

- **App Performance:** 9,659 records with unique app names.
- **Category Performance:** 33 records with unique categories.
- **Review Sentiment:** 9,659 records with unique app names.
- Verified that positive, negative, and neutral review counts reconcile with total review counts.
- Verified that sentiment percentages fall within the 0–100% range.
- Verified that sentiment percentages total 100% after rounding for apps with reviews.

### dbt Tests

Implemented automated schema tests using dbt, including:

- `not_null` tests for required columns.

All configured dbt tests completed successfully.

## 📊 Project Outcomes

This project demonstrates an end-to-end data engineering workflow using Python, Pandas, Google BigQuery, SQL, and dbt.

Key outcomes include:

- Built a structured data pipeline using Medallion Architecture.
- Ingested two related CSV datasets into BigQuery.
- Cleaned and standardized app and review data.
- Integrated app information with user reviews.
- Created reusable dbt transformation models.
- Developed three Gold analytical models.
- Implemented SQL-based data validation and automated dbt tests.
- Generated dbt documentation and model lineage.

## 📈 Key Business Insights

### 1. App Category Performance

The Gold category performance model contains 33 distinct app categories.

The category-level model summarizes:

- Total apps per category.
- Average ratings.
- Total installs.
- Total review counts.
- Sentiment distribution.

**Key Finding:** The category-level dataset enables comparisons of app popularity, ratings, and user feedback across different app categories.

### 2. App Performance Analysis

The app performance model contains 9,659 unique apps.

It combines app attributes with review metrics, including:

- App ratings.
- Install counts.
- Total reviews.
- Average sentiment polarity.
- Average sentiment subjectivity.

**Key Finding:** The model provides a consolidated app-level dataset for comparing app popularity, ratings, and user feedback.

### 3. User Review Sentiment Analysis

The review sentiment model provides positive, negative, and neutral review counts and their percentages.

Across the matched app-level review metrics:

| Sentiment | Review Count |
|---|---:|
| Positive | 18,140 |
| Negative | 6,057 |
| Neutral | 4,053 |
| **Total** | **28,250** |

**Key Finding:** Positive reviews represent the largest sentiment group in the analyzed review data.

### 4. Review Coverage

| Metric | Result |
|---|---:|
| Total Apps | 9,659 |
| Apps with Reviews | 816 |
| Apps without Matched Reviews | 8,843 |

**Key Finding:** Only 816 apps have matched review records in the app-level metrics. Apps without matched reviews are retained, and their sentiment percentages remain NULL because no review-based percentage can be calculated.

## 📚 dbt Documentation & Lineage

dbt documentation was generated to describe the project's models and transformations.

The lineage graph shows the dependencies between the Bronze source tables, Silver staging models, and Gold analytical models.

This helps understand how raw source data flows through the transformation pipeline.

## 🔐 Authentication and Configuration Notes

- `config.example.py` provides a configuration template for the Google Cloud project ID, BigQuery dataset, and local raw data directory.
- The script automatically creates the `raw_data` directory if it does not exist.
- Local configuration files and sensitive credentials are excluded from version control.
- Raw CSV files are maintained locally and excluded from the GitHub repository.
- Google Cloud authentication must be configured before running the ingestion process.
- Never commit service account keys, private credentials, or access tokens to GitHub.

## 🎯 Project Purpose

This project demonstrates practical experience in building and maintaining a data pipeline, transforming raw datasets into analytical models, implementing data quality checks, and documenting data workflows using Python, SQL, BigQuery, and dbt.