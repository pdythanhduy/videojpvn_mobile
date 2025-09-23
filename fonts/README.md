# Fonts Directory

## Noto Sans JP Fonts

Để sử dụng font Noto Sans JP, hãy tải các file font sau:

1. **NotoSansJP-Regular.ttf** - Font thường
2. **NotoSansJP-Bold.ttf** - Font đậm

### Cách tải font:

1. Truy cập: https://fonts.google.com/noto/specimen/Noto+Sans+JP
2. Click "Download family"
3. Giải nén file zip
4. Copy 2 file font vào thư mục này:
   - `NotoSansJP-Regular.ttf`
   - `NotoSansJP-Bold.ttf`

### Hoặc sử dụng Google Fonts API:

Thêm vào `web/index.html`:
```html
<link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;700&display=swap" rel="stylesheet">
```

Và cập nhật theme trong `main.dart`:
```dart
theme: ThemeData(
  fontFamily: 'Noto Sans JP',
  // ... other theme properties
),
```
