-- Недельная динамика выручки по бачате и джаз-фанку.
WITH bounds AS (
    SELECT date_trunc('month', min(paid_on)::timestamp)::date AS first_day,
           date_trunc('month', max(paid_on)::timestamp) + interval '1 month - 1 day' AS last_day
    FROM dance.payments
    WHERE status = 'paid'
), weeks AS (
    SELECT week_start::date
    FROM bounds
    CROSS JOIN LATERAL generate_series(first_day::timestamp, last_day, interval '1 week') AS w(week_start)
), receipts AS (
    SELECT g.style_id, first_day + 7 * ((p.paid_on - first_day) / 7) AS week_start,
           sum(p.amount) AS revenue_rub
    FROM dance.payments AS p
    INNER JOIN dance.enrollments AS e USING (enrollment_id)
    INNER JOIN dance.groups AS g USING (group_id)
    CROSS JOIN bounds
    WHERE p.status = 'paid'
    GROUP BY g.style_id, week_start
), weekly_series AS (
    SELECT s.style_id, w.week_start, s.name, coalesce(r.revenue_rub, 0) AS revenue_rub
    FROM dance.styles AS s
    CROSS JOIN weeks AS w
    LEFT JOIN receipts AS r USING (style_id, week_start)
    WHERE s.name IN ('Бачата', 'Джаз-фанк')
)
SELECT name AS style, week_start, revenue_rub,
       sum(revenue_rub) OVER (w ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
           AS cumulative_rub,
       lag(revenue_rub) OVER w AS previous_week_rub,
       revenue_rub - lag(revenue_rub) OVER w AS change_rub
FROM weekly_series
WINDOW w AS (PARTITION BY style_id ORDER BY week_start)
ORDER BY style_id, week_start;
