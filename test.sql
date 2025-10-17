SELECT u.id, u.name, o.order_date, o.total
FROM users u
JOIN orders o ON u.id = o.user_id
WHERE u.status = 'active'
AND o.order_date > '2024-01-01'
ORDER BY o.order_date DESC;
