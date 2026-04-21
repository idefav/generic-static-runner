#!/bin/bash
set -e

# 检查必需的环境变量
if [ -z "$CODE_URL" ]; then
  echo "Error: CODE_URL environment variable is not set."
  exit 1
fi

echo "Starting generic static runner (Nginx)..."

# 清理 Nginx 默认目录
rm -rf /usr/share/nginx/html/*

# 处理 GitLab/GitHub 私有仓库认证
CURL_OPTS="-sL"
if [ -n "$GIT_TOKEN" ]; then
  echo "Using provided Token for authentication."
  CURL_OPTS="$CURL_OPTS -H \"Authorization: token $GIT_TOKEN\""
fi

echo "Downloading static assets from $CODE_URL..."
eval curl $CURL_OPTS "$CODE_URL" -o code.tar.gz

echo "Extracting assets..."
tar -xzf code.tar.gz
rm code.tar.gz

# 查找包含 index.html 的目录 (深度限制为 2)
INDEX_PATH=$(find . -maxdepth 3 -name "index.html" | head -n 1)

if [ -n "$INDEX_PATH" ]; then
  STATIC_ROOT=$(dirname "$INDEX_PATH")
  echo "Found index.html in $STATIC_ROOT. Deploying to Nginx html root..."
  cp -R "$STATIC_ROOT"/* /usr/share/nginx/html/
else
  echo "Warning: No index.html found. Copying all extracted files to Nginx html root..."
  cp -R ./* /usr/share/nginx/html/
fi

echo "Starting Nginx..."
exec nginx -g "daemon off;"
