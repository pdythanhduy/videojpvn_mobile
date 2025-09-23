# 🎨 Hướng dẫn sử dụng Font Noto Sans JP

## ✅ Cách hoạt động hiện tại

### **Web (Chrome)**
- ✅ Sử dụng Google Fonts CDN
- ✅ Tự động load font Noto Sans JP
- ✅ Không cần file font local
- ✅ Hiển thị ký tự Nhật chính xác

### **Mobile (Android/iOS)**
- ✅ Sử dụng font system mặc định
- ✅ Fallback về font có sẵn
- ✅ Vẫn hiển thị ký tự Nhật

## 🔧 Cấu hình hiện tại

### 1. **web/index.html**
```html
<!-- Google Fonts - Noto Sans JP -->
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;700&display=swap" rel="stylesheet">
```

### 2. **lib/main.dart**
```dart
theme: ThemeData(
  fontFamily: 'Noto Sans JP',
  // ... other properties
),
```

### 3. **pubspec.yaml**
```yaml
# Fonts đã được comment để tránh lỗi
# fonts:
#   - family: NotoSansJP
#     fonts:
#       - asset: fonts/NotoSansJP-Regular.ttf
#       - asset: fonts/NotoSansJP-Bold.ttf
#         weight: 700
```

## 🚀 Cách sử dụng

### **Cho Web**
1. Mở ứng dụng trên Chrome
2. Font Noto Sans JP tự động load
3. Ký tự Nhật hiển thị chính xác

### **Cho Mobile**
1. Build và chạy trên thiết bị
2. Font system sẽ hiển thị ký tự Nhật
3. Nếu cần font Noto, có thể thêm file font

## 📱 Nếu muốn thêm font cho Mobile

### **Bước 1: Tải font Noto Sans JP**
1. Truy cập: https://fonts.google.com/noto/specimen/Noto+Sans+JP
2. Click "Download family"
3. Giải nén file zip
4. Copy 2 file font vào thư mục `fonts/`:
   - `NotoSansJP-Regular.ttf`
   - `NotoSansJP-Bold.ttf`

### **Bước 2: Cấu hình pubspec.yaml**
```yaml
fonts:
  - family: NotoSansJP
    fonts:
      - asset: fonts/NotoSansJP-Regular.ttf
      - asset: fonts/NotoSansJP-Bold.ttf
        weight: 700
```

### **Bước 3: Cập nhật theme**
```dart
theme: ThemeData(
  fontFamily: 'NotoSansJP', // Sử dụng font local
  // ... other properties
),
```

## 🔍 Troubleshooting

### **Lỗi: "unable to locate asset entry"**
**Nguyên nhân**: File font không tồn tại
**Giải pháp**: Comment font section trong pubspec.yaml

### **Font không hiển thị trên Web**
**Nguyên nhân**: Không có internet hoặc Google Fonts bị chặn
**Giải pháp**: 
1. Kiểm tra kết nối internet
2. Clear browser cache
3. Thử browser khác

### **Font không hiển thị trên Mobile**
**Nguyên nhân**: Thiếu font Noto Sans JP
**Giải pháp**:
1. Thêm file font local (như hướng dẫn trên)
2. Hoặc sử dụng font system mặc định

## 🎯 Kết quả mong đợi

### **Web**
- ✅ Ký tự Nhật hiển thị chính xác
- ✅ Font Noto Sans JP đẹp và rõ ràng
- ✅ Không có warning về missing fonts

### **Mobile**
- ✅ Ký tự Nhật hiển thị được
- ✅ Font system hoặc Noto Sans JP
- ✅ Ứng dụng chạy mượt mà

## 📝 Lưu ý

1. **Web**: Sử dụng Google Fonts CDN (khuyến nghị)
2. **Mobile**: Có thể dùng font system hoặc thêm file font
3. **Performance**: Google Fonts nhanh hơn file font local
4. **Offline**: File font local hoạt động offline

---

**Font Noto Sans JP đã được cấu hình đúng cách! 🎌**
