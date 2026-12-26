"""
Purpose:
    Connect the AI agent to the existing EcomInsight AI MCP server.

    The MCP server exposes governed MetricFlow tools.

    This module uses the LangChain MCP adapter to discover
    tools that will later be available to the LangGraph agent.
"""

import asyncio
import sys

from pathlib import Path

from langchain_mcp_adapters.client import MultiServerMCPClient


# Repository root.
PROJECT_ROOT = Path(__file__).resolve().parent.parent


async def get_mcp_tools():
    """
    Purpose:
        Start the local MCP server and discover its tools.

    Args:
        None.

    Returns:
        List of LangChain-compatible MCP tools.

    Raises:
        Exception if the MCP connection or discovery fails.
    """

    client = MultiServerMCPClient(
        {
            "metricflow": {
                "transport": "stdio",
                "command": sys.executable,
                "args": [
                    "-m",
                    "mcp_server.server",
                ],
                "cwd": str(PROJECT_ROOT),
            }
        }
    )

    tools = await client.get_tools()

    return tools


async def main():
    """
    Purpose:
        Test MCP tool discovery independently of the LLM.
    """

    tools = await get_mcp_tools()

    print("Discovered MCP tools:")

    for tool in tools:
        print(f"- {tool.name}")


if __name__ == "__main__":
    asyncio.run(main())