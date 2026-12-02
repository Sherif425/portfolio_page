-- The column's collation (utf8mb4_0900_ai_ci) already ignores upper and lower case, so LOWER() isn't needed.
-- Check the collation in a client's database before you make this change.
SELECT id, email, full_name
FROM customers
WHERE email = 'user123456@example.com';
