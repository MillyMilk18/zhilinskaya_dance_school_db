-- Реестр записей в группы, включая записи без платежей.
SELECT e.enrollment_id, s.full_name AS student, g.name AS group_name,
       e.enrolled_on, coalesce(p.status, 'no_payment') AS payment_status,
       p.amount AS payment_amount_rub, p.paid_on
FROM dance.enrollments AS e
INNER JOIN dance.students AS s USING (student_id)
INNER JOIN dance.groups AS g USING (group_id)
LEFT JOIN dance.payments AS p USING (enrollment_id)
ORDER BY s.student_id, e.enrollment_id;
