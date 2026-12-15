-- Создание и загрузка снимка витрины. Выполняется один раз в новой базе.
BEGIN;
CREATE SCHEMA dance_dw;
CREATE TABLE dance_dw.dim_date (
    date_key date PRIMARY KEY,
    year_no integer NOT NULL,
    quarter_no integer NOT NULL CHECK (quarter_no BETWEEN 1 AND 4),
    month_no integer NOT NULL CHECK (month_no BETWEEN 1 AND 12)
);
CREATE TABLE dance_dw.dim_student (
    student_key integer PRIMARY KEY,
    student_name text NOT NULL
);
CREATE TABLE dance_dw.dim_group (
    group_key integer PRIMARY KEY,
    group_name text NOT NULL,
    skill_level text NOT NULL,
    style_name text NOT NULL,
    instructor_name text NOT NULL
);
CREATE TABLE dance_dw.dim_method (
    method_key text PRIMARY KEY
);
CREATE TABLE dance_dw.fact_payment (
    payment_id integer PRIMARY KEY,
    date_key date NOT NULL REFERENCES dance_dw.dim_date,
    student_key integer NOT NULL REFERENCES dance_dw.dim_student,
    group_key integer NOT NULL REFERENCES dance_dw.dim_group,
    method_key text NOT NULL REFERENCES dance_dw.dim_method,
    amount_rub numeric(12,2) NOT NULL CHECK (amount_rub > 0)
);

INSERT INTO dance_dw.dim_date
SELECT DISTINCT paid_on, extract(year FROM paid_on)::integer,
       extract(quarter FROM paid_on)::integer, extract(month FROM paid_on)::integer
FROM dance.payments
WHERE status = 'paid';
INSERT INTO dance_dw.dim_student
SELECT student_id, full_name FROM dance.students;
INSERT INTO dance_dw.dim_group
SELECT g.group_id, g.name, g.skill_level, s.name, i.full_name
FROM dance.groups AS g
JOIN dance.styles AS s USING (style_id)
JOIN dance.instructors AS i USING (instructor_id);
INSERT INTO dance_dw.dim_method VALUES ('cash'), ('card'), ('transfer');
INSERT INTO dance_dw.fact_payment
SELECT p.payment_id, p.paid_on, e.student_id, e.group_id, p.method, p.amount
FROM dance.payments AS p
JOIN dance.enrollments AS e USING (enrollment_id)
WHERE p.status = 'paid';
COMMIT;
