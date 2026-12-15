-- Пять направлений с наибольшей выручкой по данным витрины.
SELECT g.style_name AS style, count(*) AS payments, sum(f.amount_rub) AS revenue_rub
FROM dance_dw.fact_payment AS f
INNER JOIN dance_dw.dim_group AS g USING (group_key)
GROUP BY g.style_name
ORDER BY revenue_rub DESC, g.style_name COLLATE "C"
LIMIT 5;
