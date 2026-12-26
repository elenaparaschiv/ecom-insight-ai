# Architectural Decisions and Technology Selection

[← Back to README](../README.md) · [Solution Architecture](architecture.md)

## Medallion Architecture

The Medallion architecture separates data ingestion, transformation, and business logic:

- **Bronze:** Preserves raw source data for traceability.
- **Silver:** Cleans, standardizes, and applies business transformations.
- **Gold:** Provides validated facts and dimensions for analytical consumption.

This improves maintainability, simplifies debugging, supports reprocessing, and allows quality checks at meaningful boundaries.

## DuckDB

DuckDB was selected for its **analytical performance, zero database licensing cost, and lightweight local setup**. It runs embedded in the application process, avoiding a dedicated database server.

### Key Advantages

- **Cost:** Free and open-source, with no warehouse compute charges for local execution.
- **Performance:** Columnar storage and vectorized query execution suited to aggregations and joins.
- **Simplicity:** No separate database server to deploy or maintain.
- **Python integration:** Fits the data-generation and analysis workflow.
- **Development speed:** Enables local iteration without cloud provisioning.

### Alternatives Considered

| Technology      | Strength                       | Trade-off for EcomInsight AI                               |
| --------------- | ------------------------------ | ---------------------------------------------------------- |
| **DuckDB**      | Embedded analytical SQL engine | Less suited to shared, highly concurrent server workloads  |
| Amazon Redshift | Managed analytical warehouse   | Cloud provisioning and compute cost for a local project    |
| Snowflake       | Elastic cloud analytics        | Usage-based pricing and external infrastructure            |
| SQL Server      | Mature relational platform     | Server setup and administration overhead for this workload |

The selection reflects the project's current scale and budget, **not a claim of personally benchmarked superiority** over these systems. Published DuckDB benchmarks support its performance-oriented design, but production selection will depend on measured workload latency, concurrency, cost, and compatibility.

## dbt Core

dbt Core was selected to organize SQL transformations as **modular, version-controlled, testable models** instead of maintaining large standalone SQL scripts.

### Modular Transformations

Staging, intermediate, and Gold models isolate responsibilities, making business logic easier to reuse, review, debug, and maintain.

### Dependency Management

`ref()` defines dependencies between models, allowing dbt to build a directed acyclic graph (DAG) and execute models in dependency order.

### Data Quality and Testing

Testing is a key reason for using dbt: it allows data quality rules to live alongside transformation code and be checked repeatedly as models evolve.

The project implements both **generic and singular dbt data tests**.

| Test type                      | What it protects                         | EcomInsight AI example                                             |
| ------------------------------ | ---------------------------------------- | ------------------------------------------------------------------ |
| Generic: `not_null`            | Required identifiers and attributes      | Every order has an `order_id`                                      |
| Generic: `unique`              | Expected model grain                     | One record per `order_id` in `fct_orders`                          |
| Generic: `relationships`       | Referential integrity                    | Order customer keys map to customer records                        |
| Generic: `accepted_values`     | Controlled business categories           | Valid order statuses                                               |
| Singular: Business-rule tests  | Domain-specific data constraints         | Valid discounts, quantities, and refund amounts                    |
| Singular: Reconciliation tests | Financial consistency across Gold models | Order versus item revenue, refunds, gross profit, and daily totals |

**Tests across the pipeline:**

- **Sources and staging:** Detect invalid or missing keys and unexpected values early.
- **Intermediate:** Check business rules and the outputs of joins or calculations.
- **Gold:** Protect fact grain and relationships, and reconcile financial totals.

**Financial reconciliation:**

Five singular SQL tests validate financial consistency across the Gold layer:

- Order-level versus item-level financial totals.
- Refund amounts across orders and returns.
- Estimated gross profit against revenue and costs.
- Completed orders against daily aggregates.
- Order-level versus daily net revenue.

These tests return failing records when reconciliation differences exceed the configured tolerance.

**Benefits:**

1. **Earlier error detection:** Failures are easier to trace to a particular layer.
2. **Regression protection:** Changes to SQL can be checked against existing expectations.
3. **Financial accuracy:** Grain checks and reconciliation reduce the risk of double-counted sales, discounts, and refunds.
4. **Trustworthy downstream metrics:** MetricFlow and the planned AI agent can rely on tested Gold data rather than unchecked calculations.
5. **Automation readiness:** Tests can become CI/CD quality gates when GitHub Actions is introduced.

The current dbt test0 data tests\*\*, covering source, staging, intermediate, and Gold models, including business-rule and financial reconciliation checks.

All 170 tests passed in the latest full validation run.

```bash
dbt test
```

Test counts and results reflect the current implementation and may change as the project evolves. A passing test suite validates its configured assertions; it does not guarantee that every possible business error has been detected.

### Documentation and Lineage

dbt documents models and dependencies, providing a navigable lineage graph that makes transformation impact easier to understand.

### Version Control

Models, tests, and documentation live in Git, supporting reviews, reproducible changes, and future CI/CD automation.

## Dimensional Modeling

Gold separates business events into fact tables and descriptive attributes into dimensions:

- `fct_orders`: Order-level business metrics.
- `fct_order_items`: Product-level sales analysis.
- `dim_customers`: Customer attributes.
- `dim_products`: Product information.

Dimensional modeling simplifies analytical aggregation compared with repeatedly joining highly normalized transactional tables. Explicit fact grain is essential to avoid duplicating financial amounts when joining one-to-many relationships.

## dbt MetricFlow

MetricFlow was selected to provide **governed, reusable business metric definitions** for downstream analytics and future AI applications.

The implementation uses the **dbt v1.12+ model-embedded semantic specification**, with semantic definitions maintained alongside the Gold models.

The current semantic layer includes:

- **7 semantic models** covering Gold facts and dimensions.
- **27 business metrics**, including simple, ratio, and derived metrics.
- **Entities and dimensions** defining analytical relationships and available breakdowns.
- **Time dimensions and a time spine** supporting time-based analysis.
- **Validated cross-model queries**, including revenue by customer acquisition channel and marketing campaign.

MetricFlow has been successfully executed against the project's local DuckDB database. Semantic configuration validation completed without errors or warnings, and selected financial metrics have been reconciled against Gold SQL calculations.

### AI Integration

The planned MCP interface will expose approved metric definitions and queries to the AI agent.

For example, a question about September net revenue can use the governed `total_net_revenue` metric instead of relying on an LLM-generated financial calculation.

This separates metric definitions from AI reasoning and reduces the risk of inconsistent calculations across consumers.

**The MetricFlow foundation is implemented and validated. Advanced metrics, MCP integration, and the AI agent remain planned work.**

## References

- [DuckDB: Why DuckDB?](https://duckdb.org/why_duckdb)
- [DuckDB: Benchmarking Performance](https://duckdb.org/2024/06/26/benchmarks-over-time)
- [DuckDB: Columnar Storage](https://duckdb.org/2026/11/10/ducks-in-a-column)
- [dbt: Data Testing](https://docs.getdbt.com/docs/build/data-tests)
- [dbt: Testing Best Practices](https://docs.getdbt.com/blog/test-smarter-where-tests-should-go)
- [dbt: MetricFlow](https://docs.getdbt.com/docs/build/about-metricflow)
