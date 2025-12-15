FROM n8nio/n8n:latest

USER root

# n8n 소스(workspace)랑 분리된 "외부 모듈 전용" 폴더에 설치
RUN mkdir -p /opt/n8n-external \
 && cd /opt/n8n-external \
 && npm init -y \
 && npm install --omit=dev iconv-lite

# Node가 여기서 모듈을 찾도록 지정
ENV NODE_PATH=/opt/n8n-external/node_modules

USER node
