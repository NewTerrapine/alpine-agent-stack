"""
Modular CrewAI Multi-Agent Execution Script optimized for Alpine Linux.
Uses Task-Level Tool Scoping and Process.sequential for deterministic low-latency execution.
"""

from pydantic import BaseModel, Field
from crewai import Agent, Task, Crew, Process, LLM
from alpine_agent_config import get_config
from alpine_custom_tools import SystemDiagnosticTool, simple_calculator


class AgentTaskOutput(BaseModel):
    """Structured Output Schema for Agent Workflow."""

    summary: str = Field(description="Executive summary of task execution")
    diagnostics: str = Field(
        description="System diagnostic output from custom tool"
    )
    status: str = Field(description="Execution status (SUCCESS / FAILURE)")


def run_alpine_crew(user_prompt: str) -> AgentTaskOutput:
    """Initializes and runs the CrewAI multi-agent pipeline."""
    config = get_config()

    # Configure Ollama / OpenAI LLM connection
    llm = LLM(model=config.model_name, base_url=config.ollama_base_url)

    # Agent 1: System Analyst
    analyst_agent = Agent(
        role="System Diagnostic Analyst",
        goal="Run system diagnostics and analyze environment stability.",
        backstory="An expert Linux systems engineer specialized in Alpine Linux deployments.",
        verbose=config.verbose_logging,
        llm=llm,
    )

    # Agent 2: Synthesis Writer
    writer_agent = Agent(
        role="Technical Report Writer",
        goal="Synthesize diagnostic results into structured actionable reports.",
        backstory="A technical documentation specialist focused on concise executive summaries.",
        verbose=config.verbose_logging,
        llm=llm,
    )

    # Task 1: Scoped specifically to Diagnostic Tool (Task-Level Tool Scoping)
    diagnostic_task = Task(
        description=f"Run host system diagnostic and calculate capacity metrics for query: '{user_prompt}'.",
        expected_output="Raw diagnostic output and calculation results.",
        tools=[SystemDiagnosticTool(), simple_calculator],  # Task-level scoping
        agent=analyst_agent,
    )

    # Task 2: Structured Pydantic Output Generation
    report_task = Task(
        description="Format the diagnostic findings into a clean JSON structure.",
        expected_output="JSON object containing summary, diagnostics, and status.",
        output_pydantic=AgentTaskOutput,
        agent=writer_agent,
    )

    # Process.sequential prevents manager delegation loops & token waste
    crew = Crew(
        agents=[analyst_agent, writer_agent],
        tasks=[diagnostic_task, report_task],
        process=Process.sequential,
        verbose=config.verbose_logging,
    )

    result = crew.kickoff()
    return result.pydantic if hasattr(result, "pydantic") else str(result)


if __name__ == "__main__":
    print("Testing Alpine CrewAI Runner...")
    output = run_alpine_crew(
        user_prompt="Check Alpine memory and system health"
    )
    print("Output Result:", output)
