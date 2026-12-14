# Mức 5 – Triển khai online có tên miền thật

## 1. Chuẩn bị VPS

Cần một VPS Ubuntu 22.04/24.04, tối thiểu 1 vCPU, 1 GB RAM (build frontend cần thêm swap nếu RAM 1 GB), có IP công khai.

| Nguồn | Chi phí | Ghi chú |
|---|---|---|
| Azure for Students | Miễn phí (100 USD, không cần thẻ) | Đăng ký bằng email trường; chọn Ubuntu 24.04, size B1s/B2s |
| Oracle Cloud Always Free | Miễn phí | Cần thẻ để xác minh; mở cổng ở cả Security List lẫn iptables |
| Google Cloud / AWS free tier | Miễn phí có giới hạn | Cần thẻ |
| VPS Việt Nam (Vietnix, AZDIGI, BKNS…) | ~50–100 nghìn đồng/tháng | Thanh toán nội địa |

Ở trang quản lý cloud, mở cổng vào (inbound) **22, 80, 4000, 5000** (chế độ http) hoặc **22, 80, 443** (chế độ https).

Nếu RAM chỉ 1 GB, tạo swap trước khi build:

```bash
sudo fallocate -l 2G /swapfile && sudo chmod 600 /swapfile && sudo mkswap /swapfile && sudo swapon /swapfile
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
```

## 2. Tên miền

| Nguồn | Chi phí | Ghi chú |
|---|---|---|
| Tên miền `.id.vn` | Miễn phí (người Việt 18–23 tuổi) | Đăng ký qua các nhà đăng ký của VNNIC (iNET, Mắt Bão, PA Việt Nam…), cần CCCD |
| `.online`, `.site`, `.xyz` | ~20–50 nghìn đồng năm đầu | Tenten, Mắt Bão, Namecheap… |
| DuckDNS (`*.duckdns.org`) | Miễn phí | Chỉ là tên miền con, dùng khi chưa kịp mua |

Trong trang quản lý DNS, tạo bản ghi:

| Loại | Tên | Giá trị | TTL |
|---|---|---|---|
| A | `@` | IP của VPS | 300 |
| A | `www` | IP của VPS | 300 |

Kiểm tra từ máy cá nhân: `nslookup ten-mien-cua-ban` phải trả về IP của VPS.

## 3. Triển khai

SSH vào VPS rồi chạy:

```bash
curl -fsSL https://raw.githubusercontent.com/ITOnyx/btl_devopps/feature/deploy/deploy/setup-vps.sh -o setup-vps.sh
bash setup-vps.sh ten-mien-cua-ban          # đúng đề bài: cổng 80 / 4000 / 5000
# hoặc
bash setup-vps.sh ten-mien-cua-ban https    # điểm cộng: Caddy reverse proxy + HTTPS
```

Script sẽ: cài Docker, mở tường lửa, clone repo, sinh `JWT_SECRET` và mật khẩu quản trị ngẫu nhiên vào `.env`, rồi `docker compose up -d --build`. Mật khẩu quản trị được in ra màn hình và nằm trong `~/vimaru-news/.env`.

Các container có `restart: unless-stopped` và Docker được bật cùng hệ thống, nên VPS khởi động lại thì ứng dụng tự chạy lại.

## 4. Kiểm tra từ bên ngoài VPS

Chạy trên máy cá nhân (không phải trên VPS):

```bash
nslookup ten-mien-cua-ban
curl -I http://ten-mien-cua-ban/
curl http://ten-mien-cua-ban:4000/api/health
curl http://ten-mien-cua-ban:5000/api/health
```

Với chế độ https thay bằng `https://ten-mien-cua-ban/` và `https://ten-mien-cua-ban/api/health`. Sau đó mở trình duyệt (có thể dùng 4G trên điện thoại để chắc chắn là truy cập từ ngoài), vào trang Tin tức và đăng nhập trang Quản trị.

## 5. Cập nhật / vận hành

```bash
cd ~/vimaru-news
git pull
docker compose up -d --build        # thêm -f docker-compose.yml -f docker-compose.https.yml nếu dùng https
docker compose ps
docker compose logs -f --tail 50
```

Đổi tên miền hoặc chế độ http/https thì sửa `VITE_API_BASE_URL`, `VITE_AUTH_BASE_URL` trong `.env` rồi build lại frontend, vì hai địa chỉ này được gắn vào frontend lúc build.
