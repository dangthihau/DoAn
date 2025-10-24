# Hướng Dẫn Test Dự Án với POSTMAN

## Chuẩn Bị Trước Khi Test

### 1. Đảm bảo tất cả services đang chạy

```bash
bash start-services.sh
```

Hoặc chạy từng service trong 4 terminal riêng:
```bash
# Terminal 1
cd auth && node index.js

# Terminal 2
cd product && node index.js

# Terminal 3
cd order && node index.js

# Terminal 4
cd api-gateway && node index.js
```

### 2. Mở POSTMAN

Tải và cài đặt POSTMAN từ: https://www.postman.com/downloads/

## Test Flow Hoàn Chỉnh với POSTMAN

### MỤC 4: Tạo Tài Khoản Người Dùng (Register)

**Request:**
- Method: `POST`
- URL: `http://localhost:3000/register`
- Headers:
  - `Content-Type`: `application/json`
- Body (raw JSON):
```json
{
  "username": "testuser",
  "password": "password123"
}
```

**Expected Response (201 Created):**
```json
{
  "id": "123e4567-e89b-12d3-a456-426614174000",
  "username": "testuser",
  "created_at": "2024-10-24T12:00:00.000Z"
}
```

**Lưu ý:** Password sẽ được hash tự động bằng bcrypt.

---

### MỤC 5: Đăng Nhập (Login)

**Request:**
- Method: `POST`
- URL: `http://localhost:3000/login`
- Headers:
  - `Content-Type`: `application/json`
- Body (raw JSON):
```json
{
  "username": "testuser",
  "password": "password123"
}
```

**Expected Response (200 OK):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpZCI6IjEyM2U0NTY3LWU4OWItMTJkMy1hNDU2LTQyNjYxNDE3NDAwMCIsInVzZXJuYW1lIjoidGVzdHVzZXIiLCJpYXQiOjE2OTg0NTYwMDB9.abc123xyz"
}
```

**QUAN TRỌNG:**
- Copy token này và lưu lại!
- Token này sẽ được sử dụng cho tất cả requests tiếp theo
- Format: `Bearer <token>`

---

### MỤC 6: Tạo Sản Phẩm Mới (Create Product)

**Request:**
- Method: `POST`
- URL: `http://localhost:3001/api/products`
- Headers:
  - `Content-Type`: `application/json`
  - `Authorization`: `Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...` (paste token từ bước login)
- Body (raw JSON):
```json
{
  "name": "iPhone 15 Pro",
  "description": "Latest iPhone model with A17 chip",
  "price": 999
}
```

**Expected Response (201 Created):**
```json
{
  "id": "product-uuid-here",
  "name": "iPhone 15 Pro",
  "description": "Latest iPhone model with A17 chip",
  "price": "999",
  "created_by": "user-uuid",
  "created_at": "2024-10-24T12:05:00.000Z"
}
```

**Lưu lại product ID** để dùng cho các bước sau!

---

### Lấy Danh Sách Sản Phẩm (Get All Products)

**Request:**
- Method: `GET`
- URL: `http://localhost:3001/api/products`
- Headers:
  - `Authorization`: `Bearer <your-token>`

**Expected Response (200 OK):**
```json
[
  {
    "id": "product-uuid-1",
    "name": "iPhone 15 Pro",
    "description": "Latest iPhone model",
    "price": "999",
    "created_by": "user-uuid",
    "created_at": "2024-10-24T12:05:00.000Z"
  },
  {
    "id": "product-uuid-2",
    "name": "MacBook Pro",
    "description": "M3 chip",
    "price": "2499",
    "created_by": "user-uuid",
    "created_at": "2024-10-24T12:06:00.000Z"
  }
]
```

---

### MỤC 8: Lấy Sản Phẩm Theo ID (Get Product By ID)

**Đây là endpoint cần viết code trong 2 phút!**

**Request:**
- Method: `GET`
- URL: `http://localhost:3001/api/products/{product-id}`
  - Ví dụ: `http://localhost:3001/api/products/123e4567-e89b-12d3-a456-426614174000`
- Headers:
  - `Authorization`: `Bearer <your-token>`

**Expected Response (200 OK):**
```json
{
  "id": "123e4567-e89b-12d3-a456-426614174000",
  "name": "iPhone 15 Pro",
  "description": "Latest iPhone model",
  "price": "999",
  "created_by": "user-uuid",
  "created_at": "2024-10-24T12:05:00.000Z"
}
```

**Expected Response nếu không tìm thấy (404 Not Found):**
```json
{
  "message": "Product not found"
}
```

---

### MỤC 7: Đặt Hàng (Buy Products)

**Request:**
- Method: `POST`
- URL: `http://localhost:3001/api/products/buy`
- Headers:
  - `Content-Type`: `application/json`
  - `Authorization`: `Bearer <your-token>`
- Body (raw JSON):
```json
{
  "ids": [
    "product-uuid-1",
    "product-uuid-2"
  ]
}
```

**Expected Response (201 Created):**
```json
{
  "id": "order-uuid",
  "user_id": "user-uuid",
  "username": "testuser",
  "products": [
    {
      "id": "product-uuid-1",
      "name": "iPhone 15 Pro",
      "price": "999"
    },
    {
      "id": "product-uuid-2",
      "name": "MacBook Pro",
      "price": "2499"
    }
  ],
  "total_price": "3498",
  "status": "completed",
  "created_at": "2024-10-24T12:10:00.000Z"
}
```

---

### Xem Danh Sách Đơn Hàng (Get All Orders)

**Request:**
- Method: `GET`
- URL: `http://localhost:3002/api/orders`

**Expected Response (200 OK):**
```json
[
  {
    "id": "order-uuid-1",
    "user_id": "user-uuid",
    "username": "testuser",
    "products": [...],
    "total_price": "3498",
    "status": "completed",
    "created_at": "2024-10-24T12:10:00.000Z"
  }
]
```

---

## Test qua API Gateway (Port 3003)

Tất cả các endpoints trên cũng có thể test qua API Gateway:

### Register qua Gateway
```
POST http://localhost:3003/auth/register
```

### Login qua Gateway
```
POST http://localhost:3003/auth/login
```

### Create Product qua Gateway
```
POST http://localhost:3003/products/api/products
```

### Get Products qua Gateway
```
GET http://localhost:3003/products/api/products
```

### Get Product By ID qua Gateway
```
GET http://localhost:3003/products/api/products/{id}
```

### Buy Products qua Gateway
```
POST http://localhost:3003/products/api/products/buy
```

### Get Orders qua Gateway
```
GET http://localhost:3003/orders/api/orders
```

---

## MỤC 8: Code Cần Viết Trong 2 Phút

Theo yêu cầu sát hạch, bạn cần thêm endpoint GET /api/products/:id

### File: product/src/controllers/productController.js

Thêm method này:
```javascript
async getProductById(req, res, next) {
  try {
    const { id } = req.params;
    const product = await this.productsService.getProductById(id);

    if (!product) {
      return res.status(404).json({ message: "Product not found" });
    }

    res.status(200).json(product);
  } catch (error) {
    console.error(error);
    res.status(500).json({ message: "Server error" });
  }
}
```

### File: product/src/routes/productRoutes.js

Thêm route này (sau dòng router.get("/",...)):
```javascript
router.get("/:id", isAuthenticated, productController.getProductById.bind(productController));
```

**Lưu ý:** Code đã được implement sẵn trong dự án này!

---

## Kiểm Tra Kết Quả Test

### Test thành công khi:
- ✅ Register trả về user info với id, username, created_at
- ✅ Login trả về JWT token
- ✅ Create product trả về product info
- ✅ Get products trả về array của products
- ✅ Get product by ID trả về đúng product
- ✅ Buy products tạo order thành công
- ✅ Get orders hiển thị orders đã tạo

### Các lỗi thường gặp:

#### 1. Unauthorized (401)
```json
{
  "message": "Unauthorized"
}
```
**Nguyên nhân:** Thiếu hoặc sai token
**Giải pháp:**
- Kiểm tra header `Authorization: Bearer <token>`
- Đảm bảo token được copy đúng từ login response

#### 2. Username already taken
```json
{
  "message": "Username already taken"
}
```
**Nguyên nhân:** User đã tồn tại
**Giải pháp:** Đổi username khác hoặc dùng username đó để login

#### 3. Product not found (404)
```json
{
  "message": "Product not found"
}
```
**Nguyên nhân:** Product ID không tồn tại
**Giải pháp:**
- Kiểm tra lại product ID
- Tạo product mới trước

#### 4. No products found
```json
{
  "message": "No products found"
}
```
**Nguyên nhân:** Không có product nào trong đơn hàng
**Giải pháp:** Kiểm tra lại product IDs trong request body

#### 5. Connection refused
```
Error: connect ECONNREFUSED
```
**Nguyên nhân:** Service không chạy
**Giải pháp:**
- Kiểm tra service đang chạy: `ps aux | grep node`
- Start services: `bash start-services.sh`

---

## Tips cho Sát Hạch

### Thời gian: 7 phút

1. **KHÔNG lưu trữ sẵn** requests trong POSTMAN
2. **PHẢI gõ lại** từng request từ đầu
3. **Thứ tự thực hiện:**
   - Mục 4: Register (30s)
   - Mục 5: Login (30s) → Copy token ngay!
   - Mục 6: Create Product (45s) → Copy product ID!
   - Mục 7: Buy Products (45s)
   - Mục 8: Get Product By ID - Viết code (2 phút)
   - Mục 8: Test với POSTMAN (30s)

### Checklist nhanh:

- [ ] Services đang chạy
- [ ] POSTMAN đã mở
- [ ] Biết cách tạo request mới
- [ ] Biết cách set Headers
- [ ] Biết cách paste token vào Authorization
- [ ] Code mục 8 đã thuộc trong đầu

### Mẫu POSTMAN Collection

Bạn có thể import collection này vào POSTMAN (chỉ để tham khảo, không dùng khi sát hạch):

```json
{
  "info": {
    "name": "Microservices E-Commerce",
    "schema": "https://schema.getpostman.com/json/collection/v2.1.0/collection.json"
  },
  "item": [
    {
      "name": "Register",
      "request": {
        "method": "POST",
        "header": [{"key": "Content-Type", "value": "application/json"}],
        "url": "http://localhost:3000/register",
        "body": {
          "mode": "raw",
          "raw": "{\"username\":\"testuser\",\"password\":\"password123\"}"
        }
      }
    },
    {
      "name": "Login",
      "request": {
        "method": "POST",
        "header": [{"key": "Content-Type", "value": "application/json"}],
        "url": "http://localhost:3000/login",
        "body": {
          "mode": "raw",
          "raw": "{\"username\":\"testuser\",\"password\":\"password123\"}"
        }
      }
    }
  ]
}
```

---

## Best Practices

1. **Luôn kiểm tra services trước khi test**
2. **Copy và lưu token ngay sau khi login**
3. **Copy và lưu product IDs sau khi create**
4. **Test theo đúng thứ tự:** Register → Login → Create → Buy
5. **Kiểm tra response status code:** 200, 201, 400, 401, 404, 500
6. **Đọc error messages** để biết lỗi gì

---

## Next Steps

Sau khi test xong với POSTMAN:
- Chạy automated tests: `npm test`
- Đọc [README.md](./README.md) để hiểu kiến trúc
- Setup GitHub Actions cho CI/CD (Mục 9-10)
