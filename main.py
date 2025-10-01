import logging.config
import os
from datetime import datetime, timezone
from typing import Any, cast

from dotenv import load_dotenv
from fastapi import FastAPI, Request, status
from fastapi.responses import JSONResponse

# Configuration for logging
CONFIG = {
    "version": 1,
    "disable_existing_loggers": False,
    "formatters": {
        "simple": {"format": "[%(levelname)-8s] - %(module)s:%(lineno)d - %(message)s"}
    },
    "handlers": {
        "stdout": {
            "class": "logging.StreamHandler",
            "level": "DEBUG",
            "formatter": "simple",
            "stream": "ext://sys.stdout",
        },
        "stderr": {
            "class": "logging.StreamHandler",
            "level": "ERROR",
            "formatter": "simple",
            "stream": "ext://sys.stderr",
        },
    },
    "root": {
        "level": "DEBUG",
        "handlers": [
            "stderr",
            "stdout",
        ],
    },
}

# Apply logging configuration
logging.config.dictConfig(CONFIG)
logger = logging.getLogger(__name__)
logger.setLevel(logging.DEBUG)

# Load environment variables
load_dotenv(dotenv_path="/var/lib/www/.env")
port: int = int(cast(str, os.getenv("HTTP_PORT", "8080")))
ip_addr: str = cast(str, os.getenv("HTTP_ADDR", "0.0.0.0"))

# Create FastAPI app
app = FastAPI()


# Define routes
@app.get("/")
async def root():
    """
    Root endpoint, returns current datetime, status, port, and IP address.
    """
    return {
        "datetime": datetime.now(tz=timezone.utc).isoformat(),
        "status": "OK",
        "port": port,
        "ip_addr": ip_addr,
    }


@app.get("/livez")
async def livez():
    """
    Liveness probe endpoint.
    """
    return {"path": "/livez", "status": "OK"}


@app.get("/readyz")
async def readyz():
    """
    Readiness probe endpoint.
    """
    return {"path": "/readyz", "status": "OK"}


@app.exception_handler(404)
async def not_found_handler(request: Request, exc: Any):
    """
    Handles 404 Not Found errors.
    """
    return JSONResponse(
        status_code=status.HTTP_404_NOT_FOUND,
        content={"error": "Not found"},
    )


# Main entry point for running the server
if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host=ip_addr, port=port)
