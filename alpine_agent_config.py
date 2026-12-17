"""
Modular Configuration Module for Alpine Linux AI Agent Stack.
Provides structured settings and LLM connection management.
"""

import os
from pydantic import BaseModel, Field


class AgentStackConfig(BaseModel):
    """Configuration schema for Alpine agent stack."""

    ollama_base_url: str = Field(
        default_factory=lambda: os.getenv(
            "OLLAMA_BASE_URL", "http://host.docker.internal:11434"
        ),
        description="Base URL for local or remote Ollama LLM endpoint",
    )
    model_name: str = Field(
        default_factory=lambda: os.getenv("MODEL_NAME", "ollama/llama3"),
        description="Target LLM model identifier",
    )
    temperature: float = Field(
        default=0.2, description="Sampling temperature for deterministic tasks"
    )
    verbose_logging: bool = Field(
        default_factory=lambda: os.getenv("VERBOSE_LOGGING", "false").lower()
        == "true",
        description="Enable verbose execution logging",
    )


def get_config() -> AgentStackConfig:
    """Returns validated application configuration instance."""
    return AgentStackConfig()
