# Minimal Alpine Linux Container for Modular Python AI Agents
FROM python:3.12-alpine3.20 AS runner

# Install system runtime & compilation dependencies for musl libc compatibility
RUN apk add --no-cache \
    curl \
    git \
    ffmpeg \
    build-base \
    libffi-dev \
    openssl-dev

# Copy uv standalone binary from official multi-stage image
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

WORKDIR /app

# Set environment variables for Alpine optimization
ENV PYTHONUNBUFFERED=1 \
    UV_LINK_MODE=copy \
    PATH="/root/.local/bin:$PATH"

# Copy modular Python agent codebase
COPY alpine_agent_config.py /app/
COPY alpine_custom_tools.py /app/
COPY alpine_crew_runner.py /app/
COPY open_webui_alpine_pipe.py /app/

# Pre-install dependencies using uv
RUN uv pip install --system crewai pydantic requests

# Default entrypoint
CMD ["python3", "alpine_crew_runner.py"]
