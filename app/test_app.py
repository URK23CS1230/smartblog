import pytest
import sys, os
sys.path.insert(0, os.path.dirname(__file__))
from app import app as flask_app

@pytest.fixture
def client(tmp_path, monkeypatch):
    monkeypatch.setenv("DATA_FILE", str(tmp_path / "posts.json"))
    import app as mod
    mod.DATA_FILE = str(tmp_path / "posts.json")
    flask_app.config["TESTING"] = True
    with flask_app.test_client() as c:
        yield c

def test_home_page(client):
    r = client.get("/")
    assert r.status_code == 200
    assert b"SmartBlog" in r.data

def test_health_endpoint(client):
    r = client.get("/health")
    assert r.status_code == 200
    assert b"ok" in r.data

def test_new_post_get(client):
    r = client.get("/new")
    assert r.status_code == 200
    assert b"Write a New Post" in r.data

def test_create_and_view_post(client):
    r = client.post("/new", data={
        "title": "Test Post",
        "content": "Hello DevOps World!",
        "author": "Tester"
    }, follow_redirects=True)
    assert r.status_code == 200
    assert b"Test Post" in r.data
