# AI Agent Lifecycle

[Back to README](../README.md) · [Solution Architecture](architecture.md)

## Overview

EcomInsight AI integrates an OpenAI-powered LangGraph agent with a
governed dbt MetricFlow semantic layer through Model Context Protocol (MCP).

The agent interprets natural-language business questions, selects
available MCP tools, retrieves validated business metrics, and generates
evidence-based responses.

The initial end-to-end integration has been successfully tested locally.

## Request-to-Answer Lifecycle

```mermaid
sequenceDiagram
    actor User
    participant Agent as LangGraph Agent
    participant LLM as OpenAI LLM
    participant MCP as MCP Server
    participant MF as dbt MetricFlow
    participant DB as DuckDB

    User->>Agent: Ask business question
    Agent->>LLM: Interpret question and available tools
    LLM-->>Agent: Select MCP tool
    Agent->>MCP: Execute tool request
    MCP->>MF: Validate and execute metric query
    MF->>DB: Execute generated SQL
    DB-->>MF: Aggregated results
    MF-->>MCP: Metric results
    MCP-->>Agent: Structured JSON response
    Agent->>LLM: Interpret retrieved data
    LLM-->>Agent: Generate business explanation
    Agent-->>User: Evidence-based answer
```
