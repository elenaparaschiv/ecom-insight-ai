# Data Modeling: From Raw Events to Trusted Business Measures

[← Back to README](../README.md) · [Solution Architecture](architecture.md)

## Raw Source Domains

The Python data generator creates eight source tables: customers, products, orders, order items, payments, returns, campaigns, and daily targets.

## Medallion Layers

- **Bronze:** Preserves raw inputs for traceability and reprocessing.
- **Silver staging:** Standardizes types, naming, and source quality.
- **Silver intermediate:** Applies reusable business rules, including aggregating returns at the appropriate grain before joining financial measures.
- **Gold:** Publishes business-ready facts and dimensions for reporting and future semantic definitions.

## Fact and Dimension Design

| Gold model        | Grain                          | Purpose                              |
| ----------------- | ------------------------------ | ------------------------------------ |
| `fct_orders`      | One row per order              | Order-level revenue and order counts |
| `fct_order_items` | One row per order item         | Product-level sales analysis         |
| `fct_returns`     | One row per return transaction | Return and refund analysis           |
| `fct_daily_sales` | One row per reporting date     | Daily KPIs and targets               |
| `dim_customers`   | One row per customer           | Customer attributes                  |
| `dim_products`    | One row per product            | Product descriptors and costs        |
| `dim_campaigns`   | One row per campaign           | Campaign attributes                  |

## Gold Layer: Entity Relationship Diagram

The ERD below shows the seven Gold models, their **logical** primary and foreign keys, and the relationships documented in the dbt manifest.

![Gold Layer Entity Relationship Diagram](images/gold-layer-erd.png)

### Key Relationships

- **Customers → Orders:** One customer can have multiple orders.
- **Orders → Order Items:** One order can contain multiple items.
- **Products → Order Items:** A product can appear in many order items.
- **Order Items → Returns:** Returns reference individual order items.
- **Orders → Returns:** Return records also identify their original order.
- **Products → Returns:** Return records identify the returned product.
- **Campaigns → Orders:** An order may optionally be associated with a campaign; this logical relationship is not covered by a corresponding relationship test in the supplied manifest.

`fct_daily_sales` is an aggregate at **one row per reporting date** and is shown separately from transaction-level relationships. Its dependency on `fct_orders` is a **transformation dependency**, not a foreign-key relationship.

_The diagram represents logical keys and relationships, not database-enforced PK/FK constraints. The solid lines correspond to configured dbt relationship tests; the dashed campaign line represents an intended relationship._

## Normalized vs. Denormalized

Normalized source tables avoid unnecessary duplication but require joins for analysis. Gold facts and dimensions offer a simpler analytical interface while retaining explicit grains. This is particularly important when joining orders, order items, and returns: joining measures at incompatible grains can multiply financial amounts.

## Financial Reconciliation

Before exposing measures through MetricFlow, validate key uniqueness, non-null identifiers, relationship integrity, order-status rules, discounts, refunds, and reporting dates. Compare semantic query results with reconciled Gold totals.

The ERD was generated programmatically from the project's dbt manifest metadata.
