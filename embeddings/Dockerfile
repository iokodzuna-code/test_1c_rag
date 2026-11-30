FROM pytorch/pytorch:2.7.0-cuda12.8-cudnn9-runtime
WORKDIR /app
# Install system dependencies
RUN apt-get update && apt-get install -y \
    curl \
    gcc \
    g++ \
    && rm -rf /var/lib/apt/lists/*
# Copy requirements first for better caching
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip
# Note: torch is already included in the base image with CUDA support
RUN pip install --no-cache-dir -r requirements.txt
RUN pip check || true
# Copy configuration and application code
COPY config.json .
COPY embedding_service.py .
# Expose port
EXPOSE 5000
# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:5000/health || exit 1
# Run the application
CMD ["python", "embedding_service.py"]