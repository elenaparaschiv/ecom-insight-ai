# Solution Architecture

[← Back to README](../README.md) · [AI Agent Lifecycle](agent-lifecycle.md)

## Architecture Overview

EcomInsight AI separates data processing, governed business metrics, and AI-driven analytics. The data platform and MetricFlow semantic layer are implemented locally, with MCP integration underway and AI-agent development planned.

| Layer               | Technology                        | Responsibility                                                                            | Status      |
| ------------------- | --------------------------------- | ----------------------------------------------------------------------------------------- | ----------- |
| Data Generation     | Python                            | Generates data for customers, products, orders, payments, returns, campaigns, and targets | Implemented |
| Analytical Database | DuckDB                            | Stores and queries analytical datasets                                                    | Implemented |
| Data Transformation | dbt Core + Medallion Architecture | Builds Bronze, Silver, and Gold models with quality checks                                | Implemented |
| Semantic Layer      | dbt MetricFlow                    | Defines reusable metrics, entities, dimensions, and relationships                         | Implemented |
| AI Integration      | Model Context Protocol (MCP)      | Exposes controlled metric discovery and query tools                                       | In progress |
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

Models are built around explicit data grains to support reliable aggregation. **dbt data tests and financial reconciliation** validate key assumptions across layers.

See [Architectural Decisions](design-decisions.md#data-quality-and-testing) for the testing approach and [Data Modeling](data-modeling.md) for grain and relationships.

### dbt Data Lineage

> **Diagram placeholder:** Add an exported screenshot of the actual dbt lineage graph showing source-to-staging-to-intermediate-to-Gold dependencies.

```bash
dbt docs generate
dbt docs serve
```

The diagram will represent the project's actual models rather than an illustrative flow.

## Semantic Layer: dbt MetricFlow

**Status: Implemented**

MetricFlow provides governed business metric definitions above the Gold models, separating business calculations from downstream applications and AI prompts.

The semantic layer currently includes:

- **7 semantic models** defining entities, dimensions, and relationships.
- **27 business metrics**, including simple, ratio, and derived metrics.
- **Time dimensions and a time spine** supporting time-based analysis.

MetricFlow has been successfully validated and queried against DuckDB, including financial reconciliation and cross-model metric queries.

For example:

```bash
mf query --metrics total_net_revenue --group-by metric_time__month
```

See [MetricFlow documentation](https://docs.getdbt.com/docs/build/about-metricflow) and [dbt Semantic Models](https://docs.getdbt.com/docs/build/semantic-models?version=2).

## AI Integration: MCP

**Status: In progress**

A local Python MCP server provides an interface between AI applications and the MetricFlow semantic layer.

The server currently exposes three tools:

| Tool              | Purpose                                    |
| ----------------- | ------------------------------------------ |
| `list_metrics`    | Discover registered business metrics       |
| `list_dimensions` | Retrieve available dimensions for a metric |
| `query_metric`    | Executeagainst DuckDB                      |

All three tools have been successfully tested using MCP Inspector.

### Running the MCP Server

From the repository root, with the Python virtual environment activated:

```bash
python -m mcp_server.server
```

The server uses **stdio transport** and waits for requests from an MCP client.

For interactive testing:

```bash
npx @modelcontextprotocol/inspector
```

MCP Inspector launches the configured server automatically, so the Python server does not need to be started separately.

**Next:** Structured responses, metric validation, date filtering, and AI-agent integration.

## AI Agent

**Status: Planned**

The planned LangGraph-based AI agent will interpret business questions, discover approved metrics, execute queries through MCP, and generate evidence-based explanations.

**dbt transforms data; Gold publishes analytical models; MetricFlow defines metrics; MCP exposes controlled operations; the agent explains findings.**

See [AI Agent Lifecycle](agent-lifecycle.md).

AWS production deployment will be designed separately after local AI integration is validated.
