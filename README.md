# Sổ Kho Xuất Hàng

Trang web nhập – tồn – xuất kho chuối (xuất khẩu + nội địa), tự phân bổ hàng theo ngày đóng gói cũ nhất (FIFO), tạo Phiếu yêu cầu xuất hàng, báo cáo nhập kho theo tuần. Dùng nhiều máy, có đăng nhập và phân quyền Admin/User.

## Cài đặt (làm 1 lần)
1. Tạo project miễn phí tại https://supabase.com.
2. Vào **SQL Editor**, dán toàn bộ `supabase_setup.sql`, bấm **Run**.
3. Vào **Project Settings → API**, copy **Project URL** và **anon public key**.
4. Mở `index.html`, tìm 2 dòng và dán vào:
   `var SUPABASE_URL="";` và `var SUPABASE_ANON_KEY="";`
   (anon key được phép để công khai, quyền được kiểm soát bằng RLS trong file SQL.)
5. Đưa `index.html` lên GitHub → **Settings → Pages** → chọn nhánh `main`, thư mục root.
6. Vào **Authentication → URL Configuration**, đặt **Site URL** là địa chỉ GitHub Pages của bạn.
7. Mở trang, bấm **Đăng ký**. **Tài khoản đầu tiên tự là Admin**, các tài khoản sau là User (chỉ xem). Admin vào tab **Quản lý** để cấp/gỡ quyền Admin.

Muốn đăng ký không cần xác nhận email: **Authentication → Providers → Email → tắt Confirm email**.

## Lưu ý
- Để trống 2 biến Supabase thì trang chạy chế độ cũ, lưu trong trình duyệt.
- Quyền User chỉ xem được ép ở cả giao diện lẫn cơ sở dữ liệu (RLS).
- Toàn bộ dữ liệu là 1 bản ghi JSON; 2 Admin sửa cùng lúc thì người lưu sau sẽ được báo và trang tải lại bản mới.
- Ngày đóng gói nào đã xuất hết hàng sẽ tự xóa chi tiết lô (giữ số tổng nhập để báo cáo tuần).
- Nên bấm **Sao lưu** (tab Sao lưu) định kỳ.
- Bản xem trước trên claude.ai không kết nối được Supabase; chỉ bản GitHub Pages dùng được đám mây.
