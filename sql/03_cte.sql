-- Пять направлений с наибольшей выручкой, в рублях.
WITH payments_by_group AS (
    SELECT e.group_id, count(*) AS payment_count, sum(p.amount) AS revenue
    FROM dance.payments AS p
    INNER JOIN dance.enrollments AS e USING (enrollment_id)
    WHERE p.status = 'paid'
    GROUP BY e.group_id
)
SELECT s.name AS style, sum(m.payment_count)::bigint AS payments, sum(m.revenue) AS revenue_rub
FROM payments_by_group AS m
INNER JOIN dance.groups AS g USING (group_id)
INNER JOIN dance.styles AS s USING (style_id)
GROUP BY s.style_id, s.name
ORDER BY revenue_rub DESC, s.name COLLATE "C"
LIMIT 5;
