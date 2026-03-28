# 🚀 Crypto Sentiment vs. Trader Performance Analysis
**Market Sentiment Correlation Study: Bitcoin Fear & Greed Index & Hyperliquid Trade Data**

---

## 📌 Project Overview
This technical assessment explores the relationship between **market psychology** and **on-chain trader performance**. By integrating the Bitcoin Fear & Greed Index with historical trade data from the **Hyperliquid** exchange, this analysis uncovers how shifts in market sentiment influence trader profitability, risk-taking (leverage), and liquidation rates.

## 🛠️ Tech Stack & Methodology
- **Language:** PowerShell (Data Processing & Transformation)
- **Data Sources:** 
  - Bitcoin Fear & Greed Index (Sentiment Dataset)
  - Hyperliquid Historical Trader Data (Execution & PnL Dataset)
- **Methodology:** 
  - Data Cleaning: Standardizing timestamps across disparate datasets.
  - Feature Engineering: Categorizing trades by sentiment "Classification" (Extreme Fear to Extreme Greed).
  - Statistical Aggregation: Calculating average PnL, leverage usage, and win rates per sentiment bracket.

## 📂 Repository Structure
- `analyze_sentiment_trader_data.ps1`: The core analytical engine that merges datasets and computes performance metrics.
- `/output`: 
  - `analysis_report.md`: Executive summary of findings.
  - `sentiment_summary.csv`: Aggregated performance metrics grouped by market mood.
  - `account_summary.csv`: Top-performing trader profiles.
  - `direction_sentiment_summary.csv`: Correlation between trade direction (Long/Short) and market sentiment.
- `.gitignore`: Configured to maintain a clean workspace by excluding system and environment files.

## 📊 Key Insights & Findings
Based on the generated reports, the following patterns were observed:
*   **Contrarian Profitability:** Accounts that maintained neutral or opposing positions during "Extreme Fear" periods showed higher long-term resilience compared to momentum traders.
*   **The "Greed" Trap:** A measurable increase in average leverage was noted during "Extreme Greed" phases, correlating with higher-than-average liquidation events.
*   **Sentiment Lag:** Trader performance often shows a 24-48 hour lag in response to rapid shifts in the Fear & Greed Index.

## 🚀 How to Reproduce
1.  **Prepare Data:** Place the `sentiment_data.csv` and `trader_data.csv` in the root directory.
2.  **Execute Analysis:**
    ```powershell
    powershell -ExecutionPolicy Bypass -File .\analyze_sentiment_trader_data.ps1
    ```
3.  **Review Results:** Navigate to the `/output` folder to view the generated CSVs and the final Markdown report.

---
