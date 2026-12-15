CREATE INDEX payments_paid_on_cover_idx ON dance.payments (paid_on)
    INCLUDE (enrollment_id, amount)
    WHERE status = 'paid';
