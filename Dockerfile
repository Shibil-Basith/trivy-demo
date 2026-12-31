FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN python -m pip install --no-cache-dir --no-compile -r requirements.txt \
    && python -m pip show Flask setuptools

COPY app.py .

EXPOSE 5000
CMD ["python", "app.py"]
