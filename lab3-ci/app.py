"""Невеликий веб-застосунок на Flask: конвертер температур.

Маршрути:
  /              - головна сторінка
  /health        - перевірка, що сервіс працює (для docker / CI)
  /api/convert   - конвертація: ?celsius=25 або ?fahrenheit=77
"""

from flask import Flask, jsonify, request

app = Flask(__name__)


def celsius_to_fahrenheit(celsius):
    return round(celsius * 9 / 5 + 32, 2)


def fahrenheit_to_celsius(fahrenheit):
    return round((fahrenheit - 32) * 5 / 9, 2)


@app.route("/")
def index():
    return (
        "<h1>Temperature converter</h1>"
        "<p>Try <a href='/api/convert?celsius=25'>/api/convert?celsius=25</a> "
        "or <a href='/api/convert?fahrenheit=100'>/api/convert?fahrenheit=100</a></p>"
    )


@app.route("/health")
def health():
    return jsonify(status="ok")


@app.route("/api/convert")
def convert():
    celsius = request.args.get("celsius")
    fahrenheit = request.args.get("fahrenheit")

    # Має бути передано рівно один параметр
    if (celsius is None) == (fahrenheit is None):
        return jsonify(error="pass exactly one parameter: celsius or fahrenheit"), 400

    try:
        if celsius is not None:
            value = float(celsius)
            return jsonify(celsius=value, fahrenheit=celsius_to_fahrenheit(value))
        value = float(fahrenheit)
        return jsonify(fahrenheit=value, celsius=fahrenheit_to_celsius(value))
    except ValueError:
        return jsonify(error="value must be a number"), 400


if __name__ == "__main__":
    # 0.0.0.0 - щоб застосунок був доступний ззовні контейнера
    app.run(host="0.0.0.0", port=5000)
