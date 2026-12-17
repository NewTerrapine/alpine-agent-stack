# Alpine Agent Stack

Modular **CrewAI** multi-agent workflows and **Open WebUI** on **Alpine Linux** using **`uv`**.

Supports **x86_64**, **aarch64**, and **i686**.

---

## 🏗️ Architecture & Features

- **Alpine Linux Native**: Designed for minimal footprint (`apk` package management, `musl` C-runtime compatibility, and POSIX `/bin/sh` shell execution).
- **Architecture-aware**: Host setup script detects `x86_64` / `aarch64` / `i686` and installs the correct official musl binary of `uv`.
- **Blazing Fast Package Management (`uv`)**: Uses `uv` and `uv tool` for zero-overhead, isolated Python environment management without system bloat.
- **Task-Level Tool Scoping**: Prevents stochastic agent loops and cuts token consumption by scoping custom tools strictly at the task level.
- **Structured Pydantic Schemas**: Standardized typed inputs and outputs for reliable agent execution and JSON output parsing.
- **Open WebUI Integration**: Includes a custom Pipe plugin to expose CrewAI workflows directly inside your Open WebUI chat interface.

---

## 📁 Repository Structure

```
.
├── README.md                  # Project documentation
├── setup-alpine-stack.sh      # Architecture-aware POSIX setup (x86_64 + aarch64 + i686)
├── Dockerfile                 # Alpine container build (python:3.12-alpine + official uv)
├── docker-compose.yml         # Open WebUI :slim + Alpine Agent Runner
├── alpine_agent_config.py     # Centralized Pydantic configuration model
├── alpine_custom_tools.py     # BaseTool implementation with typed args_schema
├── alpine_crew_runner.py      # Core CrewAI execution pipeline (Process.sequential)
└── open_webui_alpine_pipe.py  # Native Open WebUI Pipe plugin
```

---

## 🚀 Quick Start

### 1. Direct Host Installation (Alpine Linux)

```bash
chmod +x setup-alpine-stack.sh
./setup-alpine-stack.sh
```

The script automatically detects your architecture and downloads the matching musl binary of `uv`.

To run the standalone agent pipeline:

```bash
python3 alpine_crew_runner.py
```

### 2. Containerized Deployment (Docker Compose)

```bash
docker compose up -d --build
```

Access Open WebUI at `http://localhost:3000`.

Works on both amd64 and arm64 hosts (Docker multi-arch images). Note that 32-bit (i686) hosts are best used with the host install path.

---

## 🔌 Connecting to Open WebUI

1. Open Open WebUI at `http://localhost:3000`.
2. Navigate to **Admin Settings > Functions**.
3. Create a new **Pipe Function** and copy the contents of `open_webui_alpine_pipe.py`.
4. Enable the function and select the model from your chat dropdown menu.

---

## 🛡️ Notes & Troubleshooting

- **"Illegal instruction" on `uv --version`**: Usually means the wrong architecture binary was installed. Re-run the updated `setup-alpine-stack.sh` (it now forces the correct musl binary for x86_64 / aarch64 / i686).
- The Dockerfile uses the official multi-arch `ghcr.io/astral-sh/uv` image, so container builds are architecture-safe on 64-bit hosts.
- Designed for cost-effective, memory-optimized AI orchestration on Alpine Linux and embedded environments.
