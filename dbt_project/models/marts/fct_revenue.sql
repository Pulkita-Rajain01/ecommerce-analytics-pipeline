/*
  fct_revenue.sql
  ---------------
  Revenue facts for every delivered order.
  Grain: one row per order.
  Used for: monthly/weekly revenue trends, order size analysis.
*/

with orders as (
    select * from {{ ref('stg_orders') }}
),

order_items as (
    select * from {{ ref('stg_order_items') }}
),

aggregated as (
    select
        o.order_id,
        o.customer_id,
        o.ordered_at,
        date_trunc('month', o.ordered_at)::date  as order_month,
        date_trunc('week',  o.ordered_at)::date  as order_week,
        extract(year  from o.ordered_at)::int    as order_year,
        extract(month from o.ordered_at)::int    as order_month_num,

        count(oi.order_item_id)                  as item_count,
        sum(oi.price)                            as product_revenue,
        sum(oi.freight_value)                    as freight_revenue,
        sum(oi.total_item_value)                 as total_revenue,
        avg(oi.price)                            as avg_item_price

    from orders o
    left join order_items oi on o.order_id = oi.order_id
    where o.order_status = 'delivered'
    group by 1, 2, 3, 4, 5, 6, 7
)

select * from aggregated
