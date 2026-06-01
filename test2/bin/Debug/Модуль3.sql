SELECT 
    o.id_order,
    c.name AS Заказчик,
    o.order_date AS Дата_заказа,
    p.name AS Продукция,
    oi.quantity AS Количество,
    m.name AS Материал,
    s.quantity AS Норма_расхода,
    m.price AS Цена_материала,
    (s.quantity * m.price) AS Стоимость_материалов_на_единицу,
    (s.quantity * m.price * oi.quantity) AS Итого_по_материалу_в_заказе
FROM Orders o
JOIN Customer c ON o.id_customer = c.id_customer
JOIN OrderItem oi ON o.id_order = oi.id_order
JOIN Product p ON oi.id_product = p.id_product
JOIN Specification s ON oi.id_product = s.id_product
JOIN Material m ON s.id_material = m.id_material
WHERE o.id_order = 1  -- Укажите номер заказа
ORDER BY p.name, m.name;
GO
