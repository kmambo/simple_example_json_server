FROM python:3.13-slim-bookworm AS base
LABEL authors="partho"

# Create a non-root user with a home directory
RUN useradd -m appuser

# Set the working directory to /home/appuser/app
WORKDIR /app
RUN chown appuser:appuser /app
# Copy application files and set ownership.
# Switch to the non-root user
COPY --chown=appuser:appuser main.py requirements.txt ./
USER appuser

# Create a virtual environment using python3 for clarity
# ENV PATH="/usr/bin:/bin:/usr/local/bin:$PATH"
RUN python -m venv .venv
# Add the virtual environment's bin directory to the PATH
ENV PATH="/app/.venv/bin:$PATH"

RUN python -m pip install -U setuptools cython wheel pip

# Install dependencies using the pip from the venv
RUN pip3 install -r requirements.txt

# Set the entrypoint for the application
ENTRYPOINT ["python", "main.py"]
