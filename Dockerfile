# Use official Python runtime as base image
FROM python:3.11-slim

# Set working directory in container
WORKDIR /app

# Install system dependencies needed for networking tools and whois
RUN apt-get update && apt-get install -y \
    iputils-ping \
    whois \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements file
COPY app/requirements.txt .

# Install Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Copy application files
COPY app/ .

# Set environment variables (these will be overridden by Jenkins or docker run -e)
ENV ABUSEIPDB_API_KEY=""
ENV VIRUSTOTAL_API_KEY=""

# Run the application
CMD ["python", "ip-lookup.py"]
