#!/usr/bin/env python3
"""Generate reproducible synthetic e-commerce sales data in DuckDB.

Usage:
  pip install duckdb
  python ecom_sales_generator.py --output ecom_sales.duckdb
  python ecom_sales_generator.py --start 2025-09-01 --end 2026-12-31 --seed 42

Synthetic data only. Dates are inclusive; default interval spans 16 calendar months.
"""
import argparse
import calendar
import datetime as dt
import random
from pathlib import Path

import duckdb

CATEGORIES = {
    "Electronics": (80, 950, .24),
    "Home": (18, 240, .34),
    "Fashion": (15, 180, .45),
    "Beauty": (8, 95, .51),
    "Sports": (20, 350, .37),
}
COUNTRIES = ["SE", "NO", "DK", "FI", "DE"]
CHANNELS = ["Organic", "Paid Search", "Paid Social", "Email", "Direct"]
MONTH_FACTOR = {1: .82, 2: .86, 3: .96, 4: 1.02, 5: 1.08, 6: 1.04, 7: .91, 8: 1.00, 9: 1.05, 10: 1.17, 11: 1.52, 12: 1.38}


def weighted(rng, choices, weights):
    return rng.choices(choices, weights=weights, k=1)[0]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--start', default='2025-09-01')
    ap.add_argument('--end', default='2026-12-31')
    ap.add_argument('--output', default='ecom_sales.duckdb')
    ap.add_argument('--seed', type=int, default=42)
    ap.add_argument('--base-orders-per-day', type=int, default=65)
    ap.add_argument('--customers', type=int, default=6000)
    ap.add_argument('--products', type=int, default=450)
    args = ap.parse_args()
    start, end = dt.date.fromisoformat(args.start), dt.date.fromisoformat(args.end)
    if end < start or args.base_orders_per_day < 1 or args.customers < 1 or args.products < 1:
        ap.error('Invalid date range or record counts')
    rng = random.Random(args.seed)
    out = Path(args.output)
    out.parent.mkdir(parents=True, exist_ok=True)
    if out.exists():
        ap.error(f'Output already exists: {out} (choose a new --output to avoid overwriting)')
    con = duckdb.connect(str(out))
    try:
        con.execute('CREATE SCHEMA raw')
        con.execute('CREATE TABLE raw.customers(customer_id INTEGER, signup_date DATE, country VARCHAR, acquisition_channel VARCHAR)')
        con.execute('CREATE TABLE raw.products(product_id INTEGER, category VARCHAR, product_name VARCHAR, list_price DECIMAL(12,2), unit_cost DECIMAL(12,2))')
        con.execute('CREATE TABLE raw.orders(order_id INTEGER, customer_id INTEGER, order_ts TIMESTAMP, country VARCHAR, channel VARCHAR, order_status VARCHAR, campaign_id INTEGER)')
        con.execute('CREATE TABLE raw.order_items(order_item_id INTEGER, order_id INTEGER, product_id INTEGER, quantity INTEGER, unit_price DECIMAL(12,2), discount_amount DECIMAL(12,2))')
        con.execute('CREATE TABLE raw.payments(payment_id INTEGER, order_id INTEGER, payment_ts TIMESTAMP, amount DECIMAL(12,2), payment_status VARCHAR)')
        con.execute('CREATE TABLE raw.returns(return_id INTEGER, order_item_id INTEGER, return_date DATE, return_quantity INTEGER, refund_amount DECIMAL(12,2), return_reason VARCHAR)')
        con.execute('CREATE TABLE raw.campaigns(campaign_id INTEGER, campaign_name VARCHAR, channel VARCHAR, start_date DATE, end_date DATE, spend DECIMAL(12,2))')
        con.execute('CREATE TABLE raw.daily_targets(target_date DATE, target_orders INTEGER, target_net_sales DECIMAL(12,2))')
        customers = []
        for cid in range(1, args.customers + 1):
            signup = start - dt.timedelta(days=rng.randint(0, 500))
            customers.append((cid, signup, weighted(rng, COUNTRIES, [52, 13, 11, 9, 15]), weighted(rng, CHANNELS, [29, 25, 18, 14, 14])))
        con.executemany('INSERT INTO raw.customers VALUES (?, ?, ?, ?)', customers)
        category_names = list(CATEGORIES)
        products = []
        for pid in range(1, args.products + 1):
            cat = category_names[(pid - 1) % len(category_names)]
            lo, hi, margin = CATEGORIES[cat]
            price = round(rng.uniform(lo, hi), 2)
            cost = round(price * (1 - margin) * rng.uniform(.92, 1.07), 2)
            products.append((pid, cat, f'{cat} Item {pid:03d}', price, cost))
        con.executemany('INSERT INTO raw.products VALUES (?, ?, ?, ?, ?)', products)
        campaigns = []
        campaign_dates = [(2025, 11, 'Black Friday'), (2025, 12, 'Holiday'), (2026, 6, 'Summer'), (2026, 11, 'Black Friday'), (2026, 12, 'Holiday')]
        for idx, (year, month, name) in enumerate(campaign_dates, 1):
            campaigns.append((idx, f'{name} {year}', 'Paid Social' if month == 6 else 'Paid Search', dt.date(year, month, 1), dt.date(year, month, calendar.monthrange(year, month)[1]), round(rng.uniform(4000, 18000), 2)))
        con.executemany('INSERT INTO raw.campaigns VALUES (?, ?, ?, ?, ?, ?)', campaigns)
        orders, items, payments, returns, targets = [], [], [], [], []
        order_id = item_id = payment_id = return_id = 0
        current = start
        # Customer loyalty: a subset receives repeat orders disproportionately.
        loyal_customer_indices = list(range(0, args.customers, 8))
        while current <= end:
            seasonal = MONTH_FACTOR[current.month]
            weekday = 1.13 if current.weekday() in (5, 6) else 1.0
            # Marketing events and predictable seasonal peaks.
            event = 1.0
            if current.month == 11 and current.day >= 24:
                event = 2.05
            elif current.month == 12 and current.day <= 18:
                event = 1.27
            elif current.month == 1 and current.day <= 10:
                event = 1.22
            # 2026 business trend, plus a visible September dip for RCA exercises.
            trend = 1.10 if current.year == 2026 else 1.0
            disruption = .70 if current.year == 2026 and current.month == 9 else 1.0
            expected = args.base_orders_per_day * seasonal * weekday * event * trend * disruption
            count = max(1, round(rng.gauss(expected, max(2, expected ** .5))))
            targets.append((current, round(expected * 1.04), round(expected * 1.04 * 125, 2)))
            active_campaigns = [c[0] for c in campaigns if c[3] <= current <= c[4]]
            for _ in range(count):
                order_id += 1
                cust = rng.choice(loyal_customer_indices) if rng.random() < .42 else rng.randrange(args.customers)
                customer = customers[cust]
                channel = weighted(rng, CHANNELS, [25, 27, 20, 14, 14])
                campaign_id = rng.choice(active_campaigns) if active_campaigns and channel in ('Paid Search', 'Paid Social') and rng.random() < .65 else None
                order_ts = dt.datetime.combine(current, dt.time(rng.randrange(24), rng.randrange(60), rng.randrange(60)))
                status = weighted(rng, ['completed', 'cancelled', 'failed'], [94, 4, 2])
                orders.append((order_id, customer[0], order_ts, customer[2], channel, status, campaign_id))
                subtotal = 0.0
                for _line in range(weighted(rng, [1, 2, 3, 4], [50, 31, 15, 4])):
                    item_id += 1
                    product = rng.choice(products)
                    qty = weighted(rng, [1, 2, 3], [83, 14, 3])
                    price = product[3]
                    discount_rate = weighted(rng, [0, .05, .10, .20], [68, 14, 12, 6])
                    if current.month in (11, 12):
                        discount_rate = min(.30, discount_rate + (0.10 if rng.random() < .45 else 0))
                    discount = round(price * qty * discount_rate, 2)
                    line_total = round(price * qty - discount, 2)
                    items.append((item_id, order_id, product[0], qty, price, discount))
                    subtotal += line_total
                    # Returns are linked to an individual line, with category-specific propensity.
                    return_chance = {'Fashion': .16, 'Electronics': .055, 'Home': .045, 'Beauty': .025, 'Sports': .065}[product[1]]
                    if status == 'completed' and rng.random() < return_chance:
                        return_day = current + dt.timedelta(days=rng.randint(3, 30))
                        if return_day <= end:
                            return_id += 1
                            return_qty = rng.randint(1, qty)
                            refund = round(line_total * return_qty / qty, 2)
                            returns.append((return_id, item_id, return_day, return_qty, refund, weighted(rng, ['size', 'damaged', 'changed_mind', 'other'], [35, 22, 33, 10])))
                payment_id += 1
                payments.append((payment_id, order_id, order_ts, round(subtotal, 2) if status == 'completed' else 0.0, 'captured' if status == 'completed' else 'voided'))
            current += dt.timedelta(days=1)
        for table, rows in [('orders', orders), ('order_items', items), ('payments', payments), ('returns', returns), ('daily_targets', targets)]:
            placeholders = ', '.join(['?'] * len(rows[0])) if rows else None
            if rows:
                con.executemany(f'INSERT INTO raw.{table} VALUES ({placeholders})', rows)
        print(f'Created {out} with {len(orders):,} orders, {len(items):,} order items, {len(returns):,} returns')
        print(f'Coverage: {start} through {end} (inclusive); seed={args.seed}')
    finally:
        con.close()


if __name__ == '__main__':
    main()
