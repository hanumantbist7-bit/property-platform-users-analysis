-- Event Funnel Analysis --
with customercount AS (
select
Event_name,
count(distinct user_id) as customer_count
from events
group by Event_Name
order by customer_count desc
)
select
Event_name,
customer_count,
concat(round((customer_count*100.0)/max(customer_count) over (),1),'%') as Relative_User_Rate
from customercount;

--  Paid Customer Contribution by Source --
with customercount AS (
select
source,
count(distinct user_id) as customer_count
from users
where plan = 'paid'
group by source
order by customer_count desc
)
select 
*,
concat(round ( (customer_count*100.0)/sum(customer_count) over (),2),'%') aS Contibution_percentage
from customercount;

-- Revenue & Customer Contribution by Plan --
select
plan_type,
count(*) as total_transactions,
count(distinct user_id) as total_customers,
sum(Amount) as total_revenue,
concat(round(sum(Amount)*100.0/sum(sum(Amount)) over (),1),'%') as revenue_share_pct
from transactions
group by plan_type
order by total_revenue desc;

--  Retention Query --

-- 1. Rentention by Users -- 
with gapvalue AS (
select
us.user_id,
date(us.signup_date) as day_0,
date(ev.event_date) as event_date,
datediff(date(ev.event_date),date(us.signup_date)) as gap_values
from users as us
left join events as ev
on us.User_ID = ev.User_ID
),
day7and30 AS (select 
user_id,
day_0,
max(case when gap_values = 7 then 1 end)  as is_07,
max(case when gap_values = 30 then 1 end)  as is_30,
case when day_0 <= '2026-11-23' then 1 end as  eligible_d7,
case when day_0 <= '2026-10-31' then 1 end as  eligible_d30
from gapvalue
group by user_id,
day_0
)
select
'day 7' as measure,
sum(eligible_d7) as Eligible_users,
sum( case when is_07 = 1 then 1 end ) as Returned,
concat(round(sum( case when is_07 = 1 then 1 end )*100.0/sum(eligible_d7),2),'%') as Retention_pct
FROM day7and30

union all

select
'day 30' as Measure,
sum(eligible_d30) as Eligible_users,
sum( case when is_30 = 1 then 1 end ) as Returned,
concat (round(sum( case when is_30 = 1 then 1 end )*100.0/sum(eligible_d30),2),'%') as Retention_pct
from day7and30;

-- 2. Rentention by plans -- 
with gapvalue AS (
select
us.plan,
us.user_id,
date(us.signup_date) as day_0,
date(ev.event_date) as event_date,
datediff(date(ev.event_date),date(us.signup_date)) as gap_values
from users as us
left join events as ev
on us.User_ID = ev.User_ID
),
day7and30 AS (select 
plan,
user_id,
day_0,
max(case when gap_values = 7 then 1 end)  as is_07,
max(case when gap_values = 30 then 1 end)  as is_30,
case when day_0 <= '2026-11-23' then 1 end as  eligible_d7,
case when day_0 <= '2026-10-31' then 1 end as  eligible_d30
from gapvalue
group by user_id,
plan,
day_0
)
select
plan,
count(*) as total_users,
sum(eligible_d7) as Eligible_users_d7,
sum( case when is_07 = 1 then 1 end ) as Returned_d7,
concat(round(sum( case when is_07 = 1 then 1 end )*100.0/sum(eligible_d7),2),'%') as Retention_d7_pct,
sum(eligible_d30) as Eligible_users_d30,
sum( case when is_30 = 1 then 1 end ) as Returned_d30,
concat(round(sum( case when is_30 = 1 then 1 end )*100.0/sum(eligible_d30),2),'%') as Retention_d30_pct
from day7and30
group by plan;
/* We can reuse the same structure for:
- Retention by source.
- Retention by device.
- Retention by city. 
*/

-- Average Time to First Payment by Plan -- 
with Transctiondate AS (
select
u.User_ID,
t.plan_type,
MIN(t.Transaction_Date) as first_transaction,
u.Signup_Date
from users AS U
inner join transactions as t
on u.user_id = t.user_id 
group by t.plan_type,
u.signup_date,
u.User_ID
)
select
plan_type,
round(avg(timestampdiff(day,Signup_Date,first_transaction)),0) as average_days_to_first_payment
from Transctiondate
group by plan_type
order by average_days_to_first_payment asc


