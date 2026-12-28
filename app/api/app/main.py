import json
import logging
import random
import sys
from collections.abc import AsyncIterator
from contextlib import asynccontextmanager
from datetime import UTC, datetime
from typing import Annotated

from fastapi import Depends, FastAPI, HTTPException, status
from fastapi.responses import JSONResponse
from sqlalchemy import select
from sqlalchemy.orm import Session

from app.config import get_settings
from app.db import Base, check_database, get_engine, get_session
from app.metrics import metrics_endpoint, metrics_middleware
from app.models import Task
from app.schemas import TaskCreate, TaskOut, TaskUpdate


# ---------- Logging: one JSON object per line ----------
class JsonFormatter(logging.Formatter):
    def format(self, record: logging.LogRecord) -> str:
        entry = {
            "time": datetime.fromtimestamp(record.created, UTC).isoformat(),
            "level": record.levelname,
            "logger": record.name,
            "message": record.getMessage(),
        }
        if record.exc_info:
            entry["exception"] = self.formatException(record.exc_info)
        return json.dumps(entry)


def setup_logging(level: str) -> None:
    handler = logging.StreamHandler(sys.stdout)
    handler.setFormatter(JsonFormatter())
    logging.basicConfig(level=level, handlers=[handler], force=True)


settings = get_settings()
setup_logging(settings.log_level)
logger = logging.getLogger("task-api")


# ---------- Startup and shutdown ----------
@asynccontextmanager
async def lifespan(app: FastAPI) -> AsyncIterator[None]:
    logger.info("starting %s (env=%s)", settings.app_name, settings.environment)
    Base.metadata.create_all(get_engine())
    yield
    logger.info("shutting down: closing database connections")
    get_engine().dispose()


app = FastAPI(title="Task API", version="1.0.0", lifespan=lifespan)


async def fault_injection_middleware(request, call_next):
    """Fail a share of /api requests on purpose when FAULT_ERROR_RATE > 0 (off by default)."""
    if (
        settings.fault_error_rate > 0
        and request.url.path.startswith("/api/")
        and random.random() < settings.fault_error_rate
    ):
        return JSONResponse({"detail": "injected fault"}, status_code=503)
    return await call_next(request)


# Registration order matters: the last one added runs first, so metrics wraps the fault injector
app.middleware("http")(fault_injection_middleware)
app.middleware("http")(metrics_middleware)

SessionDep = Annotated[Session, Depends(get_session)]


# ---------- Platform endpoints ----------
@app.get("/healthz", include_in_schema=False)
def healthz() -> dict[str, str]:
    """Liveness: the process is running."""
    return {"status": "ok"}


@app.get("/readyz", include_in_schema=False)
def readyz() -> JSONResponse:
    """Readiness: the process can serve traffic (database reachable)."""
    if check_database():
        return JSONResponse({"status": "ready"})
    logger.warning("readiness check failed: database unreachable")
    return JSONResponse({"status": "database unreachable"}, status_code=503)


app.get("/metrics", include_in_schema=False)(metrics_endpoint)


# ---------- Task API ----------
def get_task_or_404(session: Session, task_id: int) -> Task:
    task = session.get(Task, task_id)
    if task is None:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Task not found")
    return task


@app.get("/api/tasks", response_model=list[TaskOut])
def list_tasks(session: SessionDep) -> list[Task]:
    return list(session.scalars(select(Task).order_by(Task.id)))


@app.post("/api/tasks", response_model=TaskOut, status_code=status.HTTP_201_CREATED)
def create_task(data: TaskCreate, session: SessionDep) -> Task:
    task = Task(title=data.title)
    session.add(task)
    session.commit()
    session.refresh(task)
    logger.info("task created id=%s", task.id)
    return task


@app.patch("/api/tasks/{task_id}", response_model=TaskOut)
def update_task(task_id: int, data: TaskUpdate, session: SessionDep) -> Task:
    task = get_task_or_404(session, task_id)
    task.done = data.done
    session.commit()
    session.refresh(task)
    return task


@app.delete("/api/tasks/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_task(task_id: int, session: SessionDep) -> None:
    task = get_task_or_404(session, task_id)
    session.delete(task)
    session.commit()
    logger.info("task deleted id=%s", task_id)
