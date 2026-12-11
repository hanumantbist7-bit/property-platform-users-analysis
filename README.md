Property Platform Users Analysis
Funnel, revenue and retention analysis of a property platform, built with SQL (MySQL) and Power BI (DAX, Power Query). All data is simulated.

The business problem
A property platform wants to know four things:
1. Where do users drop off between opening the app and paying?
2. Which acquisition sources bring customers who actually pay?
3. How much revenue does each plan bring in, and how much comes from repeat purchases?
4. Do users come back, and do paying users stay longer?

Dataset (simulated)
Item	        Size
Users	        5,000
Events	      91,610
Transactions	1,112 (900 paying customers)
Period	1 Jun 2026 to 30 Nov 2026
Total revenue	₹20.4 L

Table	        Main columns
users	        User_ID, Signup_Date, City, Device, Source (Organic, Paid_Ads, Referral), Plan (Free, Paid)
events	      Event_ID, User_ID, Event_Date, Event_Name (App_Open, Search, View_Property, Shortlist, Contact_Owner, Pay),                  Property_City, Session_ID
transactions	Transaction_ID, User_ID, Transaction_Date, Amount, Plan_Type (Relax, Super Relax, MoneyBack)

Tools
* SQL (MySQL): joins, CTEs, window functions, aggregation
* Power BI: data modelling, 25 DAX measures, Power Query, slicers, multi-page dashboard

Repository structure

property-platform-users-analysis/
├─ Data Folder/     users.csv, events.csv, transactions.csv
├─ Power BI/        Property_Platform_Users_Analysis.pbix
├─ Screenshots/     one image per dashboard page
├─ sql/             property_platform_analysis.sql
└─ README.md

Dashboard

Page 1: Funnel and Conversion
Funnel and Conversion

Page 2: Revenue and Plans
Revenue and Plans

Page 3: Retention
Retention

Key findings

1. Funnel: 5,000 users become 900 payers (18% conversion)
Stage	           Users	  Conversion from previous stage
App Open	       5,000	  n/a
Search	         4,150	  83%
View Property	   2,850	  69%
Shortlist	       1,650	  58%
Contact Owner	   1,150	  70%
Pay	             900	    78%
* The biggest leak is View Property to Shortlist, where 42% of users stop.
* Once users contact an owner, 78% pay, so the checkout step is working.

2. Acquisition source matters more than volume
* Referral users convert at 36.3%, against 16.5% for Organic and 4.7% for Paid Ads.
* Paid Ads supply 30% of users but only 8% of payers.
* Desktop converts at 13.8%, against 19.7% on mobile.

3. Revenue and plans
* MoneyBack is 23% of paying customers but 38% of revenue. Super Relax contributes 36% and Relax 25%.
* Revenue per paying user (ARPPU) is ₹2,267, against ₹1,835 per order, because 19.6% of customers buy again.
* Repeat purchases make up about 29% of monthly revenue by November.
* 70% of payers pay within 7 days of signing up (average 6.7 days to first payment).

4. Retention
* Overall retention is 9.5% at day 7 and 3.0% at day 30.
* Paid users retain at 12.3% by day 30, against 0.9% for free users (about 13 times higher).
* At day 7, paid users retain at 18.6% against 7.5% for free users.
* Referral users retain best and Paid Ads users worst, which matches the conversion results.

Recommendations
1. Shift acquisition spend from Paid Ads towards referrals.
2. Test a shortlist prompt on the property page to reduce the View Property to Shortlist drop-off.
3. Test re-engagement messages for free users in days 3 to 7.
4. Send a renewal reminder before plans expire, since repeat purchases are driving revenue growth.

SQL analysis
sql/property_platform_analysis.sql contains:
1. Event funnel analysis
2. Paid customer contribution by source
3. Revenue and customer contribution by plan
4. Day-7 and day-30 retention, overall and by plan (retention cut-offs are calculated from the last event date, not typed in)
5. Average days to first payment, by the plan of the first purchase

These queries were used to cross-check the figures shown in the Power BI dashboard.

Method notes
* Retention: each point uses only users old enough to reach that day. Day-7 includes users who signed up on or before 23 Nov, and day-30 includes users who signed up on or before 31 Oct.
* First payment: measured from signup to a user's first transaction overall.
* Plans: a customer can appear under more than one plan, for example after an upgrade, so customer shares by plan can add up to more than 100%.
* MoneyBack: validity is assumed to be 90 days.

Limitations
* The dataset is simulated, so the findings show how I analyse a product funnel, not real market behaviour.
* Paying and staying are linked, but this data can't show which causes which.
* Users who signed up in late November had less time to convert.

How to open the dashboard
1. Download the repository (Code, then Download ZIP) and unzip it.
2. Open Power BI/Property_Platform_Users_Analysis.pbix in Power BI Desktop.
3. If Power BI shows a data source error, go to Home, Transform data, Data source settings, Change Source and point each table to the matching CSV in the Data Folder.
4. Click Refresh.

About me
I'm Hanumant Bist, a data analyst with a revenue operations background (4.8 years at NoBroker, most recently as a Unit Leader). This project is part of my portfolio.
LinkedIn - https://www.linkedin.com/in/hanumant-bist-55322020b/
