# backend: REST API tin tức, đọc/ghi file JSON trong /app/data
FROM node:20-alpine

WORKDIR /app
ENV NODE_ENV=production

COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY src ./src
COPY data ./data
# Cho user node quyền ghi dữ liệu (thêm/sửa/xóa tin)
RUN chown -R node:node /app/data

ENV PORT=4000 \
    DATA_DIR=/app/data
EXPOSE 4000

USER node
CMD ["node", "src/app.js"]
