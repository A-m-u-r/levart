FROM python:3.10-slim
WORKDIR /app
COPY pyproject.toml poetry.lock ./
RUN pip install --no-cache-dir poetry==1.6.1 && poetry config virtualenvs.create false && poetry install --only main --no-root --no-interaction --no-ansi
COPY src/backend ./src/backend
COPY static ./static
ENV PYTHONPATH=/app/src/backend
WORKDIR /app/src/backend
CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8080"]
