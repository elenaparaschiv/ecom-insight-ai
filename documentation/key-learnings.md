# Engineering challenges and key learnings

[Back to README](../README.md)

These are reflections on the implemented data foundation and the architectural questions now being explored. Planned capabilities are not presented as completed work.

## 1. Join grain controls financial correctness

**Challenge:** orders, order items and returns have different cardinalities. **Decision:** document grains and aggregate at the appropriate level before joins. **Learning:** correct business measures depend as much on data contracts and join design as on arithmetic.

## 2. Layer boundaries improve maintainability

**Challenge:** mixing raw cleanup with business calculations makes errors difficult to trace. **Decision:** separate Bronze, Silver staging/intermediate and Gold. **Learning:** modular transformations make tests, ownership and reprocessing clearer, at the cost of more models.

## 3. Reconciliation is a system property

**Challenge:** a valid SQL query can still produce an invalid KPI. **Decision:** test uniqueness, nulls, relationships and financial totals across layers. **Learning:** data quality must validate business meaning, not just schema syntax.

## 4. Database choice follows workload

**Challenge:** cloud warehouses offer scale, but local experimentation needs low setup overhead. **Decision:** start with DuckDB. **Learning:** latency, cost, concurrency and operational complexity must be measured for the target workload rather than inferred from product reputation.

## 5. Semantic and agent boundaries enable scaling

**Challenge:** an AI assistant can misinterpret metric names or invent formulas. **Planned decision:** use MetricFlow as the metric authority and MCP as a constrained tool boundary. **Learning being tested:** separation of semantic logic from agent reasoning should allow each component to evolve independently, provided execution compatibility and observability are proven.

## Future learning goals

Validate MetricFlow against a supported engine; benchmark query latency; test ambiguous business questions; measure manual versus agent-assisted analysis time; design secure AWS deployment and operational monitoring.
