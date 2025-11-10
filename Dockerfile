# ==========================================
# 1️⃣ Base Image
# ==========================================
FROM python:3.12-slim AS base

# Set working directory
WORKDIR /app

# Install system dependencies (optional, e.g. for psycopg2, Pillow, etc.)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential curl && \
    rm -rf /var/lib/apt/lists/*

# ==========================================
# 2️⃣ Install UV and dependencies
# ==========================================
RUN pip install --no-cache-dir uv

# Copy dependency files first for caching
COPY pyproject.toml uv.lock ./

# Install dependencies (in production mode)
RUN uv sync --frozen --no-dev

# ==========================================
# 3️⃣ Copy source code
# ==========================================
COPY . .

# ==========================================
# 4️⃣ Expose port and define startup command
# ==========================================
EXPOSE 8000

# Run Gunicorn with Uvicorn workers
CMD ["uv", "run", "gunicorn", "main:app", "-k", "uvicorn.workers.UvicornWorker", "--workers", "4", "--bind", "0.0.0.0:8000"]
