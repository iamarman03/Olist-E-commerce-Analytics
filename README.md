# Olist E-commerce Analytics

End-to-end SQL analysis of the Brazilian Olist e-commerce dataset. It answers eight business questions on revenue, customers, delivery, and payments, and presents the results in an interactive Streamlit app.

**Run locally:** see [Run the app locally](#run-the-app-locally) below.

## Tools
MySQL, Python, Pandas, Matplotlib, Seaborn, Streamlit

## Dataset
[Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The raw files are not included in this repo. Download them from Kaggle to reproduce the analysis.

## Business questions and key findings

| # | Question | Key finding |
|---|----------|-------------|
| 1 | Monthly revenue and growth | Revenue peaked in Nov 2017 (+52.4% MoM), then plateaued through mid-2018 |
| 2 | Top product categories | Top 10 categories generate 63.22% of revenue |
| 3 | Customer revenue concentration | Top 10% of customers generate 41.1% of revenue |
| 4 | Effect of late deliveries | Average review score is 4.29 on time vs 2.27 when late |
| 5 | Repeat purchase rate | Only 3.12% of customers placed a second order |
| 6 | Time between first and second order | Same-day orders are the largest group (897 customers) and may be split orders |
| 7 | Delivery time and revenue by state | SP leads revenue (5.07M); AL, AM and AP have the longest delivery times (25-27 days) |
| 8 | Payment methods and order value | Credit card dominates; average payment value rises with installment count |

## Project structure

```
Ecommerce EDA Project/
├── app.py                      # Streamlit app
├── requirements.txt
├── project.ipynb               # Runs the queries and creates the charts
├── olist_findings/             # Query result tables (CSV) used by the app
├── image/                      # Chart images, one folder per question
└── Business_question_queries/
    ├── olist.sql               # Setup, cleaning and EDA
    └── q1.sql ... q8.sql       # Business question queries
```

## Run the app locally

```bash
pip install -r requirements.txt
streamlit run app.py
```

Run the command from the project root so the `olist_findings/` and `image/` folders are found.

## Reproduce the analysis

1. Download the dataset from Kaggle and load it into a MySQL database named `olist`.
2. Run `Business_question_queries/olist.sql` first. It creates the `olist_order_delivered` table and the EDA queries.
3. Run `Business_question_queries/q1.sql` to `Business_question_queries/q8.sql`.
4. Open `olist_analysis.ipynb`, replace `YOUR_PASSWORD` in the connection string with your own MySQL password, and run all cells.

## Notes and limitations
- Revenue is the sum of item prices for delivered orders, Jan 2017 to Aug 2018 (earlier and later months are partial).
- Repeat customers are identified by `customer_unique_id`.
- Same-day second orders may be split orders rather than true repeat purchases.
- Observations describe patterns in the data and do not prove causes.

## Author
**Arman Raj**
[LinkedIn](https://www.linkedin.com/in/arman-raj-421045257/) | armanraj0311@gmail.com