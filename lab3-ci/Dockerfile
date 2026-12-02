# Базовий образ з Python
FROM python:3.12-slim

# Робоча директорія всередині контейнера
WORKDIR /app

# Спочатку копіюємо тільки requirements.txt і ставимо залежності:
# цей шар кешується і не перебудовується, якщо змінився лише код
COPY requirements.txt .
RUN python -m pip install --no-cache-dir -r requirements.txt

# Код застосунку
COPY app.py .

# Запускаємо застосунок не від root
RUN useradd --create-home appuser
USER appuser

EXPOSE 5000
CMD ["python", "app.py"]
