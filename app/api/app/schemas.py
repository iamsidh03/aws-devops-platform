from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field


class TaskCreate(BaseModel):
    """Body of POST /api/tasks."""

    title: str = Field(min_length=1, max_length=200)


class TaskUpdate(BaseModel):
    """Body of PATCH /api/tasks/{id}."""

    done: bool


class TaskOut(BaseModel):
    """What the API returns for a task."""

    model_config = ConfigDict(from_attributes=True)

    id: int
    title: str
    done: bool
    created_at: datetime
