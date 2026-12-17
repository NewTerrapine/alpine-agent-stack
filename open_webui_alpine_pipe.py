"""
title: Alpine CrewAI Agent Pipeline
author: Open WebUI Alpine Adapter
version: 1.0.0
license: MIT
description: Modular Open WebUI Pipe Function integrating CrewAI agents running on Alpine Linux.
"""

from pydantic import BaseModel, Field
import os
import sys

# Add working directory to python path for modular imports
sys.path.append(os.path.dirname(os.path.abspath(__file__)))

try:
    from alpine_crew_runner import run_alpine_crew
    from alpine_agent_config import get_config
except ImportError:
    # Graceful fallback if imported standalone inside Open WebUI
    run_alpine_crew = None
    get_config = None


class Pipe:
    """Open WebUI Pipe Plugin Class."""

    class Valves(BaseModel):
        OLLAMA_BASE_URL: str = Field(
            default="http://host.docker.internal:11434",
            description="Ollama server base URL endpoint",
        )
        MODEL_NAME: str = Field(
            default="ollama/llama3",
            description="LLM Model ID for agent execution",
        )
        ENABLE_DETAILED_LOGS: bool = Field(
            default=False, description="Enable detailed logging in pipe execution"
        )

    def __init__(self):
        self.type = "pipe"
        self.id = "alpine_crew_agent"
        self.name = "Alpine CrewAI Agent Stack"
        self.valves = self.Valves()

    def pipe(self, body: dict, __user__: dict = None) -> str:
        """Processes incoming Open WebUI chat messages through the modular CrewAI stack."""
        messages = body.get("messages", [])
        if not messages:
            return "Error: No user message provided."

        user_prompt = messages[-1]["content"]

        # Override environment variables with Open WebUI Valves settings
        os.environ["OLLAMA_BASE_URL"] = self.valves.OLLAMA_BASE_URL
        os.environ["MODEL_NAME"] = self.valves.MODEL_NAME

        try:
            if run_alpine_crew:
                result = run_alpine_crew(user_prompt)
                if hasattr(result, "summary"):
                    return f"### Agent Execution Summary\n**Status**: {result.status}\n\n**Summary**: {result.summary}\n\n**Diagnostics**: `{result.diagnostics}`"
                return str(result)
            else:
                return f"[Alpine Pipe Simulator] Received request: '{user_prompt}'. (CrewAI module pending installation)."
        except Exception as err:
            return f"Pipe Execution Error: {str(err)}"
