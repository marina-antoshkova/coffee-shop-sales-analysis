import csv
import random
from datetime import datetime, timedelta

random.seed(42)  # чтобы данные были одинаковыми при каждом запуске

products = {
    'Капучино':   ('Кофе', 180),
    'Латте':      ('Кофе', 200),
    'Эспрессо':   ('Кофе', 120),
    'Американо':  ('Кофе', 140),
    'Чай':        ('Чай', 100),
    'Круассан':   ('Выпечка', 150),
    'Чизкейк':    ('Десерт', 220),
    'Сэндвич':    ('Еда', 250),
}
payment_methods = ['карта', 'наличные', 'карта', 'карта']  # карта чаще

start_date = datetime(2026, 9, 1)
orders = []
order_id = 1

for day in range(90):  # 3 месяца
    current_date = start_date + timedelta(days=day)
    # в будни больше заказов, чем в выходные
    n_orders = random.randint(25, 40) if current_date.weekday() < 5 else random.randint(15, 25)
    for _ in range(n_orders):
        product = random.choice(list(products.keys()))
        category, price = products[product]
        qty = random.choices([1, 2, 3], weights=[70, 25, 5])[0]
        hour = random.choices(range(8, 22), weights=[5,9,10,8,6,5,4,4,5,6,5,4,3,2])[0]
        minute = random.randint(0, 59)
        orders.append({
            'order_id': order_id,
            'order_date': current_date.strftime('%Y-%m-%d'),
            'order_time': f'{hour:02d}:{minute:02d}:00',
            'product': product,
            'category': category,
            'quantity': qty,
            'unit_price': price,
            'total_price': price * qty,
            'payment_method': random.choice(payment_methods),
        })
        order_id += 1

with open('coffee_sales.csv', 'w', newline='', encoding='utf-8') as f:
    writer = csv.DictWriter(f, fieldnames=orders[0].keys())
    writer.writeheader()
    writer.writerows(orders)

print(f'Готово! Создано {len(orders)} заказов -> coffee_sales.csv')
