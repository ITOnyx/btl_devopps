# auth-service: cấp JWT cho trang quản trị
FROM node:20-alpine

WORKDIR /app
ENV NODE_ENV=production

# Cài thư viện trước để tận dụng cache của Docker
COPY package.json package-lock.json ./
RUN npm ci --omit=dev

COPY src ./src

ENV PORT=5000
EXPOSE 5000

USER node
CMD ["node", "src/app.js"]
