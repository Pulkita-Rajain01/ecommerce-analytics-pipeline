/*
  dim_customers.sql
  -----------------
  One row per unique customer with order history and lifetime value.
  Used for: customer segmentation, cohort analysis.
*/

with customers as (
    select * from {{ ref('stg_customers') }}
),

revenue as (
    select * from {{ ref('fct_revenue') }}
),

customer_orders as (
    select
        c.customer_unique_id,
        c.customer_state,
        c.customer_city,
        r.order_id,
        r.total_revenue,
        r.ordered_at,
        row_number() over (
            partition by c.customer_unique_id
            order by r.ordered_at desc
        ) as recency_rank
    from customers c
    inner join revenue r on c.customer_id = r.customer_id
),

latest_location as (
    select
        customer_unique_id,
        customer_state,
        customer_city
    from customer_orders
    where recency_rank = 1
),

customer_metrics as (
    select
        co.customer_unique_id,
        ll.customer_state,
        ll.customer_city,

        count(distinct co.order_id)              as total_orders,
        sum(co.total_revenue)                    as lifetime_value,
        avg(co.total_revenue)                    as avg_order_value,
        min(co.ordered_at)                       as first_order_at,
        max(co.ordered_at)                       as last_order_at,

        -- Segment customers by delivered order count
        case
            when count(distinct co.order_id) = 1  then 'one-time'
            when count(distinct co.order_id) <= 3 then 'repeat'
            else 'loyal'
        end as customer_segment

    from customer_orders co
    inner join latest_location ll
        on co.customer_unique_id = ll.customer_unique_id
    group by 1, 2, 3
)

select * from customer_metrics
