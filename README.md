# SaaS Customer Churn Analysis

An analysis of customer churn in a fictional SaaS company called RavenStack. I used SQL Server and Excel to explore customer behaviour, identify churn patterns and find out which customers generate the highest revenue risk.

## 1. Data Source

For this project, I used the **SaaS Subscription & Churn Analytics Dataset**, downloaded from Kaggle (author: Riv).

The dataset contains simulated data for a fictional SaaS company called RavenStack. It includes 5 CSV files with information about customers, subscriptions, product usage, churn events and customer support.

The dataset consists of the following tables:

| Table | Rows | Description |
|---|---:|---|
| accounts | 500 | Customer information, industry, country, plan, acquisition channel and churn status |
| subscriptions | 5,000 | Subscription details, seats, MRR/ARR, billing and plan changes |
| feature_usage | 25,000 | Product usage events |
| churn_events | 600 | Churn dates, reasons, refunds and customer feedback |
| support_tickets | 2,000 | Support tickets, priorities, response times, resolution times and satisfaction scores |

Since the data is simulated, the results should be treated as an example of an analytical approach rather than conclusions about a real company.

## 2. Project Objective

I wanted to investigate why customers leave a SaaS company and whether there are any patterns that could help identify customers at risk of churning.

I also wanted to check how customer churn affects monthly recurring revenue (MRR), because losing a large customer can have a much bigger financial impact than losing a small one.

## 3. Business Questions

During the analysis, I focused on the following questions:

1. What percentage of customers churned and how much MRR was lost?
2. Which customer segments have the highest churn rate (plan, industry, country and acquisition channel)?
3. Does trial status affect customer churn?
4. What are the most common reasons for leaving?
5. Is there a relationship between product usage, errors and churn?
6. Do customers who experience more support problems churn more often?
7. Which active customers are at the highest risk of leaving?
8. How much MRR is currently at risk?

## 4. Tools Used

- **SQL Server** – database creation, data loading, data quality checks and analysis.
- **Excel** – Power Query, formulas, pivot tables, customer segmentation and dashboard creation.

## 5. Project Workflow

I divided the project into several steps.

**1. Database creation**

I created a database with five tables and defined primary and foreign keys to establish relationships between them.

File: `sql/01_tables.sql`

**2. Data loading**

I imported the CSV files into staging tables, where all columns were initially stored as text. I then transferred the data into properly typed tables using `INSERT INTO ... SELECT`.

I used this approach because some Boolean values in the CSV files were stored as text (`True` / `False`).

File: `sql/02_load_data.sql`

**3. Data quality checks**

Before starting the analysis, I checked:

- Row counts in each table.
- Missing dates and NULL values.
- Duplicate IDs.
- Consistency between customer and churn records.

**4. SQL analysis**

I prepared 12 SQL queries to investigate churn rates across different customer segments, lost MRR, churn reasons, product usage and customer support.

File: `sql/03_analysis.sql`

**5. Creating an account summary view**

I created a SQL view containing one row per customer account. I used CTEs to aggregate information from different tables before joining them. This helped me avoid duplicate rows caused by one-to-many relationships.

File: `sql/04_view.sql`

**6. Excel analysis and dashboard**

I imported the SQL view into Excel using Power Query.

I added several helper columns, including:

- MRR bands
- Seat bands
- Signup year
- Customer risk score

I then created pivot tables and an interactive dashboard with slicers.

I also calculated key metrics in both SQL Server and Excel to check whether the results were consistent.

## 6. Data Quality Observations

During the data validation stage, I found a few issues worth mentioning:

1. **Duplicate usage IDs:** 21 `usage_id` values appeared twice in the `feature_usage` table (42 rows in total). After checking the records, I found that they represented different events, so I kept them and introduced a surrogate primary key called `usage_row_id`.

2. **Inconsistent churn records:** 35 out of 110 accounts marked as churned did not have a corresponding record in `churn_events`. I also found that some customers had churned and returned. To keep the analysis consistent, I decided to use `accounts.churn_flag` as the main source for measuring churn.

3. **Active subscriptions:** 4,514 out of 5,000 subscriptions had no end date. I treated these subscriptions as active.

4. **Missing dates:** Empty dates were loaded as NULL. I also checked that they were not incorrectly converted to `1900-01-01`.

## 7. Key Findings

The analysis produced several interesting results. Unless stated otherwise, the figures below refer to all 500 customer accounts.

1. **Overall churn:** 22% of customers churned (110 out of 500). Churned subscriptions represented 10.4% of total MRR.

2. **Plan comparison:** All plans had a similar churn rate of approximately 22%. However, Enterprise customers accounted for almost 80% of lost MRR.

3. **Industry:** DevTools had the highest churn rate at 31%, compared with 16% for Cybersecurity.

4. **Acquisition channel:** Customers acquired through events had a churn rate of 30%, while customers referred by partners had a rate of 15%.

5. **Trial accounts:** Customers with trial accounts churned more often (25.8%) than customers without trial accounts (21.1%).

6. **Customer revenue:** Larger customers tended to stay longer. Accounts with $50K+ MRR had a churn rate of 13.8%, compared with approximately 22–23% in other groups.

7. **Churn reasons:** Missing features was the most frequently reported reason for leaving (114 churn events), followed by support and budget (104 each).

8. **Product usage and support:** I did not find meaningful differences between churned and retained customers in product usage, error counts, support resolution times or satisfaction scores.

9. **Customer risk:** My risk segmentation showed a churn rate of 16.1% in the Low-risk group and 32.8% in the High-risk group. There were 39 active High-risk customers, representing $852K in MRR.

### How I calculated the risk score

I created a simple rule-based risk score using three characteristics:

- DevTools industry: 1 point
- Event acquisition channel: 1 point
- Trial account: 1 point

Each characteristic adds one point to the total score.

I used historical churn rates to define these criteria. This is a basic segmentation method, not a predictive machine learning model.

## 8. Recommendations

Based on the results, I would suggest the following actions:

1. **Focus on High-risk customers.** There are 39 active customers in this group, representing $852K in monthly recurring revenue. Customer Success could contact them and check whether they have any problems with the product.

2. **Monitor Enterprise customers separately.** Their churn rate is similar to other plans, but they account for almost 80% of lost MRR. Losing even one large customer can have a significant financial impact.

3. **Review the event acquisition channel.** Customers acquired through events churn twice as often as partner-referred customers. I would investigate their expectations and compare the quality of customers from both channels.

4. **Improve the trial onboarding process.** Trial customers have a higher churn rate. A more structured onboarding process, such as setup calls or feature guides, could help them understand the product better.

5. **Share customer feedback with the product team.** Missing features are the most common reason for churn. I would collect more detailed information about requested features, especially from DevTools customers.

**What I would not prioritise:** Increasing spending on customer support just to reduce churn. In this dataset, customers who left had very similar support experiences to those who stayed.

These recommendations are based on simulated data and would need further validation in a real business environment.

## 9. Excel Dashboard

I also created an interactive Excel dashboard to present the main results.

The dashboard includes:

- Five key performance indicators (KPIs).
- Churn rate by risk level.
- Churn by industry and acquisition channel.
- Churn by MRR band.
- MRR by risk level for active customers.
- Number of customers by risk level.

I added slicers for plan, country and signup year, allowing users to filter the dashboard and explore different customer segments.

![Dashboard](images/dashboard.png)

## 10. Repository Structure

```text
saas-churn-analysis/
│
├── data/
│   └── raw/          Original CSV files
│
├── sql/
│   ├── 01_tables.sql
│   ├── 02_load_data.sql
│   ├── 03_analysis.sql
│   └── 04_view.sql
│
├── excel/            Excel analysis and dashboard
│
├── images/           Dashboard screenshots
│
└── README.md
```
