def test_healthz(client):
    response = client.get("/healthz")
    assert response.status_code == 200
    assert response.json() == {"status": "ok"}


def test_readyz_when_database_is_up(client):
    assert client.get("/readyz").status_code == 200


def test_readyz_when_database_is_down(client, monkeypatch):
    monkeypatch.setattr("app.main.check_database", lambda: False)
    response = client.get("/readyz")
    assert response.status_code == 503


def test_create_and_list_tasks(client):
    created = client.post("/api/tasks", json={"title": "Write tests"})
    assert created.status_code == 201
    body = created.json()
    assert body["title"] == "Write tests"
    assert body["done"] is False
    assert "id" in body and "created_at" in body

    tasks = client.get("/api/tasks").json()
    assert [t["title"] for t in tasks] == ["Write tests"]


def test_create_rejects_empty_title(client):
    assert client.post("/api/tasks", json={"title": ""}).status_code == 422


def test_create_ignores_client_supplied_id(client):
    body = client.post("/api/tasks", json={"title": "Sneaky", "id": 999}).json()
    assert body["id"] != 999


def test_update_task(client):
    task_id = client.post("/api/tasks", json={"title": "Ship it"}).json()["id"]
    response = client.patch(f"/api/tasks/{task_id}", json={"done": True})
    assert response.status_code == 200
    assert response.json()["done"] is True


def test_update_missing_task_returns_404(client):
    assert client.patch("/api/tasks/999", json={"done": True}).status_code == 404


def test_delete_task(client):
    task_id = client.post("/api/tasks", json={"title": "Temporary"}).json()["id"]
    assert client.delete(f"/api/tasks/{task_id}").status_code == 204
    assert client.get("/api/tasks").json() == []


def test_metrics_use_route_templates(client):
    task_id = client.post("/api/tasks", json={"title": "Measure me"}).json()["id"]
    client.patch(f"/api/tasks/{task_id}", json={"done": True})
    metrics = client.get("/metrics").text
    assert 'path="/api/tasks/{task_id}"' in metrics
    assert f'path="/api/tasks/{task_id}"' not in metrics


def test_fault_injection_returns_503_and_is_counted(client, monkeypatch):
    monkeypatch.setattr("app.main.settings.fault_error_rate", 1.0)
    assert client.get("/api/tasks").status_code == 503
    assert client.get("/healthz").status_code == 200  # platform endpoints are never faulted
    assert 'status="503"' in client.get("/metrics").text
