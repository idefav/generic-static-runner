FROM nginx:stable-alpine

# 安装下载和解压工具
RUN apk add --no-cache curl tar bash

WORKDIR /app

# 复制并配置启动脚本
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Nginx 默认配置通常在 /usr/share/nginx/html
# 我们将通过脚本将下载的内容链接或移动到该目录

EXPOSE 80

ENTRYPOINT ["/entrypoint.sh"]
