# Alpine Agent Stack

Modular **CrewAI** multi-agent workflows and **Open WebUI** on **Alpine Linux**.

**No `uv`** — uses standard Alpine packages + Python virtualenv / pip only.  
Works on **x86_64**, **aarch64**, and **i686**.

---

## 🏗️ Architecture & Features

- **Alpine Linux Native**: Minimal footprint with `apk` and `musl`.
- **No uv**: Avoids binary compatibility issues (especially on i686 and older CPUs).
- **Task-Level Tool Scoping**: Prevents stochastic agent loops and reduces token use.
- **Structured Pydantic Schemas**: Typed inputs/outputs for reliable agent execution.
- **Open WebUI Integration**: Custom Pipe plugin to expose CrewAI workflows inside Open WebUI.

---

## 📁 Repository Structure

```
.
├── README.md                  # This file
├── setup-alpine-stack.sh      # Host setup (apk + venv + pip)
├── Dockerfile                 # Alpine container (python:3.12-alpine + pip)
├── docker-compose.yml         # Open WebUI + Agent Runner
├── alpine_agent_config.py     # Pydantic configuration
├── alpine_custom_tools.py     # Custom CrewAI tools
├── alpine_crew_runner.py      # Main CrewAI pipeline
├── open_webui_alpine_pipe.py  # Open WebUI Pipe plugin
└── diagnose-uv.sh             # Legacy diagnostic (no longer needed)
```

---

## 🚀 Quick Start

### 1. Host Installation (Alpine Linux)

```bash
chmod +x setup-alpine-stack.sh
./setup-alpine-stack.sh
```

This will:
- Install system packages via `apk`
- Create a Python virtual environment at `~/.alpine-agent-venv`
- Install `crewai`, `pydantic`, `requests` (and optionally Open WebUI)

Activate and run:

```bash
source ~/.alpine-agent-venv/bin/activate
python3 alpine_crew_runner.py
```

### 2. Containerized Deployment

```bash
docker compose up -d --build
```

Access Open WebUI at `http://localhost:3000`.

---

## 🔌 Connecting to Open WebUI

1. Open Open WebUI at `http://localhost:3000`.
2. Go to **Admin Settings → Functions**.
3. Create a new **Pipe Function** and paste the contents of `open_webui_alpine_pipe.py`.
4. Enable it and select the model in the chat dropdown.

---

## 🛡️ Notes

- Designed for low-resource and embedded Alpine environments.
- The previous `uv`-based approach was removed because of “Illegal instruction” errors on certain architectures (especially i686).
- If you previously installed a broken `uv` binary, you can remove it with:
  ```bash
  rm -f ~/.local/bin/uv ~/.local/bin/uvx
  ```
