# Minimal Alpine Linux Container for Modular Python AI Agents
# No uv — uses standard pip
FROM python:3.12-alpine3.20

# Install system runtime & compilation dependencies for musl
RUN apk add --no-cache \
    curl \
    git \
    ffmpeg \
    build-base \
    libffi-dev \
    openssl-dev \
    ca-certificates

WORKDIR /app

# Environment
ENV PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Copy modular Python agent codebase
COPY alpine_agent_config.py /app/
COPY alpine_custom_tools.py /app/
COPY alpine_crew_runner.py /app/
COPY open_webui_alpine_pipe.py /app/

# Install Python dependencies
RUN pip install --no-cache-dir \
    crewai \
    pydantic \
    requests

# Default entrypoint
CMD ["python3", "alpine_crew_runner.py"]
