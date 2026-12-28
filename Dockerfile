FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
COPY ci/paquetes/ /tmp/paquetes/
RUN if ls /tmp/paquetes/*.whl >/dev/null 2>&1; then \
        pip install --no-index --find-links=/tmp/paquetes -r requirements.txt; \
    else pip install --no-cache-dir -r requirements.txt; fi \
    && useradd --create-home estudiante
COPY app.py ./
COPY templates/ ./templates/
COPY ci/*.py ./ci/
USER estudiante
EXPOSE 5000
CMD ["gunicorn", "--bind", "0.0.0.0:5000", "--workers", "2", "--access-logfile", "-", "app:app"]
