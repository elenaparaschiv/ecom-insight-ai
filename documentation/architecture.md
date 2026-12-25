# Solution Architecture

[← Back to README](../README.md) · [AI Agent Lifecycle](agent-lifecycle.md)

## Architecture Overview

EcomInsight AI separates data processing, business metric definitions, and AI-driven analytics. The data platform runs locally today; semantic-layer integration is in progress, while the AI components are planned.

| Layer               | Technology                        | Responsibility                                                                            | Status      |
| ------------------- | --------------------------------- | ----------------------------------------------------------------------------------------- | ----------- |
| Data Generation     | Python                            | Generates data for customers, products, orders, payments, returns, campaigns, and targets | Implemented |
| Analytical Database | DuckDB                            | Stores and queries analytical datasets                                                    | Implemented |
| Data Transformation | dbt Core + Medallion Architecture | Builds Bronze, Silver, and Gold models with quality checks                                | Implemented |
| Semantic Layer      | dbt MetricFlow                    | Defines reusable metrics, entities, dimensions, and relationships                         | In progress |
| AI Integration      | Model Context Protocol (MCP)      | Exposes controlled metric discovery and query tools                                       | Planned     |
| AI Agent            | LangGraph + LLM                   | Interprets questions and produces evidence-based explanations                             | Planned     |

## Data Architecture: Bronze, Silver & Gold

The Medallion architecture is implemented using **dbt Core and DuckDB**, separating source preservation, business transformations, and analytical consumption.

| Layer                | Models       | Responsibility                                                                                      |
| -------------------- | ------------ | --------------------------------------------------------------------------------------------------- |
| Bronze               | 8 raw tables | Preserves customers, products, orders, order items, payments, returns, campaigns, and daily targets |
| Silver: Staging      | 8 dbt models | Standardizes source data, types, and naming conventions                                             |
| Silver: Intermediate | 3 dbt models | Applies reusable business transformations and financial calculations                                |
| Gold: Dimensions     | 3 dbt models | Provides customer, product, and campaign attributes                                                 |
| Gold: Facts          | 4 dbt models | Supports order, order-item, return, and daily-sales analysis                                        |

### Gold Models

**Dimensions:** `dim_customers`, `dim_products`, `dim_campaigns`  
**Facts:** `fct_orders`, `fct_order_items`, `fct_returns`, `fct_daily_sales`

Models are built around explicit data grains to support reliable aggregation. **dbt data tests and financial reconciliation** validate key assumptions across layers. See [Architectural Decisions: dbt Core](design-decisions.md#dbt-core) for the testing approach and its benefits, and [Data Modeling](data-modeling.md) for grain and relationships.

### dbt Data Lineage

> **Diagram placeholder:** Add an exported screenshot of the actual dbt lineage graph showing source-to-staging-to-intermediate-to-Gold dependencies.

```bash
dbt docs generate
dbt docs serve
```

The diagram will represent the project's actual models rather than an illustrative flow.

## Semantic Layer: dbt MetricFlow

**Status: In progress**

MetricFlow is intended to define trusted business metrics above Gold models, using entities, dimensions, time granularities, and reusable metric definitions. It separates business calculations from downstream applications and AI prompts.

MetricFlow query execution with the current DuckDB environment still requires compatibility validation.

- [Official MetricFlow documentation](https://docs.getdbt.com/docs/build/about-metricflow)
- [dbt semantic models v2](https://docs.getdbt.com/docs/build/semantic-models?version=2)

A detailed semantic-layer document will be linked after implementation.

## AI Integration

**Status: Planned**

The planned MCP server will expose approved metric discovery and query operations. An AI agent will interpret business questions, select appropriate tools, and explain results without inventing financial calculations.

**dbt transforms data; Gold publishes analytical models; MetricFlow defines metrics; MCP exposes controlled operations; the agent explains findings.** This separation supports independent development and validation.

See [AI Agent Lifecycle](agent-lifecycle.md). AWS production deployment will be designed separately after semantic-layer validation.
