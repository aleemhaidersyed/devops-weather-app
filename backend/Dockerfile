# ===================================================
# Stage 1: Build stage (The Builder)
# ===================================================
FROM python:3.11-alpine AS builder

# Set directory where we will compile our dependencies
WORKDIR /build

# Copy requirements.txt first to leverage Docker build layer caching
COPY requirements.txt .

# Install dependencies to a local directory named /install
RUN pip install --no-cache-dir --prefix=/install -r requirements.txt


# ===================================================
# Stage 2: Runtime stage (The final small secure container)
# ===================================================
FROM python:3.11-alpine

# Set working directory inside the container
WORKDIR /app

# Copy the installed Python packages from the builder stage
COPY --from=builder /install /usr/local

# Copy our application source code
COPY app.py .

# Guru Concept: Upgrade default tools inside the final runtime stage 
# to eliminate vulnerabilities pre-installed in the base Alpine Python image.
RUN pip install --no-cache-dir --upgrade pip wheel setuptools

# Guru Concept: Non-Root User Isolation
# Create a system group (appgroup) and user (appuser) to run the container.
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Guru Concept: Directory Permissions
# Give our new "appuser" ownership of /app so it can write the "weather.db" cache file.
RUN chown -R appuser:appgroup /app

# Switch container process execution context to the non-root user
USER appuser

# Document that our container listens on port 5000
EXPOSE 5000

# Run the Flask API
CMD ["python", "app.py"]