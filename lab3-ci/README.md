# Лабораторна робота 3 — Continuous Integration на прикладі GitHub Actions

Курс DevOps, ХНУРЕ. Виконав: Ткачов Данило, група ІСТ-23-1.

Невеликий веб-застосунок на Python (Flask) — конвертер температур — з тестами, `Dockerfile`
і CI-сценарієм GitHub Actions, який при кожному push у `main` запускає тести, збирає
Docker-образ і завантажує його на Docker Hub.

За основу взято репозиторій https://github.com/dandrushko/python-lab
(`Dockerfile` і `.github/workflows/sample-ci.yml`).

## Структура

| Файл | Призначення |
|---|---|
| `app.py` | Flask-застосунок |
| `test_app.py` | тести (pytest) |
| `requirements.txt` | залежності застосунку (Flask) — ставляться в Docker-образ |
| `requirements-dev.txt` | залежності для розробки і CI (requirements.txt + pytest) |
| `Dockerfile` | опис Docker-образу |
| `.dockerignore` | файли, які не потрапляють в образ |
| [`../.github/workflows/lab3-ci.yml`](../.github/workflows/lab3-ci.yml) | CI-сценарій GitHub Actions (у корені репозиторію) |

## Застосунок

| Маршрут | Відповідь |
|---|---|
| `GET /` | HTML-сторінка з посиланнями на приклади |
| `GET /health` | `{"status": "ok"}` — перевірка, що сервіс працює |
| `GET /api/convert?celsius=25` | `{"celsius": 25.0, "fahrenheit": 77.0}` |
| `GET /api/convert?fahrenheit=100` | `{"celsius": 37.78, "fahrenheit": 100.0}` |

Якщо параметр не число або передано не рівно один параметр — відповідь `400` з описом помилки.

## Локальний запуск без Docker

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
pytest -v
python app.py          # застосунок на http://localhost:5000
```

Результат тестів (Ubuntu 24.04, Python 3.12):

```text
$ pytest -v
============================= test session starts ==============================
platform linux -- Python 3.12.3, pytest-9.2.0, pluggy-1.7.0 -- /home/danylo/devops-lab3-ci/.venv/bin/python3
rootdir: /home/danylo/devops-lab3-ci
collecting ... collected 9 items

test_app.py::test_celsius_to_fahrenheit PASSED                           [ 11%]
test_app.py::test_fahrenheit_to_celsius PASSED                           [ 22%]
test_app.py::test_index PASSED                                           [ 33%]
test_app.py::test_health PASSED                                          [ 44%]
test_app.py::test_convert_celsius PASSED                                 [ 55%]
test_app.py::test_convert_fahrenheit PASSED                              [ 66%]
test_app.py::test_convert_not_a_number PASSED                            [ 77%]
test_app.py::test_convert_without_parameters PASSED                      [ 88%]
test_app.py::test_convert_with_both_parameters PASSED                    [100%]

============================== 9 passed in 0.07s ===============================
```

Запити до запущеного застосунку:

```text
$ curl -s http://localhost:5000/health
{"status":"ok"}
$ curl -s http://localhost:5000/api/convert?celsius=25
{"celsius":25.0,"fahrenheit":77.0}
$ curl -s http://localhost:5000/api/convert?fahrenheit=100
{"celsius":37.78,"fahrenheit":100.0}
$ curl -s http://localhost:5000/api/convert?celsius=abc
{"error":"value must be a number"}
```

## Dockerfile

Як і в прикладі, образ будується на основі офіційного образу Python:

1. `FROM python:3.12-slim` — базовий образ;
2. `WORKDIR /app` — робоча директорія;
3. спочатку копіюється `requirements.txt` і ставляться залежності — цей шар кешується
   і не перебудовується, якщо змінився лише код;
4. копіюється `app.py`;
5. створюється звичайний користувач `appuser`, застосунок запускається не від root;
6. `EXPOSE 5000` і `CMD ["python", "app.py"]`.

Збірка і запуск образу локально:

```bash
docker build -t devops-lab3-ci .
docker run --rm -p 5000:5000 devops-lab3-ci
```

Результат перевірки (образ `devops-lab3-ci`, 198 МБ):

```
$ curl http://localhost:5000/health
{"status":"ok"}
$ curl "http://localhost:5000/api/convert?celsius=100"
{"celsius":100.0,"fahrenheit":212.0}
$ docker exec <container> whoami
appuser
```

## CI-сценарій `.github/workflows/lab3-ci.yml`

Запускається при `push` і `pull_request` у гілку `main`, а також вручну (`workflow_dispatch`).
Сценарій лежить у корені репозиторію (GitHub запускає workflow лише з `.github/workflows/`), тому має фільтр `paths` — спрацьовує лише на зміни в `lab3-ci/` — і виконує команди в підтеці `lab3-ci` (`working-directory`, для Docker — `context: lab3-ci`).

Складається з двох job:

1. **`test`** — checkout коду, встановлення Python 3.12, встановлення залежностей
   з `requirements-dev.txt`, запуск `pytest -v`.
2. **`build-and-push`** — виконується тільки якщо `test` пройшов успішно (`needs: test`) і це не
   pull request:
   - `docker/login-action` — вхід на Docker Hub з секретами `DOCKERHUB_USERNAME` і `DOCKERHUB_TOKEN`;
   - `docker/setup-buildx-action` — налаштування Docker Buildx;
   - `docker/build-push-action` — збірка образу з `Dockerfile` і push на Docker Hub з двома тегами:
     `<логін>/devops-lab3-ci:latest` і `<логін>/devops-lab3-ci:<sha коміту>`.

Відмінності від прикладу `dandrushko/python-lab`:

- додано окремий job з тестами — образ не збирається, якщо тести впали;
- образ отримує ще тег з SHA коміту, щоб можна було знайти образ конкретної версії;
- секрети беруться з репозиторію (Settings → Secrets and variables → Actions), тому рядок
  `environment: CI` з прикладу не потрібен;
- використані актуальні версії actions.

Синтаксис сценарію перевірено `actionlint` (0 помилок).

## Налаштування Docker Hub і GitHub

1. **Docker Hub:** увійти на https://hub.docker.com/, відкрити налаштування акаунта →
   *Personal access tokens* → *Generate new token*, задати назву (наприклад, `github-actions`)
   і права **Read & Write**. Скопіювати токен (він показується лише один раз).
2. **GitHub:** у репозиторії відкрити *Settings → Secrets and variables → Actions →
   New repository secret* і створити два секрети:

   | Назва секрету | Значення |
   |---|---|
   | `DOCKERHUB_USERNAME` | логін на Docker Hub |
   | `DOCKERHUB_TOKEN` | токен з кроку 1 |

3. Зробити `git commit` + `git push` у гілку `main`. На вкладці **Actions** має з'явитися запуск
   сценарію, обидва job повинні завершитися успішно.
4. На Docker Hub з'явиться репозиторій `<логін>/devops-lab3-ci` з тегами `latest` і SHA коміту.

## Запуск образу з Docker Hub

```bash
docker pull <логін>/devops-lab3-ci:latest
docker run -p 5000:5000 <логін>/devops-lab3-ci:latest
```

Після цього застосунок доступний на http://localhost:5000.
