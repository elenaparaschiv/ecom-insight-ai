# AI agent lifecycle (planned design)

[Back to README](../README.md) · [Architecture](architecture.md)

## Request-to-answer lifecycle

```mermaid
sequenceDiagram
  actor User
  participant Agent as AI agent
  participant MCP as MCP server
  participant MF as MetricFlow
  participant DB as Supported query engine
  User->>Agent: Why did sales decline in September?
  Agent->>MCP: list_metrics / search_metrics
  MCP-->>Agent: Approved metric definitions
  Agent->>MCP: list_dimensions(metric)
  MCP-->>Agent: Allowed breakdowns
  Agent->>MCP: query_metric(metric, period, dimensions)
  MCP->>MF: Validated semantic query
  MF->>DB: Generated SQL
  DB-->>MF: Aggregated results
  MF-->>MCP: Metric results
  MCP-->>Agent: Structured values + definitions
  Agent-->>User: Evidence, caveats and next investigations
```

This is a **target sequence, not a verified running implementation**. DuckDB is the current local engine, but the MetricFlow query backend must be proven compatible or changed to a supported platform.

## Proposed MCP tool contract

- `list_metrics()`: return metric names, descriptions and business definitions.
- `search_metrics(query)`: rank candidates by exact names, aliases and semantic similarity; clarify ambiguous terms such as “earnings.”
- `list_dimensions(metric)`: expose only compatible dimensions and time grains.
- `query_metric(metric, dimensions, filters, time_range)`: validate against an allowlist, execute via semantic engine and return provenance.

## Safety and evaluation

The server should enforce read-only access, query limits, audit logging, access controls and metric allowlists. The agent must distinguish a statistical decomposition from causal proof. Evaluate against known answers and measure latency and analyst effort before claiming time savings. Automated business changes would require explicit approvals.

References: [MCP specification](https://modelcontextprotocol.io/) · [MetricFlow](https://docs.getdbt.com/docs/build/about-metricflow).

_Visual in this file was generated with Microsoft Copilot._
