FROM python:3.11-slim

# Cài đặt FFmpeg (bắt buộc cho VectCutAPI) và Node.js (để chạy supergateway cho MCP SSE)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ffmpeg \
    curl \
    nodejs \
    npm \
    git \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Cài đặt thư viện Python của repo
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Cài đặt sẵn supergateway để chuyển stdio MCP sang SSE HTTP
RUN npm install -g supergateway

# Copy toàn bộ mã nguồn
COPY . .

# Tạo file config.json từ file mẫu nếu chưa tồn tại
RUN if [ ! -f config.json ] && [ -f config.json.example ]; then cp config.json.example config.json; fi

# Render tự động truyền biến môi trường $PORT (mặc định 10000)
EXPOSE 10000

# Khởi chạy mcp_server.py qua supergateway ở chế độ SSE
CMD ["sh", "-c", "supergateway --stdio 'python mcp_server.py' --port ${PORT:-10000} --ssePath /sse --messagePath /message"]
