# Project Rules: SnapSpend (Flutter Expense Tracker + AI Receipt Scanner)

## Tech Stack
- Framework: Flutter (Latest stable, Material 3, Null-safety).
- State Management: flutter_bloc (ưu tiên Cubit cho các màn hình đơn giản, dùng Equatable cho State).
- Navigation: go_router.
- Backend: supabase_flutter (Auth, Postgres Database, Edge Functions).
- Local DI: get_it.
- Charts: fl_chart.
- Image Picking: image_picker.

## Architecture & Coding Standards
1. Tuân thủ nghiêm ngặt cấu trúc Feature-first trong `lib/features/<feature_name>/`:
    - `data/`: Models (fromJson/toJson) và Repositories (gọi Supabase/API).
    - `cubit/`: Chứa State và Cubit. Tuyệt đối không viết logic gọi API trực tiếp trong UI.
    - `presentation/`: Chứa `pages/` và `widgets/`.
2. Tách nhỏ Widget: Không để một file UI dài quá 200 dòng. Tách các thành phần con thành StatelessWidget riêng thay vì dùng hàm trả về Widget.
3. Không dùng API đã deprecated (ví dụ: dùng `Color.withValues(alpha: ...)` thay vì `withOpacity`).
4. Luôn xử lý đủ 4 trạng thái trên UI: Initial, Loading, Success (kèm Empty state nếu danh sách rỗng), và Error (hiển thị thông báo lỗi rõ ràng bằng tiếng Việt).
5. Bảo mật: Không bao giờ hardcode API Key trong code. Luôn đọc từ biến môi trường (`--dart-define` hoặc `.env`).

## Workflow
- Sau khi tạo hoặc sửa code, luôn đề xuất chạy `flutter analyze` để kiểm tra lỗi cú pháp và cảnh báo.
- Giao diện người dùng (UI text) sử dụng tiếng Việt, định dạng tiền tệ mặc định là VNĐ (ví dụ: 150.000 ₫).