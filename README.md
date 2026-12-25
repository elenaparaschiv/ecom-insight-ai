# EcomInsight AI

### From Business Problems to AI-Powered Insights

EcomInsight AI is an end-to-end **Data Engineering and AI analytics project** designed to investigate business performance across five European e-commerce markets.

## The Business Problem

E-commerce businesses generate large volumes of data through purchases, payments, returns, and marketing activities.

During a performance investigation, analysts identified a **35.7% revenue decline in September 2026**.

Identifying the drivers behind these changes requires analysts to combine multiple datasets, validate financial metrics, and investigate business performance across different dimensions.

**EcomInsight AI aims to automate these investigations using AI agents, enabling faster, data-driven business decisions.**

## Explore the Project

| Section                                                      | Description                                                              |
| ------------------------------------------------------------ | ------------------------------------------------------------------------ |
| [Business Problem](documentation/business-problem.md)        | September revenue decline, investigation, and key findings.              |
| [Solution Architecture](documentation/architecture.md)       | Medallion architecture, dbt, DuckDB, MetricFlow, and AI integration.     |
| [Design Decisions](documentation/design-decisions.md)        | Technology choices, data modeling, trade-offs, and scalability.          |
| [AI Agent](documentation/agent-lifecycle.md)                 | Planned AI-driven investigations using MCP and trusted business metrics. |
| [Challenges & Key Learnings](documentation/key-learnings.md) | Engineering challenges, solutions, and architectural learnings.          |

## Tech Stack

| Component           | Technology                       | Purpose                                            | Status         |
| ------------------- | -------------------------------- | -------------------------------------------------- | -------------- |
| Programming         | Python, SQL                      | Data generation, transformations, and analysis     | ✅ Implemented |
| Analytical Database | DuckDB                           | Analytical data storage and query processing       | ✅ Implemented |
| Data Transformation | dbt Core                         | Bronze, Silver, and Gold data modeling             | ✅ Implemented |
| Data Quality        | dbt Tests                        | Data validation and financial reconciliation       | ✅ Implemented |
| Semantic Layer      | dbt MetricFlow                   | Centralized business metrics and semantic modeling | 🔄 In Progress |
| AI Integration      | Model Context Protocol (MCP)     | Connect AI agents to trusted business metrics      | 📋 Planned     |
| AI Framework        | LangGraph                        | AI agent orchestration and business investigations | 📋 Planned     |
| LLM                 | Ollama                           | Local language model inference                     | 📋 Planned     |
| Cloud Actions       | Automated testing and deployment | 📋 Planned                                         |
