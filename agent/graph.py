"""
Purpose:
    Create the EcomInsight AI agent using LangGraph.

    The agent connects an OpenAI LLM to the existing
    MetricFlow MCP tools.

    The LLM interprets business questions, selects
    appropriate tools, and explains retrieved results.

Execution:
    python -m agent.graph
"""

import asyncio
import os
from unittest import result

from dotenv import load_dotenv
from langchain_openai import ChatOpenAI
from langchain.agents import create_agent

from agent.mcp_client import get_mcp_tools
from agent.prompts import SYSTEM_PROMPT


async def build_agent():
    """
    Purpose:
        Initialize the OpenAI LLM and create a LangGraph agent
        with access to the MetricFlow MCP tools.

    Args:
        None.

    Returns:
        Configured LangGraph agent.
    """

    # Load environment variables from .env.
    load_dotenv()

    if not os.getenv("OPENAI_API_KEY"):
        raise RuntimeError(
            "OPENAI_API_KEY is missing from the environment."
        )

    # Initialize the OpenAI model.
    llm = ChatOpenAI(
        model="gpt-6-luna"
    )

    # Discover available MCP tools.
    tools = await get_mcp_tools()

    # Create the LangGraph agent.
    agent = create_agent(
        model=llm,
        tools=tools,
        system_prompt=SYSTEM_PROMPT,
    )

    return agent


async def main():
    """
    Purpose:
        Test the AI agent with a real business question.

    Args:
        None.

    Returns:
        None.
    """

    # Initialize the agent.
    agent = await build_agent()

    # Business question for the first end-to-end test.
    question = (
        "What was total net revenue in September 2026? "
        "Use MetricFlow to retrieve the actual value."
    )

    print(f"\nQuestion: {question}\n")

    # Execute the agent.
    result = await agent.ainvoke(
        {
            "messages": [
                ("user", question)
            ]
        },
        config={
            "recursion_limit": 10
        },
    )

    # Display the final response.
    print("Agent response:\n")
    final_message = result["messages"][-1]
    
    if isinstance(final_message.content, str):
        print(final_message.content)
    else:
        for block in final_message.content:
            if isinstance(block, dict) and block.get("type") == "text":
                print(block["text"])


if __name__ == "__main__":
    asyncio.run(main())