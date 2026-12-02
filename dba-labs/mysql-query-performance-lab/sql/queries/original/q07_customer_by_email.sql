-- Login: find a customer by email.
-- Problem: LOWER() hides the column, so a normal index on email can't be used for the lookup.
SELECT id, email, full_name
FROM customers
WHERE LOWER(email) = 'user123456@example.com';
