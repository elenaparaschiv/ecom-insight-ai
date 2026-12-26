"""
Purpose:
    Provide a Streamlit chat interface for EcomInsight AI.

    Connects user questions to the existing LangGraph agent,
    which retrieves governed business metrics through MCP.

Execution:
    python -m streamlit run app/streamlit_app.py

Features:
    - Conversational chat interface
    - Suggested business questions
    - Session-based message history
    - OpenAI-powered analytical responses
"""

import asyncio
import sys

from pathlib import Path

import streamlit as st


# Ensure repository root is available for imports.
PROJECT_ROOT = Path(__file__).resolve().parent.parent

if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))


from agent.graph import build_agent


# --------------------------------------------------
# Page configuration
# --------------------------------------------------

st.set_page_config(
    page_title="EcomInsight AI",
    page_icon="📊",
    layout="wide",
    initial_sidebar_state="expanded",
)


# --------------------------------------------------
# Helper functions
# --------------------------------------------------

def extract_text(message) -> str:
    """
    Purpose:
        Extract readable text from LangChain message content.
    """

    content = message.content

    if isinstance(content, str):
        return content

    if isinstance(content, list):
        return "\n".join(
            block["text"]
            for block in content
            if isinstance(block, dict)
            and block.get("type") == "text"
        )

    return str(content)


async def ask_agent(question: str) -> str:
    """
    Purpose:
        Send a business question to the LangGraph agent.

    Args:
        question:
            Natural-language business question.

    Returns:
        Agent-generated answer.
    """

    agent = await build_agent()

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

    return extract_text(result["messages"][-1])


# --------------------------------------------------
# Session state
# --------------------------------------------------

if "messages" not in st.session_state:
    st.session_state.messages = []


# --------------------------------------------------
# Sidebar
# --------------------------------------------------

with st.sidebar:

    st.title("📊 EcomInsight AI")

    st.caption("Business Analytics Assistant")

    st.divider()

    st.subheader("Example questions")

    example_questions = [
        "What was total net revenue in September 2026?",
        "Compare net revenue in August and September 2026.",
        "What were completed orders in September 2026?",
    ]

    selected_question = None

    for question in example_questions:
        if st.button(
            question,
            use_container_width=True,
        ):
            selected_question = question

    st.divider()

    if st.button(
        "Clear conversation",
        use_container_width=True,
    ):
        st.session_state.messages = []
        st.rerun()


# --------------------------------------------------
# Main page
# --------------------------------------------------

st.title("EcomInsight AI")

st.markdown(
    "Ask business questions using governed metrics "
    "from dbt MetricFlow."
)

st.caption(
    "Powered by OpenAI, LangGraph, MCP, MetricFlow, and DuckDB."
)

st.divider()


# --------------------------------------------------
# Display conversation
# --------------------------------------------------

for message in st.session_state.messages:

    with st.chat_message(message["role"]):
        st.markdown(message["content"])


# --------------------------------------------------
# Chat input
# --------------------------------------------------

user_question = st.chat_input(
    "Ask a business question..."
)

question = selected_question or user_question


# --------------------------------------------------
# Execute agent
# --------------------------------------------------

if question:

    st.session_state.messages.append(
        {
            "role": "user",
            "content": question,
        }
    )

    with st.chat_message("user"):
        st.markdown(question)

    with st.chat_message("assistant"):

        with st.spinner("Analyzing business metrics..."):

            try:
                answer = asyncio.run(
                    ask_agent(question)
                )

                st.markdown(answer)

                st.session_state.messages.append(
                    {
                        "role": "assistant",
                        "content": answer,
                    }
                )

            except Exception as error:

                st.error(
                    "The analysis could not be completed. "
                    "Please try again."
                )

                # Development-only diagnostics.
                print(
                    f"EcomInsight AI error: {error}",
                    file=sys.stderr,
                )