# Business Metrics: EcomInsight AI

This document is the single reference for how every business metric is calculated.
The dbt models, the MCP tools and the AI agent must all follow these definitions.
If a number differs between two reports, this file decides which one is correct.

- **Data source:** synthetic e-commerce data in DuckDB (`raw` schema)
- **Coverage:** 2025-09-01 to 2026-12-31
- **Version:** 1.0 (draft, to be validated after Phase 2 queries are run)

---

## 1. Global rules

These rules apply to every metric unless a metric says otherwise.

| Rule | Definition |
|---|---|
| Order scope | Only orders with `order_status = 'completed'` count toward sales metrics. Cancelled and failed orders are excluded. |
| Period attribution | Every amount is attributed to the **original order date** (`orders.order_ts`), not the date a return happened. |
| Refund attribution | A refund belongs to the month of the original order, even if the return was made in a later month. |
| Currency | All amounts are in a single synthetic currency. No conversion is applied. |
| Time boundaries | Use a half-open interval: `order_ts >= start_date AND order_ts < end_date`. |
| Source of truth for revenue | `order_items` (quantity, unit_price, discount_amount) and `returns` (refund_amount). The `payments` table is **not** used to calculate revenue. |
| Join safety | Never join `order_items` and `returns` directly before aggregating. Aggregate returns per `order_item_id` first, to avoid duplicating amounts. |

---

## 2. Core metrics

| Metric | Formula | Grain of the input | Notes |
|---|---|---|---|
| **Gross sales** | `SUM(quantity * unit_price)` | Order item | Before any discount or refund. |
| **Discounts** | `SUM(discount_amount)` | Order item | Always stored as a positive number. |
| **Sales amount** | `Gross sales - Discounts` | Order item | Also called sales after discounts. Before refunds. |
| **Refunds** | `SUM(refund_amount)` | Return record | Always stored as a positive number. |
| **Net revenue** | `Gross sales - Discounts - Refunds` | Reporting period | The main revenue KPI. |
| **Order count** | `COUNT(DISTINCT order_id)` | Order | Completed orders only. |
| **Units sold** | `SUM(quantity)` | Order item | Completed orders only. |
| **Average order value (AOV)** | `Sales amount / Order count` | Reporting period | Based on sales amount, before refunds. |
| **Estimated COGS** | `SUM(quantity * unit_cost) - SUM(returned_quantity * unit_cost)` | Order item | Returned units reverse their product cost. |
| **Gross profit** | `Net revenue - Estimated COGS` | Reporting period | After discounts and refunds. |
| **Gross margin %** | `Gross profit / Net revenue * 100` | Reporting period | Returns NULL when net revenue is 0. |
| **Returned units** | `SUM(return_quantity)` | Return record | Linked to the original order item. |
| **Return rate (units)** | `Returned units / Units sold * 100` | Reporting period | Original order date attribution. |
| **Refund rate (value)** | `Refunds / Sales amount * 100` | Reporting period | Useful when returned items have different prices. |

---

## 3. Growth and comparison metrics

| Metric | Formula | Notes |
|---|---|---|
| **Change (absolute)** | `Current period - Previous period` | Same metric, same definition in both periods. |
| **Growth % (MoM, WoW)** | `(Current - Previous) / NULLIF(Previous, 0) * 100` | NULL if the previous period is 0. |
| **Actual vs target %** | `Actual / Target * 100` | Target comes from `raw.daily_targets`. See the note on targets below. |

### Revenue change decomposition (for root cause analysis)

Revenue can be split into two measurable effects:

```
Sales amount = Order count x AOV
```

For a comparison of period 0 (previous) and period 1 (current):

| Effect | Formula |
|---|---|
| Volume effect | `(Orders1 - Orders0) * AOV0` |
| Value effect | `(AOV1 - AOV0) * Orders1` |
| Total change | `Volume effect + Value effect` |

The two effects add up exactly to the total change in sales amount.

The same approach is used for dimensions (category, country, channel):
the contribution of one segment is `Segment sales (current) - Segment sales (previous)`,
and the share of the total change is `Segment contribution / Total change`.

> **Important:** these calculations show **what changed and by how much**.
> They do not prove **why** customers behaved differently.
> The AI agent must report measured contributors as facts and any causal explanation as a hypothesis.

---

## 4. Metric catalogue (for MCP tools and the AI agent)

Each entry uses the same documentation style as the SQL queries.

### net_revenue

```
Purpose:  Revenue after discounts and refunds, the main business KPI.
Args:     start_date, end_date (end exclusive), optional dimension filter
Returns:  net_revenue
Grain:    One value per reporting period (or per dimension value)
Formula:  gross_sales - discounts - refunds
```

### order_count

```
Purpose:  Number of completed orders.
Args:     start_date, end_date (end exclusive), optional dimension filter
Returns:  order_count
Grain:    One value per reporting period (or per dimension value)
Formula:  COUNT(DISTINCT order_id) where order_status = 'completed'
```

### average_order_value

```
Purpose:  Average sales amount per completed order.
Args:     start_date, end_date (end exclusive), optional dimension filter
Returns:  average_order_value
Grain:    One value per reporting period (or per dimension value)
Formula:  sales_amount / order_count
```

### gross_profit

```
Purpose:  Profit after product cost, discounts and refunds.
Args:     start_date, end_date (end exclusive), optional dimension filter
Returns:  gross_profit, gross_margin_pct
Grain:    One value per reporting period (or per dimension value)
Formula:  net_revenue - estimated_cogs
```

### return_rate

```
Purpose:  Share of sold units that were returned.
Args:     start_date, end_date (end exclusive), optional dimension filter
Returns:  return_rate_pct
Grain:    One value per reporting period (or per dimension value)
Formula:  returned_units / units_sold * 100
```

---

## 5. Allowed dimensions

| Dimension | Source column | Cardinality (expected) |
|---|---|---|
| Product category | `products.category` | 5 |
| Country | `orders.country` | 5 |
| Sales channel | `orders.channel` | 5 |
| Campaign | `orders.campaign_id` joined to `campaigns` | 5, plus orders without a campaign |
| Time | `orders.order_ts` (day, week, month) | Daily grain |

Weeks start on Monday (DuckDB `DATE_TRUNC('week', ...)`).

---

## 6. Known assumptions and limitations

1. **Gross profit is an estimate.** It uses `products.unit_cost` and ignores shipping, payment fees, marketing spend and damaged stock.
2. **Returned units reverse their product cost.** This is a simplification. In reality, damaged items cannot always be resold.
3. **Refunds follow the original order month.** This gives a consistent cohort view but is not an accounting or cash-flow report. Recent months can show lower return rates simply because returns have not happened yet.
4. **Category gross profit before refunds.** The exploration query `category_performance.sql` calculates profit as sales amount minus cost *before refunds*. In dbt this must be renamed (for example `gross_profit_before_refunds`) or recalculated using the definition above, so there is only one meaning of `gross_profit`.
5. **Channel is not marketing attribution.** Sales by channel show where orders came from, not incremental impact or return on ad spend.
6. **Targets are synthetic.** `daily_targets` was generated from expected volume, so actual vs target comparisons are only useful for practising the workflow.
7. **Payments are not reconciled yet.** Reconciling payments with order totals is a data quality task for Phase 3.

---

## 7. Change log

| Version | Date | Change |
|---|---|---|
| 1.0 | 2026-12-19 | First draft of metric definitions created during Phase 2. |
