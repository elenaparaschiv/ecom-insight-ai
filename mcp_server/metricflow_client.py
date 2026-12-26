"""
Purpose:
    Provide a Python interface to the MetricFlow CLI.

    This module executes MetricFlow commands from the
    existing dbt project and returns their output.

    The MCP server will use this module to access
    governed business metrics.
"""

import subprocess
from pathlib import Path


# Repository and dbt project locations.
PROJECT_ROOT = Path(__file__).resolve().parent.parent
DBT_PROJECT_DIR = PROJECT_ROOT / "dbt" / "ecom_transformations"


def list_metrics() -> str:
    """
    Purpose:
        Retrieve registered MetricFlow metrics.

    Args:
        None.

    Returns:
        MetricFlow CLI output listing available metrics.

    Raises:
        RuntimeError if MetricFlow execution fails.
    """

    result = subprocess.run(
        ["mf", "list", "metrics"],
        cwd=DBT_PROJECT_DIR,
        capture_output=True,
        text=True,
        timeout=60,
        check=False,
    )

    if result.returncode != 0:
        raise RuntimeError(
            f"MetricFlow command failed: {result.stderr}"
        )

    return result.stdout


def list_dimensions(metric: str) -> str:
    """
    Purpose:
        Retrieve dimensions available for a specific MetricFlow metric.

    Args:
        metric: Registered MetricFlow metric name.

    Returns:
        MetricFlow CLI output containing the supported dimensions.

    Raises:
        ValueError if the metric name is empty.
        RuntimeError if MetricFlow execution fails.
    """

    if not metric or not metric.strip():
        raise ValueError("A metric name is required.")

    result = subprocess.run(
        ["mf", "list", "dimensions", "--metrics", metric],
        cwd=DBT_PROJECT_DIR,
        capture_output=True,
        text=True,
        timeout=60,
        check=False,
    )

    if result.returncode != 0:
        raise RuntimeError(
            f"MetricFlow dimension discovery failed: "
            f"{result.stderr or result.stdout}"
        )

    return result.stdout

def query_metric(metric: str, group_by: str | None = None) -> str:
    """
    Purpose:
        Execute a governed MetricFlow metric query.

        Supports querying a single registered metric,
        optionally grouped by one supported dimension.

    Args:
        metric:
            Name of the MetricFlow metric to query.

        group_by:
            Optional dimension used to group the results.
            Example: metric_time__month.

    Returns:
        MetricFlow CLI query results as text.

    Raises:
        ValueError:
            If the metric name is empty.

        RuntimeError:
            If MetricFlow execution fails.

    Grain:
        One row per requested grouping value.
        One aggregated row when no grouping is provided.
    """

    if not metric or not metric.strip():
        raise ValueError("A metric name is required.")

    command = ["mf", "query", "--metrics", metric]

    if group_by:
        command.extend(["--group-by", group_by])

    result = subprocess.run(
        command,
        cwd=DBT_PROJECT_DIR,
        capture_output=True,
        text=True,
        timeout=120,
        check=False,
    )

    if result.returncode != 0:
        raise RuntimeError(
            f"MetricFlow query failed: "
            f"{result.stderr or result.stdout}"
        )

    return result.stdout