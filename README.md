# EcomInsight AI

### From Business Problems to AI-Powered Insights

EcomInsight AI is an end-to-end **Data Engineering and AI analytics project** designed to investigate business performance across five European e-commerce markets.

## The Business Problem

E-commerce businesses generate large volumes of data through purchases, payments, returns, and marketing activities.

During a performance investigation, analysts identified a **35.7% revenue decline in September 2026**.

Identifying the drivers behind these changes requires analysts to combine multiple datasets, validate financial metrics, and investigate business performance across different dimensions.

**EcomInsight AI aims to automate these investigations using AI agents, enabling faster, data-driven business decisions.**

## Application Preview

EcomInsight AI provides a conversational interface for exploring
business performance using governed metrics from dbt MetricFlow.

The local prototype demonstrates natural-language metric queries
and period comparisons through an OpenAI-powered LangGraph agent.

![EcomInsight AI Streamlit Interface](documentation/images/streamlit-app_preview.png)

_Local prototype. Multi-step business investigations and
advanced analytical capabilities are under development._

## Explore the Project

| Section                                                      | Description                                                                 |
| ------------------------------------------------------------ | --------------------------------------------------------------------------- |
| [Business Problem](documentation/business-problem.md)        | September revenue decline, investigation, and key findings.                 |
| [Solution Architecture](documentation/architecture.md)       | Medallion architecture, dbt, DuckDB, MetricFlow, and AI integration.        |
| [Design Decisions](documentation/design-decisions.md)        | Technology choices, data modeling, trade-offs, and scalability.             |
| [AI Agent](documentation/agent-lifecycle.md)                 | LLM integration, MCP tool execution, and AI-driven business investigations. |
| [Challenges & Key Learnings](documentation/key-learnings.md) | Engineering challenges, solutions, and architectural learnings.             |

## Tech Stack

| Component           | Technology                   | Purpose                                            | Status                    |
| ------------------- | ---------------------------- | -------------------------------------------------- | ------------------------- | --- |
| Programming         | Python, SQL                  | Data generation, transformations, and analysis     | ✅ Implemented            |
| Analytical Database | DuckDB                       | Analytical data storage and query processing       | ✅ Implemented            |
| Data Transformation | dbt Core                     | Bronze, Silver, and Gold data modeling             | ✅ Implemented            |
| Data Quality        | dbt Tests                    | Data validation and financial reconciliation       | ✅ Implemented            |
| Semantic Layer      | dbt MetricFlow               | Governed business metrics and semantic modeling    | ✅ Implemented            |
| AI Integration      | Model Context Protocol (MCP) | Connect AI agents to governed business metrics     | ✅ Implemented            |
| AI Framework        | LangGraph, LangChain         | Agent orchestration and tool execution             | ✅ Initial implementation |
| LLM                 | OpenAI API                   | Natural-language interpretation and tool selection | ✅ Integrated             |
| User Interface      | Streamlit                    | Conversational business analytics interface        | ✅ Initial implementation |     |
| Cloud Deployment    | AWS                          | Hosting, automation, and monitoring                | 📋 Planned                |
