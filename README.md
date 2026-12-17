# Alpine Agent Stack

Modular **CrewAI** multi-agent workflows and **Open WebUI** on **Alpine Linux** using **`uv`**.

---

## 🏗️ Architecture & Features

- **Alpine Linux Native**: Designed for minimal footprint (`apk` package management, `musl` C-runtime compatibility, and POSIX `/bin/sh` shell execution).
- **Blazing Fast Package Management (`uv`)**: Uses `uv` and `uv tool` for zero-overhead, isolated Python environment management without system bloat.
- **Task-Level Tool Scoping**: Prevents stochastic agent loops and cuts token consumption by scoping custom tools strictly at the task level.
- **Structured Pydantic Schemas**: Standardized typed inputs and outputs for reliable agent execution and JSON output parsing.
- **Open WebUI Integration**: Includes a custom Pipe plugin to expose CrewAI workflows directly inside your Open WebUI chat interface.

---

## 📁 Repository Structure

```
.
├── README.md                  # Project documentation
├── setup-alpine-stack.sh      # POSIX shell script to provision uv & global tools on Alpine
├── Dockerfile                 # Multi-stage Alpine container build (python:3.12-alpine3.20 + uv)
├── docker-compose.yml         # Container orchestration (Open WebUI :slim + Alpine Agent Runner)
├── alpine_agent_config.py     # Centralized Pydantic configuration model
├── alpine_custom_tools.py     # BaseTool implementation with typed args_schema
├── alpine_crew_runner.py      # Core CrewAI execution pipeline (Process.sequential)
└── open_webui_alpine_pipe.py  # Native Open WebUI Pipe plugin
```

---

## 🚀 Quick Start

### 1. Direct Host Installation (Alpine Linux)

Run the automated host setup script to install dependencies, set up `uv`, and provision global CLI tools:

```bash
chmod +x setup-alpine-stack.sh
./setup-alpine-stack.sh
```

To run the standalone agent pipeline:
```bash
python3 alpine_crew_runner.py
```

### 2. Containerized Deployment (Docker Compose)

Deploy Open WebUI (`:slim` tag) and the Alpine agent runner in containerized isolation:

```bash
docker compose up -d
```

Access Open WebUI at `http://localhost:3000`.

---

## 🔌 Connecting to Open WebUI

1. Open Open WebUI at `http://localhost:3000`.
2. Navigate to **Admin Settings > Functions**.
3. Create a new **Pipe Function** and copy the contents of `open_webui_alpine_pipe.py`.
4. Enable the function and select the model from your chat dropdown menu.

---

## 🛡️ License & Maintenance

Designed for cost-effective, memory-optimized AI orchestration on Alpine Linux and embedded environments.
