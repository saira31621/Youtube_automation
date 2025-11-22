# Dockerfile for MoneyPrinter V2

# Use Python 3.11 which has better compatibility with TTS
FROM python:3.11-slim

# Set the working directory in the container
WORKDIR /app

# Install system dependencies required by packages
RUN apt-get update && apt-get install -y \
    gcc \
    g++ \
    curl \
    ffmpeg \
    libsm6 \
    libxext6 \
    libxrender-dev \
    imagemagick \
    libmagick++-dev \
    && rm -rf /var/lib/apt/lists/*

# Copy the requirements file into the container
COPY requirements.txt .

# Improve pip reliability and install dependencies
ENV PIP_NO_CACHE_DIR=1 \
    PIP_DEFAULT_TIMEOUT=600 \
    PIP_RETRIES=5 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

RUN pip install --upgrade pip setuptools wheel && \
    curl -L --retry ${PIP_RETRIES} --retry-all-errors --retry-delay 5 --continue-at - \
        -o /tmp/torch-2.2.1+cpu.whl \
        https://download.pytorch.org/whl/cpu/torch-2.2.1%2Bcpu-cp311-cp311-linux_x86_64.whl && \
    pip install --no-deps /tmp/torch-2.2.1+cpu.whl && \
    pip install --progress-bar off --retries ${PIP_RETRIES} -r requirements.txt

# Copy the entire project into the container
COPY . .

# Command to run the application
CMD ["python", "src/main.py"]
