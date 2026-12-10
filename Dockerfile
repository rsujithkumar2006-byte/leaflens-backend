FROM python:3.11-slim

WORKDIR /app

RUN apt-get update && apt-get install -y --no-install-recommends \
    libglib2.0-0 libsm6 libxext6 libxrender-dev && \
    rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app /app/app
COPY models /app/models

ENV LEAFLENS_MODEL_DIR=/app/models
ENV LEAFLENS_BINARY_MODEL_PATH=/app/models/v3_binary_20261209.pth
ENV LEAFLENS_BINARY_MODE=true
ENV LEAFLENS_ENERGY_OOD_THRESHOLD=-0.70
ENV LEAFLENS_MAX_CANOPY_COMPONENTS=35
ENV LEAFLENS_SERVE_FRONTEND=false

EXPOSE 10000

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "10000"]
