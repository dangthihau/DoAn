# Hướng Dẫn Cài Đặt và Chạy Dự Án Microservices

## Yêu Cầu Hệ Thống

- Node.js (v14 trở lên)
- npm
- **KHÔNG CẦN MongoDB, RabbitMQ, hay Docker!**

## Kiến Trúc Hệ Thống

Dự án bao gồm 4 services:
- **auth**: Service xác thực người dùng (port 3000)
- **product**: Service quản lý sản phẩm (port 3001)
- **order**: Service quản lý đơn hàng (port 3002)
- **api-gateway**: API Gateway (port 3003)

Tất cả services sử dụng **Supabase PostgreSQL** làm database.

## Bước 1: Clone Repository

```bash
git clone <repository-url>
cd <project-directory>
```

## Bước 2: Cài Đặt Dependencies

### Cách 1: Sử dụng script tự động (Khuyến nghị)
```bash
bash setup.sh
```

Script này sẽ tự động:
- Cài đặt dependencies cho root project
- Cài đặt dependencies cho tất cả services (auth, product, order, api-gateway)

### Cách 2: Cài đặt thủ công

```bash
# Cài đặt dependencies gốc
npm install

# Cài đặt từng service
cd auth && npm install && cd ..
cd product && npm install && cd ..
cd order && npm install && cd ..
cd api-gateway && npm install && cd ..
```

## Bước 3: Kiểm Tra Environment Variables

Tất cả services đã có sẵn file `.env` với cấu hình Supabase:

### Auth Service (.env)
File: `auth/.env`
```
VITE_SUPABASE_URL=https://...supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
JWT_SECRET=your_jwt_secret_key
```

### Product Service (.env)
File: `product/.env`
```
VITE_SUPABASE_URL=https://...supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
JWT_SECRET=your_jwt_secret_key
```

### Order Service (.env)
File: `order/.env`
```
VITE_SUPABASE_URL=https://...supabase.co
VITE_SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

**Lưu ý:** Các biến môi trường đã được cấu hình sẵn. Không cần thay đổi gì!

## Bước 4: Khởi Động Services

### Cách 1: Chạy tất cả services cùng lúc (Khuyến nghị)

```bash
bash start-services.sh
```

Script này sẽ:
- Tự động kiểm tra và cài đặt dependencies nếu chưa có
- Khởi động tất cả 4 services
- Hiển thị status và hướng dẫn test
- Tạo logs trong thư mục `logs/`

**Để dừng tất cả services:** Nhấn `Ctrl+C`

### Cách 2: Chạy từng service riêng lẻ (Để debug)

Mở 4 terminal riêng:

**Terminal 1 - Auth Service:**
```bash
cd auth
node index.js
```
Kết quả: `Server started on port 3000`

**Terminal 2 - Product Service:**
```bash
cd product
node index.js
```
Kết quả: `Product Service started on port 3001`

**Terminal 3 - Order Service:**
```bash
cd order
node index.js
```
Kết quả: `Order Service started on port 3002`

**Terminal 4 - API Gateway:**
```bash
cd api-gateway
node index.js
```
Kết quả: `API Gateway listening on port 3003`

## Bước 5: Kiểm Tra Services Đang Chạy

Sau khi khởi động thành công, bạn có thể test bằng cách:

### Test Auth Service
```bash
curl http://localhost:3000/dashboard
```
Kết quả (nếu không có token): `{"message":"Unauthorized"}`

### Test qua API Gateway
```bash
curl http://localhost:3003/auth/dashboard
```

## Endpoints API

### Auth Service (port 3000)
- `POST /register` - Đăng ký người dùng mới
  ```json
  {
    "username": "testuser",
    "password": "password123"
  }
  ```

- `POST /login` - Đăng nhập và nhận JWT token
  ```json
  {
    "username": "testuser",
    "password": "password123"
  }
  ```

- `GET /dashboard` - Truy cập dashboard (cần token)
  Header: `Authorization: Bearer <token>`

### Product Service (port 3001)
- `POST /api/products` - Tạo sản phẩm mới (cần token)
  ```json
  {
    "name": "iPhone 15",
    "description": "Latest iPhone",
    "price": 999
  }
  ```

- `GET /api/products` - Lấy danh sách sản phẩm (cần token)

- `GET /api/products/:id` - Lấy chi tiết sản phẩm theo ID (cần token)
  **Đây là endpoint cho mục 8 trong phiếu sát hạch!**

- `POST /api/products/buy` - Tạo đơn hàng (cần token)
  ```json
  {
    "ids": ["product-uuid-1", "product-uuid-2"]
  }
  ```

### Order Service (port 3002)
- `GET /api/orders` - Lấy danh sách tất cả đơn hàng
- `GET /api/orders/:id` - Lấy chi tiết đơn hàng theo ID

### API Gateway (port 3003)
Gateway route requests đến các services tương ứng:
- `/auth/*` → Auth Service (port 3000)
- `/products/*` → Product Service (port 3001)
- `/orders/*` → Order Service (port 3002)

**Ví dụ:**
- `POST http://localhost:3003/auth/register`
- `GET http://localhost:3003/products/api/products`
- `GET http://localhost:3003/orders/api/orders`

## Testing

### Chạy tất cả tests
```bash
npm test
```

### Chạy test cho Auth Service
```bash
npm run test:auth
```

### Chạy test cho Product Service
```bash
npm run test:product
```

### Chạy test riêng lẻ
```bash
# Auth Service
cd auth && npm test

# Product Service
cd product && npm test
```

## Troubleshooting

### Port đã được sử dụng
```bash
# Tìm process đang dùng port
lsof -i :3000  # thay 3000 bằng port cần check

# Kill process
kill -9 <PID>
```

### Lỗi "Cannot find module"
```bash
# Cài lại dependencies
npm install
cd auth && npm install && cd ..
cd product && npm install && cd ..
cd order && npm install && cd ..
cd api-gateway && npm install && cd ..
```

### Test thất bại
- Đảm bảo tất cả services đang chạy
- Kiểm tra file .env đã đúng
- Xem logs trong thư mục `logs/` (nếu dùng script start-services.sh)

### Services không start
```bash
# Kiểm tra Node.js version
node --version  # Cần >= v14

# Kiểm tra logs
cat logs/auth.log
cat logs/product.log
cat logs/order.log
cat logs/gateway.log
```

## Cấu Trúc Thư Mục

```
project/
├── auth/                   # Auth Service
│   ├── src/
│   │   ├── config/         # Supabase config
│   │   ├── controllers/    # Auth controllers
│   │   ├── middlewares/    # JWT middleware
│   │   ├── repositories/   # Database access
│   │   ├── services/       # Business logic
│   │   └── test/          # Test files
│   ├── .env
│   ├── index.js
│   └── package.json
├── product/                # Product Service
│   ├── src/
│   │   ├── config/         # Supabase config
│   │   ├── controllers/    # Product controllers
│   │   ├── repositories/   # Database access
│   │   ├── routes/         # API routes
│   │   ├── services/       # Business logic
│   │   ├── utils/          # Utilities
│   │   └── test/          # Test files
│   ├── .env
│   ├── index.js
│   └── package.json
├── order/                  # Order Service
│   ├── src/
│   │   ├── config/         # Supabase config
│   │   └── app.js         # Main app
│   ├── .env
│   ├── index.js
│   └── package.json
├── api-gateway/            # API Gateway
│   ├── index.js
│   └── package.json
├── supabase/
│   └── migrations/        # Database migrations
├── logs/                  # Service logs (created by start script)
├── .github/
│   └── workflows/
│       └── ci.yml        # GitHub Actions CI/CD
├── setup.sh              # Setup script
├── start-services.sh     # Start all services
├── README.md
├── SETUP-GUIDE.md
└── TEST-GUIDE.md
```

## Ưu Điểm Của Kiến Trúc Này

✅ **Đơn giản:** Không cần MongoDB, RabbitMQ, Docker
✅ **Nhanh chóng:** Setup và chạy trong vài phút
✅ **Modern:** Sử dụng Supabase (PostgreSQL managed service)
✅ **Dễ debug:** Chạy trực tiếp với Node.js
✅ **CI/CD ready:** Có GitHub Actions workflow
✅ **Production-ready:** Supabase handle scaling tự động

## Next Steps

Sau khi setup xong, đọc:
- [TEST-GUIDE.md](./TEST-GUIDE.md) - Hướng dẫn test chi tiết với POSTMAN
- [README.md](./README.md) - Tổng quan về dự án và kiến trúc
