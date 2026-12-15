FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    git \
    ca-certificates \
    sqlite3 \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash || true
ENV PATH="/root/.local/bin:${PATH}"

WORKDIR /app

COPY AGENTS.md /app/AGENTS.md
COPY agent/ /app/agent/
COPY skills/ /app/skills/
COPY lab/appsec/ /app/lab/appsec/

CMD ["/bin/bash"]
