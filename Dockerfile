FROM python:3.13-slim-bookworm AS base
LABEL authors="partho"

# Create a non-root user with a home directory
RUN useradd -m appuser

# Set the working directory to /home/appuser/app
WORKDIR /app
RUN chown appuser:appuser /app
# Copy application files and set ownership.
COPY --chown=appuser:appuser main.py requirements.txt ./
# Switch to the non-root user
USER appuser

# Create a virtual environment using python3 for clarity
RUN python -m venv .venv
# Add the virtual environment's bin directory to the PATH
ENV PATH="/app/.venv/bin:$PATH"

RUN python -m pip install -U setuptools cython wheel pip

# Install dependencies using the pip from the venv
RUN pip3 install -r requirements.txt

# Set the entrypoint for the application
ENTRYPOINT ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
