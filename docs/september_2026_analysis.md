# EcomInsight AI | September 2026 Sales Performance

**Report type:** Monthly business performance and diagnostic analysis  
**Comparison:** September 2026 versus August 2026  
**Data:** Synthetic e-commerce transactions in DuckDB (`raw` schema)  
**Status:** Manually analyzed reference report for future AI-agent evaluation

> **Metric scope:** All sales figures are for **completed orders**, after order-item discounts and **before refunds**. They are synthetic monetary units, not verified real-world currency. This report analyzes measurable contributors, not proven causal mechanisms.

## Executive summary

September 2026 sales were **599,619.63**, down from **932,482.14** in August, a decrease of **332,862.51 (35.70%)**. The volume-first decomposition attributes approximately **97.12%** of the change to fewer completed orders and **2.88%** to a lower average order value (AOV).

The slowdown was broad-based: all five product categories, five countries, and five sales channels declined. Electronics was the largest absolute category contributor (**56.10%** of the overall decrease), Sweden was the largest country contributor (**48.40%**), and Paid Search was the largest channel contributor (**32.79%**). These segments were also large contributors to August sales; a large absolute contribution does not necessarily mean unusually poor relative performance.

**Bottom line:** The observed decline is predominantly a completed-order-volume decline. The dataset does not establish why fewer orders were placed.

## 1. Headline sales and decomposition

| Metric | August 2026 | September 2026 | Change |
|---|---:|---:|---:|
| Sales after discounts, before refunds | 932,482.14 | 599,619.63 | **-332,862.51** |
| Average order value (displayed, rounded) | 410.24 | 403.78 | -6.46 |
| Sales growth | | | **-35.70%** |

The decomposition was calculated from **unrounded** order counts and AOV values in `queries/revenue_driver_analysis.sql`:

| Component | Sales effect | Share of total decrease |
|---|---:|---:|
| Order-volume effect | -323,271.42 | 97.12% |
| AOV effect | -9,591.09 | 2.88% |
| **Total** | **-332,862.51** | **100.00%** |

**Calculation method:**

- `Sales = Completed orders × AOV`
- `Volume effect = (September orders - August orders) × August AOV`
- `AOV effect = (September AOV - August AOV) × September orders`
- `Sales change = Volume effect + AOV effect`

This is an exact **volume-first accounting decomposition before rounding**. Changing the order of decomposition can change the split between effects, but not the total sales change. It is not evidence that a particular marketing, inventory, or demand event caused the decrease.

## 2. Product category contributions

| Category | August sales | September sales | Change | Growth | Share of overall change |
|---|---:|---:|---:|---:|---:|
| Electronics | 510,396.48 | 323,649.13 | -186,747.35 | -36.59% | **56.10%** |
| Sports | 156,329.72 | 98,362.70 | -57,967.02 | -37.08% | 17.41% |
| Home | 119,571.83 | 84,056.76 | -35,515.07 | -29.70% | 10.67% |
| Fashion | 93,083.93 | 60,515.38 | -32,568.55 | -34.99% | 9.78% |
| Beauty | 53,100.18 | 33,035.66 | -20,064.52 | -37.79% | 6.03% |
| **Total** | **932,482.14** | **599,619.63** | **-332,862.51** | **-35.70%** | **~100%** |

**Interpretation:** Electronics accounted for over half of the absolute decline, while Beauty had the largest relative decline (**37.79%**). Every category fell, suggesting the drop was not isolated to one product category.

## 3. Country contributions

| Country | August sales | September sales | Change | Growth | Share of overall change |
|---|---:|---:|---:|---:|---:|
| Sweden (SE) | 471,111.26 | 309,997.78 | -161,113.48 | -34.20% | **48.40%** |
| Germany (DE) | 147,507.04 | 87,150.22 | -60,356.82 | -40.92% | 18.13% |
| Norway (NO) | 126,357.22 | 83,650.63 | -42,706.59 | -33.80% | 12.83% |
| Denmark (DK) | 112,877.67 | 76,245.23 | -36,632.44 | -32.45% | 11.01% |
| Finland (FI) | 74,628.95 | 42,575.77 | -32,053.18 | -42.95% | 9.63% |
| **Total** | **932,482.14** | **599,619.63** | **-332,862.51** | **-35.70%** | **100%** |

**Interpretation:** Sweden had the largest absolute impact, reflecting its larger sales base. Finland had the steepest relative decline (**42.95%**). All five countries declined.

## 4. Sales-channel contributions

| Channel | August sales | September sales | Change | Growth | Share of overall change |
|---|---:|---:|---:|---:|---:|
| Paid Search | 262,183.17 | 153,041.26 | -109,141.91 | -41.63% | **32.79%** |
| Organic | 234,382.12 | 148,573.52 | -85,808.60 | -36.61% | 25.78% |
| Email | 137,402.60 | 75,459.64 | -61,942.96 | -45.08% | 18.61% |
| Paid Social | 173,904.96 | 130,633.04 | -43,271.92 | -24.88% | 13.00% |
| Direct | 124,609.29 | 91,912.17 | -32,697.12 | -26.24% | 9.82% |
| **Total** | **932,482.14** | **599,619.63** | **-332,862.51** | **-35.70%** | **~100%** |

**Interpretation:** Paid Search contributed most to the absolute decrease. Email had the steepest percentage decline (**45.08%**). These are *order-associated channel sales*, not proof of advertising effectiveness or incrementality.

## 5. Data validation and reconciliation

- The initial `queries/data_quality.sql` suite returned **zero invalid records across nine checks**.
- The category, country, and channel change totals each reconcile to **-332,862.51**.
- `queries/revenue_reconciliation.sql` returned **16 monthly rows**. The screenshot showed **0.00 differences for the 14 visible rows**; the remaining two rows were not visible. Confirm all 16 before marking this check fully complete.
- Revenue reconciliation checks the arithmetic identity `SUM(quantity × unit_price - discount) = SUM(quantity × unit_price) - SUM(discount)` against the **same source records**. It does **not** independently validate payment capture, source completeness, or refunds.

## 6. Findings, hypotheses, and next investigation

### Supported findings

1. September sales after discounts and before refunds decreased by **35.70%** month over month.
2. Reduced completed-order volume accounted for **97.12%** of the change under the documented decomposition method.
3. All categories, countries, and channels recorded declines.
4. Electronics, Sweden, and Paid Search were the largest absolute contributors within their respective breakdowns. **Do not add their percentages together:** they are overlapping views of the same sales transactions.

### Not established by the data

The analysis cannot determine whether the lower order volume was caused by reduced traffic, conversion, marketing activity, stock availability, pricing, or another factor. The synthetic generator deliberately includes a September 2026 volume reduction; that is the **simulation design**, not an independently discovered real-world business cause.

### Recommended next data additions

- Daily website sessions and checkout conversion rates by channel and country.
- Campaign impressions, clicks, and actual daily advertising spend.
- Inventory availability and out-of-stock events by product.
- Payment failure trends and checkout abandonment.
- Comparable prior-year periods for seasonality-adjusted analysis.

## 7. AI-agent evaluation reference

This document can be used as a **reference narrative** for evaluating EcomInsight AI's future monthly-report tool.

A correct agent response should:

- Use the documented completed-order sales metric (after discounts, before refunds).
- Report the **-332,862.51** change and **-35.70%** month-over-month movement.
- Correctly explain the volume/AOV decomposition and its convention.
- Identify the largest absolute and relative segment contributors without confusing them.
- Reconcile segment totals and label monetary units accurately.
- Avoid presenting unsupported causal explanations as facts.
- Cite the relevant query results or tool outputs.

**Reference SQL:**

- `queries/monthly_sales.sql`
- `queries/monthly_sales_growth.sql`
- `queries/revenue_driver_analysis.sql`
- `queries/september_category_drivers.sql`
- `queries/september_country_drivers.sql`
- `queries/september_channel_drivers.sql`
- `queries/data_quality.sql`
- `queries/revenue_reconciliation.sql`

**Next project step:** complete the final reconciliation check, commit this report on `feature/data-validation`, review the pull request, then begin dbt staging and marts. Later, run local dbt tests before adding GitHub Actions CI.
