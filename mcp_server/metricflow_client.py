"""
Purpose:
    Provide a Python interface to the MetricFlow CLI.

    Executes MetricFlow commands from the existing dbt project
    and returns governed business metrics through MCP.

    Functions:
        - list_metrics
        - list_dimensions
        - validate_metric_query
        - query_metric
"""

import csv
import subprocess
import tempfile

from datetime import date
from decimal import Decimal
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
        metric:
            Registered MetricFlow metric name.

    Returns:
        MetricFlow CLI output containing supported dimensions.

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


def validate_metric_query(
    metric: str,
    group_by: str | None = None
) -> None:
    """
    Purpose:
        Validate a MetricFlow metric and grouping dimension
        against registered semantic-layer definitions.

        Restrict time grouping to supported granularities.

    Args:
        metric:
            Registered MetricFlow metric name.

        group_by:
            Optional grouping dimension.
            Example: metric_time__month.

    Returns:
        None when validation succeeds.

    Raises:
        ValueError:
            Invalid metric, dimension, or time granularity.

        RuntimeError:
            MetricFlow discovery failure.
    """

    if not metric or not metric.strip():
        raise ValueError("A metric name is required.")

    # Retrieve registered metrics from MetricFlow.
    metrics_output = list_metrics()

    available_metrics = {
        line.split(":", 1)[0].strip().removeprefix("• ").strip()
        for line in metrics_output.splitlines()
        if line.strip().startswith("• ")
    }

    if metric not in available_metrics:
        raise ValueError(
            f"Unknown MetricFlow metric: '{metric}'."
        )

    # Validate grouping only when requested.
    if group_by:

        dimensions_output = list_dimensions(metric)

        available_dimensions = {
            line.strip().removeprefix("• ").strip()
            for line in dimensions_output.splitlines()
            if line.strip().startswith("• ")
        }

        # Validate supported time granularities.
        supported_granularities = {
            "day",
            "week",
            "month",
            "quarter",
            "year",
        }

        base_dimension = group_by

        if group_by.startswith("metric_time__"):
            granularity = group_by.removeprefix("metric_time__")

            if granularity not in supported_granularities:
                raise ValueError(
                    f"Unsupported time granularity: '{granularity}'."
                )

            base_dimension = "metric_time"

        # Verify the dimension belongs to the metric.
        if (
            group_by not in available_dimensions
            and base_dimension not in available_dimensions
        ):
            raise ValueError(
                f"Dimension '{group_by}' is not available "
                f"for metric '{metric}'."
            )


def query_metric(
    metric: str,
    group_by: str | None = None,
    start_time: str | None = None,
    end_time: str | None = None,
    limit: int = 100
) -> dict:
    """
    Purpose:
        Execute a validated MetricFlow query and return
        structured, JSON-compatible results.

        MetricFlow exports results to a temporary CSV.
        Python converts the CSV into structured records.

    Args:
        metric:
            Registered MetricFlow metric name.

        group_by:
            Optional grouping dimension.
            Example: metric_time__month.

        start_time:
            Optional reporting start date (YYYY-MM-DD).

        end_time:
            Optional reporting end date (YYYY-MM-DD).

        limit:
            Maximum number of result rows.
            Default: 100.
            Allowed range: 1-500.

    Returns:
        Dictionary containing:
            - metric
            - group_by
            - start_time
            - end_time
            - limit
            - row_count
            - data

    Raises:
        ValueError:
            Invalid metric, dimension, date, or row limit.

        RuntimeError:
            MetricFlow query failure.

    Grain:
        One row per grouping value.
        One aggregated row when no grouping is provided.
    """

    # Validate metric and grouping dimension.
    validate_metric_query(metric, group_by)

    # Validate optional ISO dates.
    if start_time:
        date.fromisoformat(start_time)

    if end_time:
        date.fromisoformat(end_time)

    if start_time and end_time:
        if date.fromisoformat(start_time) > date.fromisoformat(end_time):
            raise ValueError("start_time cannot be after end_time.")

    # Validate query row limit.
    if isinstance(limit, bool) or not isinstance(limit, int):
        raise ValueError("limit must be an integer.")

    if not 1 <= limit <= 500:
        raise ValueError("limit must be between 1 and 500.")

    # Execute MetricFlow after validation succeeds.
    with tempfile.TemporaryDirectory() as temp_dir:

        csv_path = Path(temp_dir) / "metricflow_results.csv"

        command = [
            "mf",
            "query",
            "--metrics",
            metric,
            "--csv",
            str(csv_path),
            "--quiet",
        ]

        if group_by:
            command.extend(["--group-by", group_by])

        if start_time:
            command.extend(["--start-time", start_time])

        if end_time:
            command.extend(["--end-time", end_time])

        # Apply the validated row limit.
        command.extend(["--limit", str(limit)])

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

        if not csv_path.exists():
            raise RuntimeError(
                "MetricFlow completed but did not produce a CSV file."
            )

        with csv_path.open(
            "r",
            encoding="utf-8-sig",
            newline=""
        ) as file:
            reader = csv.DictReader(file)
            rows = list(reader)

    # Convert numeric metric values into JSON-compatible numbers.
    for row in rows:
        value = row.get(metric)

        if value is not None and value != "":
            row[metric] = float(Decimal(value))

    return {
        "metric": metric,
        "group_by": group_by,
        "start_time": start_time,
        "end_time": end_time,
        "limit": limit,
        "row_count": len(rows),
        "data": rows,
    }