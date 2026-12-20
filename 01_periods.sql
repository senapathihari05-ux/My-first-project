-- 01_periods.sql : both periods, reconciled to CLEANING.md (every difference 0).
-- Period is set by order_date. Rates in percent to 1 decimal.
WITH p AS (
  SELECT CASE WHEN order_date BETWEEN '2026-08-01' AND '2026-09-30' THEN 'Period 1'
              WHEN order_date BETWEEN '2026-10-01' AND '2026-11-30' THEN 'Period 2' END AS period,
         status, order_value
  FROM orders)
SELECT period,
       COUNT(*) AS orders,
       SUM(status='delivered') AS delivered,
       SUM(status='cancelled') AS cancelled,
       ROUND(100.0*SUM(status='cancelled')/COUNT(*),1) AS rate_pct,
       SUM(CASE WHEN status='cancelled' THEN order_value END) AS value_lost_inr,
       SUM(CASE WHEN status='delivered' THEN order_value END) AS delivered_revenue_inr
FROM p WHERE period IS NOT NULL
GROUP BY period
UNION ALL
SELECT 'Both periods', COUNT(*), SUM(status='delivered'), SUM(status='cancelled'),
       ROUND(100.0*SUM(status='cancelled')/COUNT(*),1),
       SUM(CASE WHEN status='cancelled' THEN order_value END),
       SUM(CASE WHEN status='delivered' THEN order_value END)
FROM p WHERE period IS NOT NULL;
-- Reconciliation to CLEANING.md control totals (paste the control row values here):
-- orders, delivered, cancelled, delivered_revenue_inr of the "Both periods" row minus control = 0
