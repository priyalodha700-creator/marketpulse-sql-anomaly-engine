# marketpulse-sql-anomaly-engine
An end-to-end Python &amp; SQL pipeline that ingests raw e-commerce transaction streams, stores them in a structured relational database (SQLite/PostgreSQL), runs advanced SQL Window functions for RFM (Recency, Frequency, Monetary) customer segmentation, and automatically alerts on abnormal sales drops or pricing drifts using Python-base
# 📊 MarketPulse: Dynamic Revenue Analytics & SQL Anomaly Engine

![Python](https://img.shields.io/badge/Python-3.10%2B-blue?style=for-the-badge&logo=python)
![SQL](https://img.shields.io/badge/SQL-SQLite%2FPostgreSQL-orange?style=for-the-badge&logo=sqlite)
![Pandas](https://img.shields.io/badge/Pandas-Data%20Wrangling-150458?style=for-the-badge&logo=pandas)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

MarketPulse is an automated Python & SQL data pipeline built to solve real-world e-commerce analytics challenges. It continuously ingests transactional data, creates an optimized relational schema, calculates customer **RFM (Recency, Frequency, Monetary)** segments using advanced SQL Window Functions, and flags statistical revenue anomalies in real time.

---

## 🌟 Key Features

- 🔄 **Automated Ingestion & ETL:** Streamlined relational database ingestion pipeline built in Python.
- ⚡ **Advanced SQL Engine:**
  - Dynamic RFM Customer Segmentation using SQL `NTILE()` and `CTE`s.
  - Rolling 7-day revenue moving averages using SQL window frames (`ROWS BETWEEN 6 PRECEDING AND CURRENT ROW`).
- 🚨 **Statistical Anomaly Detection:** Combines SQL aggregated metrics with Z-Score statistical thresholds to auto-detect revenue spikes or outages.
- 🎯 **Production Ready:** Clear architecture, query indexing optimizations, and execution modularity.

---

## 🛠️ Tech Stack

- **Language:** Python 3.10+
- **Database:** SQLite (Embedded) / PostgreSQL ready
- **Data Analysis & Processing:** Pandas, NumPy, SQLite3 Engine

---

## 📐 Architecture & Pipeline Flow

```text
[ Raw Transaction Stream ]
           │
           ▼
┌──────────────────────────┐
│  Python Ingestion Layer  │ ──(Data Cleaning & Validation)
└──────────┬───────────────┘
           │
           ▼
┌──────────────────────────┐
│  SQL Relational Database │
│  - Users Table           │
│  - Orders Table (Indexed)│
└──────────┬───────────────┘
           │
           ▼
┌──────────────────────────┐
│  SQL Analytics Engine    │ ──(CTEs, NTILE, Rolling Averages)
└──────────┬───────────────┘
           │
           ▼
┌──────────────────────────┐
│  Anomaly Detection Alert │ ──(Statistical Z-Score Thresholds)
└──────────────────────────┘
