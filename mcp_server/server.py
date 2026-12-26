"""
Purpose:
    Expose governed MetricFlow business metrics through MCP.

    The MCP server allows AI applications to discover
    and query approved business metrics.

    Implemented tools:
        - list_metrics
        - list_dimensions
        - query_metric

Transport:
    stdio (local MCP communication)
"""

from mcp.server import MCPServer

from mcp_server.metricflow_client import (
    list_metrics as get_metrics,
    list_dimensions as get_dimensions,
    query_metric as execute_metric_query,
)


# Initialize the MCP server.
mcp = MCPServer("ecom-insight-ai")


@mcp.tool()
def list_metrics() -> str:
    """
    Purpose:
        List available MetricFlow business metrics.

    Args:
        None.

    Returns:
        Registered metrics and their available dimensions.
    """
    return get_metrics()


@mcp.tool()
def list_dimensions(metric: str) -> str:
    """
    Purpose:
        List dimensions available for a specific MetricFlow metric.

    Args:
        metric:
            Name of a registered MetricFlow metric.

    Returns:
        Available dimensions for the requested metric.
    """
    return get_dimensions(metric)


@mcp.tool()
def query_metric(
    metric: str,
    group_by: str | None = None,
    start_time: str | None = None,
    end_time: str | None = None,
    limit: int = 100
) -> dict:
    """
    Purpose:
        Execute a validated MetricFlow query through MCP.

    Args:
        metric:
            Registered MetricFlow metric name.

        group_by:
            Optional grouping dimension.
            Example: metric_time__month.

        start_time:
            Optional start date (YYYY-MM-DD).

        end_time:
            Optional end date (YYYY-MM-DD).

        limit:
            Maximum number of rows returned.
            Default: 100. Maximum: 500.

    Returns:
        Structured metric results, including query parameters,
        row count, and data records.
    """
    return execute_metric_query(
        metric=metric,
        group_by=group_by,
        start_time=start_time,
        end_time=end_time,
        limit=limit,
    )


# Start the MCP server only after all tools are registered.
if __name__ == "__main__":
    mcp.run()