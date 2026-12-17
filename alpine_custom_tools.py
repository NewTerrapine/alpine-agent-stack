"""
Modular Custom Tools Library for CrewAI on Alpine Linux.
Demonstrates typed input schemas using Pydantic.
"""

from crewai.tools import BaseTool, tool
from pydantic import BaseModel, Field
import platform
import os


class SystemDiagnosticInput(BaseModel):
    """Input schema for system diagnostic tool."""

    check_memory: bool = Field(
        default=True, description="Whether to check system memory info"
    )


class SystemDiagnosticTool(BaseTool):
    """Custom CrewAI tool for querying Alpine host system diagnostics."""

    name: str = "Alpine System Diagnostic Tool"
    description: str = (
        "Queries Alpine host system specifications, OS architecture, and memory status."
    )
    args_schema: type[BaseModel] = SystemDiagnosticInput

    def _run(self, check_memory: bool = True) -> str:
        os_info = f"OS: {platform.system()} {platform.release()} ({platform.machine()})"
        py_ver = f"Python: {platform.python_version()}"

        mem_info = "Memory info unavailable"
        if check_memory and os.path.exists("/proc/meminfo"):
            try:
                with open("/proc/meminfo", "r") as f:
                    lines = [line.strip() for line in f.readlines()[:3]]
                mem_info = " | ".join(lines)
            except Exception as e:
                mem_info = f"Mem error: {e}"

        return f"{os_info} | {py_ver} | Details: {mem_info}"


@tool("Calculator Tool")
def simple_calculator(expression: str) -> str:
    """Evaluates a safe mathematical expression and returns the numerical result.

    Args:
        expression: A string mathematical expression e.g. '25 * 4 + 10'.
    """
    try:
        # Restricted evaluation for safe arithmetic
        allowed_chars = set("0123456789+-*/(). ")
        if not set(expression).issubset(allowed_chars):
            return "Error: Invalid characters in expression."
        result = eval(expression, {"__builtins__": None}, {})
        return f"Result: {result}"
    except Exception as err:
        return f"Calculation Error: {err}"
