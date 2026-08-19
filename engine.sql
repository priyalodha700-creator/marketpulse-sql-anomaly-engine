"""
MarketPulse — Automated Revenue Analytics & SQL Anomaly Engine
Main Pipeline Entrypoint
"""

import os
import sqlite3
import pandas as pd
import numpy as np

DB_FILE = "marketpulse.db"

def init_db(conn):
    """Database tables create karta hai optimized schema aur indexes ke sath."""
    cursor = conn.cursor()
    cursor.executescript("""
        DROP TABLE IF EXISTS orders;
        DROP TABLE IF EXISTS users;

        CREATE TABLE users (
            user_id INTEGER PRIMARY KEY,
            username TEXT NOT NULL,
            signup_date DATE NOT NULL
        );

        CREATE TABLE orders (
            order_id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            order_date DATE NOT NULL,
            total_amount REAL NOT NULL,
            FOREIGN KEY (user_id) REFERENCES users (user_id)
        );

        CREATE INDEX idx_orders_user_id ON orders(user_id);
        CREATE INDEX idx_orders_date ON orders(order_date);
    """)
    conn.commit()
    print("✅ Database Schema & Indexes successfully initialized.")


def seed_dummy_data(conn):
    """Realistic transactional data generate karta hai (kuch synthetic anomalies ke sath)."""
    np.random.seed(42)
    users_df = pd.DataFrame({
        "user_id": range(1, 101),
        "username": [f"user_{i}" for i in range(1, 101)],
        "signup_date": pd.date_range(start="2026-01-01", periods=100, freq="D").astype(str)
    })
    users_df.to_sql("users", conn, if_exists="append", index=False)

    dates = pd.date_range(start="2026-01-01", end="2026-03-31", freq="D")
    orders_list = []

    for d in dates:
        # Base daily sales (approx 15-25 orders per day)
        num_orders = np.random.randint(15, 25)
        
        # Artificial Anomaly 1: Sudden Sales Surge (Feb 14)
        if d.strftime("%Y-%m-%d") == "2026-02-14":
            num_orders = 85 
        
        # Artificial Anomaly 2: Sudden Drop/Outage (March 10)
        if d.strftime("%Y-%m-%d") == "2026-03-10":
            num_orders = 2 

        for _ in range(num_orders):
            u_id = np.random.randint(1, 101)
            amount = round(np.random.uniform(20.0, 500.0), 2)
            orders_list.append({
                "user_id": u_id,
                "order_date": d.strftime("%Y-%m-%d"),
                "total_amount": amount
            })

    orders_df = pd.DataFrame(orders_list)
    orders_df.to_sql("orders", conn, if_exists="append", index=False)
    print(f"✅ Successfully ingested {len(orders_df)} order records.")


def run_rfm_sql_analytics(conn):
    """Advanced SQL Window Functions (NTILE, CTE) se RFM Segmentation run karta hai."""
    rfm_query = """
    WITH Customer_RFM AS (
        SELECT 
            user_id,
            MAX(order_date) AS last_order_date,
            COUNT(order_id) AS frequency,
            SUM(total_amount) AS monetary
        FROM orders
        GROUP BY user_id
    ),
    RFM_Scores AS (
        SELECT 
            user_id,
            frequency,
            monetary,
            NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
            NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
        FROM Customer_RFM
    )
    SELECT 
        user_id,
        frequency,
        ROUND(monetary, 2) AS total_spent,
        (f_score + m_score) AS rfm_combined_score,
        CASE 
            WHEN (f_score + m_score) >= 8 THEN 'Top Customer / Champion'
            WHEN (f_score + m_score) >= 5 THEN 'Loyal Customer'
            ELSE 'At Risk / High Friction'
        END AS customer_segment
    FROM RFM_Scores
    ORDER BY rfm_combined_score DESC;
    """
    df_rfm = pd.read_sql_query(rfm_query, conn)
    print("\n--- 📊 SQL RFM Segmentation Summary (Top 5 Rows) ---")
    print(df_rfm.head())
    return df_rfm


def run_sql_anomaly_detection(conn):
    """SQL Window Functions + Z-Score Statistical Method se Revenue Anomalies detect karta hai."""
    trend_query = """
    WITH Daily_Metrics AS (
        SELECT 
            order_date,
            COUNT(order_id) as total_orders,
            SUM(total_amount) as daily_revenue
        FROM orders
        GROUP BY order_date
    )
    SELECT 
        order_date,
        total_orders,
        ROUND(daily_revenue, 2) AS daily_revenue,
        ROUND(AVG(daily_revenue) OVER (
            ORDER BY order_date 
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2) AS rolling_7d_avg
    FROM Daily_Metrics;
    """
    df_daily = pd.read_sql_query(trend_query, conn)
    
    # Statistical Z-Score Calculation (Threshold = 2.0 Std Deviations)
    mean_rev = df_daily['daily_revenue'].mean()
    std_rev = df_daily['daily_revenue'].std()
    
    df_daily['z_score'] = (df_daily['daily_revenue'] - mean_rev) / std_rev
    df_daily['is_anomaly'] = df_daily['z_score'].abs() > 2.0

    anomalies = df_daily[df_daily['is_anomaly']]
    
    print("\n--- 🚨 Revenue Anomalies Detected (Z-Score > 2.0) ---")
    if not anomalies.empty:
        print(anomalies[['order_date', 'total_orders', 'daily_revenue', 'rolling_7d_avg', 'z_score']])
    else:
        print("No severe revenue anomalies detected.")


def main():
    print("🚀 Starting MarketPulse SQL Analytics Pipeline...\n")
    conn = sqlite3.connect(DB_FILE)
    
    try:
        init_db(conn)
        seed_dummy_data(conn)
        run_rfm_sql_analytics(conn)
        run_sql_anomaly_detection(conn)
        print("\n✅ Pipeline execution finished successfully!")
    finally:
        conn.close()

if __name__ == "__main__":
    main()
