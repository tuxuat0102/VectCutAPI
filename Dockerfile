FROM python:3.11-slim

# Cài đặt FFmpeg và Node.js (để chạy supergateway cho MCP SSE)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    curl \
    nodejs \
    npm \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Cài đặt thư viện Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Cài đặt supergateway để phơi bày MCP qua SSE
RUN npm install -g supergateway

# Copy toàn bộ mã nguồn
COPY . .

# Tạo config.json từ file mẫu nếu chưa có
RUN if [ ! -f config.json ] && [ -f config.json.example ]; then cp config.json.example config.json; fi

# Biến môi trường giúp log Python hiển thị ngay trên Render Logs
ENV PYTHONUNBUFFERED=1
ENV PORT=10000

EXPOSE 10000

# Khởi chạy đồng thời capcut_server.py (cổng 9001) và mcp_server.py (cổng $PORT)
CMD ["sh", "-c", "\
  python capcut_server.py & \
  SERVER_PID=$!; \
  sleep 2; \
  supergateway --stdio 'python mcp_server.py' --port ${PORT:-10000} --ssePath /sse --messagePath /message & \
  MCP_PID=$!; \
  wait -n $SERVER_PID $MCP_PID; \
  EXIT_CODE=$?; \
  kill $SERVER_PID $MCP_PID 2>/dev/null || true; \
  exit $EXIT_CODE \
"]
