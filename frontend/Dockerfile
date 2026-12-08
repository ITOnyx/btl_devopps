# check=skip=SecretsUsedInArgOrEnv
# (VITE_AUTH_BASE_URL chỉ là địa chỉ URL công khai, không phải bí mật)
# Giai đoạn 1: build React bằng Vite
FROM node:20-alpine AS build

WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# Địa chỉ API mà TRÌNH DUYỆT gọi tới, được gắn vào bundle lúc build
ARG VITE_API_BASE_URL=http://localhost:4000/api
ARG VITE_AUTH_BASE_URL=http://localhost:5000/api
ENV VITE_API_BASE_URL=$VITE_API_BASE_URL \
    VITE_AUTH_BASE_URL=$VITE_AUTH_BASE_URL
RUN npm run build

# Giai đoạn 2: phục vụ file tĩnh bằng nginx
FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
