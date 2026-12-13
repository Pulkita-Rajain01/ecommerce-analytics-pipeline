/*
  fct_seller_performance.sql
  --------------------------
  Revenue and volume metrics per seller.
  Used for: seller leaderboard, top products dashboard page.
*/

with order_items as (
    select * from {{ ref('stg_order_items') }}
),

orders as (
    select * from {{ ref('stg_orders') }}
),

sellers as (
    select * from {{ ref('stg_sellers') }}
),

reviews as (
    select
        order_id,
        avg(review_score) as avg_review_score
    from {{ ref('stg_order_reviews') }}
    group by 1
),

seller_metrics as (
    select
        oi.seller_id,
        s.seller_city,
        s.seller_state,

        count(distinct oi.order_id)              as total_orders,
        count(oi.order_item_id)                  as total_items_sold,
        sum(oi.price)                            as total_revenue,
        avg(oi.price)                            as avg_item_price,
        avg(r.avg_review_score)                  as avg_review_score,

        min(o.ordered_at)                        as first_sale_at,
        max(o.ordered_at)                        as last_sale_at

    from order_items oi
    left join orders  o on oi.order_id  = o.order_id
    left join sellers s on oi.seller_id = s.seller_id
    left join reviews r on oi.order_id  = r.order_id
    where o.order_status = 'delivered'
    group by 1, 2, 3
)

select * from seller_metrics
