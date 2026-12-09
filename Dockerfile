FROM python:3.11-slim

# Cài FFmpeg
RUN apt-get update && apt-get install -y --no-install-recommends ffmpeg \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

# Render sẽ set biến PORT
ENV PORT=10000

CMD ["python", "capcut_server.py"]
