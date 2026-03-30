with base as(
    select user_id,
        date(date_trunc('month', min(start) over (partition by user_id))) as cohort_month,
        first_value(tier) over (partition by user_id order by start asc) as first_tier,
        date(date_trunc('month', start)) as active_month
    from public.cohort_table
),

user_month_cal as(
    select *,
        (extract(year from age(active_month ,cohort_month)) *12 + extract(month from age(active_month, cohort_month))) as user_month
    from base
),


active_users as(
    select cohort_month, first_tier, user_month,
        count(distinct user_id) as active_users
    from user_month_cal
    group by 1, 2, 3
),

cohort_size as(
    select cohort_month, first_tier, count(distinct user_id) as cohort_size
    from user_month_cal
    group by 1, 2
)

select a.*, b.cohort_size
from active_users a
left join cohort_size b using(cohort_month, first_tier)
order by 1, 2, 3

