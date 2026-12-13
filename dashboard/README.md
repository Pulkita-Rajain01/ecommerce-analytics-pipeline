# Power BI Dashboard — Connection Guide

## Connect to PostgreSQL

1. Open Power BI Desktop
2. Home → Get Data → More → Database → PostgreSQL
3. Enter:
   - Server: `localhost`
   - Database: `olist_db`
4. Credentials: Username `analyst` / Password `analyst123`
5. Select these tables:
   - `marts.fct_revenue`
   - `marts.dim_customers`
   - `marts.fct_seller_performance`

## Suggested Dashboard Pages

### Page 1 — Revenue Overview
- Line chart: `order_month` vs `total_revenue` (monthly trend)
- KPI cards: Total Revenue, Total Orders, Avg Order Value
- Bar chart: Top 10 months by revenue

### Page 2 — Customer Segmentation
- Donut chart: customers by `customer_segment` (one-time / repeat / loyal)
- Map: customers by `customer_state`
- Bar chart: avg lifetime value by state

### Page 3 — Seller Performance
- Table: Top 20 sellers by `total_revenue`
- Scatter: `total_orders` vs `avg_review_score`
- Bar chart: revenue by `seller_state`
