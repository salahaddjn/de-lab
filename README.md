# de-lab: E-commerce Data Platform

Repo bài thực hành Data Engineering. Mục tiêu cả khóa là xây một nền tảng dữ liệu
cho doanh nghiệp E-commerce: nạp dữ liệu từ API, lưu trong PostgreSQL (lớp CORE,
dạng OLTP chuẩn hóa), rồi dựng Star Schema phục vụ báo cáo.

Hiện tại repo đang ở **Lab 1**: thiết kế ERD và viết DDL tạo schema `core` với 6 bảng.

## Công cụ sử dụng

Toàn bộ công việc được làm trong **PyCharm Pro**. PyCharm thay thế cho ba công cụ
thường dùng riêng lẻ:

| Việc cần làm | Công cụ thường dùng | Dùng gì trong repo này |
|---|---|---|
| Chạy SQL, xem bảng, xem dữ liệu | DBeaver, pgAdmin | Database tool window của PyCharm |
| Soạn và sửa file `.sql`, `.md` | VS Code | Trình soạn thảo của PyCharm |
| Commit, pull, push Git | VS Code, dòng lệnh | Menu Git của PyCharm |

Ngoài ra cần **Docker Desktop** để chạy PostgreSQL và mock API.

## Cấu trúc thư mục

```
de-lab/
├── docker-compose.yml          # PostgreSQL 16 và mock API
├── .env.example                # mẫu biến môi trường (thông tin kết nối)
├── labs/session_01.md          # đề bài Lab 1
├── docs/
│   ├── business_requirements.md  # yêu cầu nghiệp vụ và KPI
│   ├── data_contract.md          # quy ước id, thời gian, tiền, enum
│   └── evidence/                 # ảnh bằng chứng chạy lab
├── database/
│   └── ecommerce_oltp.dbml     # ERD tự thiết kế (xem database/README.md)
└── sql/student/
    └── 01_create_oltp.sql      # DDL cần hoàn thiện ở Lab 1
```

## Chuẩn bị môi trường

### 1. Lấy code về máy

Trong PyCharm: **Get from VCS** (hoặc **File → New → Project from Version Control**),
dán URL `https://github.com/salahaddjn/de-lab.git`, chọn thư mục rồi bấm **Clone**.

Nếu đã có sẵn thư mục repo trên máy: mở thư mục đó trong PyCharm rồi vào
**Git → Pull...**. Mỗi lần ngồi vào một máy, nên pull trước khi làm.

### 2. Tạo file `.env`

Sao chép `.env.example` thành `.env` (cùng thư mục). Giá trị mặc định:

```
POSTGRES_DB=ecommerce
POSTGRES_USER=de_user
POSTGRES_PASSWORD=de_password
POSTGRES_HOST=localhost
POSTGRES_PORT=5432
```

### 3. Chạy PostgreSQL

Mở Docker Desktop, chờ nó khởi động xong, rồi chạy trong terminal của PyCharm:

```
docker compose up -d postgres
docker compose ps
```

Container tên `ecommerce-postgres` ở trạng thái `running` (hoặc `healthy`) là sẵn sàng.

### 4. Kết nối PostgreSQL trong PyCharm

1. Mở tab **Database** (thanh bên phải), bấm **+ → Data Source → PostgreSQL**.
2. Điền thông tin:

   | Ô | Giá trị |
   |---|---|
   | Host | `localhost` |
   | Port | `5432` |
   | User | `de_user` |
   | Password | `de_password` |
   | Database | `ecommerce` |

3. Nếu PyCharm báo thiếu driver, bấm **Download missing driver files**.
4. Bấm **Test Connection**. Thành công thì bấm **OK**.

## Làm Lab 1

1. Đọc `docs/business_requirements.md` và `docs/data_contract.md`.
2. Vẽ ERD trên dbdiagram.io, lưu thành `database/ecommerce_oltp.dbml`.
3. Hoàn thiện `sql/student/01_create_oltp.sql`: schema `core`, 6 bảng
   (`categories`, `customers`, `products`, `orders`, `order_items`, `payments`),
   PK, FK, UNIQUE, CHECK và các index cần thiết. Không nạp seed data.
4. Chạy script trong PyCharm (mở file, chọn đúng data source `ecommerce`, bấm
   nút chạy hoặc `Ctrl+Enter`). Script phải chạy lại được nhiều lần mà không lỗi.
5. Kiểm tra bằng SQL: có đúng 6 bảng trong schema `core`, các quan hệ FK đúng,
   và một bản ghi sai bị constraint từ chối. Chụp ảnh bằng chứng vào `docs/evidence/`.

## Quy trình Git

- Trước khi bắt đầu làm: **Git → Pull...**
- Làm xong một phần: **Git → Commit...** (viết message ngắn, rõ việc đã làm), rồi **Git → Push...**
- Không commit file `.env` (đã nằm trong `.gitignore`).

## Dừng môi trường

```
docker compose down
```

Lệnh này dừng container nhưng giữ lại dữ liệu. Chỉ thêm `-v` khi muốn xóa sạch database.
