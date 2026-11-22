"""Тести для app.py (запуск: pytest -v)."""

import pytest

from app import app, celsius_to_fahrenheit, fahrenheit_to_celsius


@pytest.fixture
def client():
    app.config["TESTING"] = True
    with app.test_client() as client:
        yield client


def test_celsius_to_fahrenheit():
    assert celsius_to_fahrenheit(0) == 32
    assert celsius_to_fahrenheit(100) == 212
    assert celsius_to_fahrenheit(-40) == -40


def test_fahrenheit_to_celsius():
    assert fahrenheit_to_celsius(32) == 0
    assert fahrenheit_to_celsius(212) == 100
    assert fahrenheit_to_celsius(100) == 37.78


def test_index(client):
    response = client.get("/")
    assert response.status_code == 200
    assert b"Temperature converter" in response.data


def test_health(client):
    response = client.get("/health")
    assert response.status_code == 200
    assert response.get_json() == {"status": "ok"}


def test_convert_celsius(client):
    response = client.get("/api/convert?celsius=25")
    assert response.status_code == 200
    assert response.get_json() == {"celsius": 25.0, "fahrenheit": 77.0}


def test_convert_fahrenheit(client):
    response = client.get("/api/convert?fahrenheit=77")
    assert response.status_code == 200
    assert response.get_json() == {"fahrenheit": 77.0, "celsius": 25.0}


def test_convert_not_a_number(client):
    response = client.get("/api/convert?celsius=abc")
    assert response.status_code == 400


def test_convert_without_parameters(client):
    response = client.get("/api/convert")
    assert response.status_code == 400


def test_convert_with_both_parameters(client):
    response = client.get("/api/convert?celsius=1&fahrenheit=2")
    assert response.status_code == 400
