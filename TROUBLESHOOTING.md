# Troubleshooting Guide - Ứng dụng học tiếng Nhật

## Lỗi thường gặp và cách khắc phục

### 1. Lỗi Positioned Widget
**Lỗi**: `Incorrect use of ParentDataWidget. The Positioned widget has the wrong ancestor RenderObjectWidget.`

**Nguyên nhân**: `Positioned` widget được đặt bên trong `Row` thay vì `Stack`.

**Cách khắc phục**: Đã sửa trong `listening_item.dart` bằng cách wrap `Row` trong `Stack`.

### 2. Lỗi Asset không tìm thấy
**Lỗi**: `Error while trying to load an asset: Flutter Web engine failed to fetch "assets/assets/data/topics/greetings-n5.json".`

**Nguyên nhân**: Đường dẫn asset bị trùng lặp `assets/assets/`.

**Cách khắc phục**: 
- Kiểm tra `pubspec.yaml` có đúng đường dẫn `assets/data/topics/`
- Đảm bảo code sử dụng đường dẫn `assets/data/topics/` (không có `assets` trùng lặp)

### 3. Lỗi Font không hiển thị
**Lỗi**: `Could not find a set of Noto fonts to display all missing characters.`

**Cách khắc phục**: Thêm font Noto vào `pubspec.yaml`:
```yaml
flutter:
  fonts:
    - family: Noto
      fonts:
        - asset: fonts/NotoSansJP-Regular.ttf
        - asset: fonts/NotoSansJP-Bold.ttf
          weight: 700
```

### 4. Lỗi Hot Reload không hoạt động
**Cách khắc phục**:
1. Nhấn `R` để hot restart
2. Nhấn `r` để hot reload
3. Restart ứng dụng nếu cần

### 5. Lỗi Animation không mượt
**Cách khắc phục**:
1. Kiểm tra `AnimationController` có được dispose đúng cách
2. Đảm bảo `vsync` được set đúng
3. Kiểm tra `TickerProviderStateMixin` được implement

## Cấu trúc dự án

### Files chính
```
lib/
├── main.dart                          # Entry point
├── models/
│   ├── topic_models.dart              # Models cho topics
│   └── topic_progress.dart            # Model cho progress
├── widgets/
│   ├── topic_card.dart                # Card component cho flashcards
│   └── listening_item.dart            # Item component cho luyện nghe
├── screens/
│   ├── flashcard_grid_screen.dart     # Màn hình flashcards
│   └── listening_list_screen.dart     # Màn hình luyện nghe
├── pages/
│   ├── topic_grid_page.dart           # Trang chủ topics
│   ├── flashcard_deck_page.dart       # Trang học flashcards
│   └── topic_detail_page.dart         # Trang chi tiết topic
└── data/
    └── topics_repository.dart         # Repository cho topics
```

### Assets
```
assets/
└── data/
    └── topics/
        ├── index.json                 # Danh sách tất cả topics
        ├── greetings-n5.json          # Topic chào hỏi N5
        ├── family-n5.json             # Topic gia đình N5
        └── ...                        # Các topics khác
```

## Cách chạy ứng dụng

### 1. Cài đặt dependencies
```bash
flutter pub get
```

### 2. Chạy trên web
```bash
flutter run -d chrome
```

### 3. Chạy trên mobile
```bash
flutter run
```

### 4. Build cho production
```bash
flutter build web
flutter build apk
```

## Debug Tips

### 1. Sử dụng Flutter Inspector
- Mở DevTools trong browser
- Sử dụng Flutter Inspector để debug UI
- Kiểm tra widget tree và properties

### 2. Console Logs
- Sử dụng `print()` để debug
- Kiểm tra console trong browser DevTools
- Sử dụng `debugPrint()` cho Flutter logs

### 3. Hot Reload
- Nhấn `r` để hot reload
- Nhấn `R` để hot restart
- Sử dụng `q` để quit

### 4. State Management
- Kiểm tra state có được update đúng không
- Sử dụng `setState()` khi cần
- Kiểm tra `Provider` context

## Performance Tips

### 1. Animation
- Sử dụng `SingleTickerProviderStateMixin` cho single animation
- Sử dụng `TickerProviderStateMixin` cho multiple animations
- Dispose `AnimationController` đúng cách

### 2. Memory Management
- Dispose controllers và listeners
- Sử dụng `const` constructors khi có thể
- Tránh tạo objects không cần thiết trong build method

### 3. Widget Optimization
- Sử dụng `const` widgets
- Tránh rebuild không cần thiết
- Sử dụng `ListView.builder` cho danh sách lớn

## Common Issues

### 1. Cards không hiển thị
- Kiểm tra dữ liệu topics có được load không
- Kiểm tra filter logic
- Kiểm tra GridView/ListView configuration

### 2. Animation không hoạt động
- Kiểm tra `AnimationController` initialization
- Kiểm tra `vsync` parameter
- Kiểm tra animation duration và curve

### 3. Progress không cập nhật
- Kiểm tra callback function
- Kiểm tra state management
- Kiểm tra `setState()` calls

### 4. Navigation lỗi
- Kiểm tra route configuration
- Kiểm tra context availability
- Kiểm tra widget lifecycle

## Testing

### 1. Unit Tests
```bash
flutter test
```

### 2. Widget Tests
```bash
flutter test test/widget_test.dart
```

### 3. Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## Deployment

### 1. Web
```bash
flutter build web
# Deploy to hosting service
```

### 2. Android
```bash
flutter build apk --release
# Install APK on device
```

### 3. iOS
```bash
flutter build ios --release
# Deploy via Xcode
```

## Support

Nếu gặp vấn đề khác, hãy:
1. Kiểm tra Flutter documentation
2. Tìm kiếm trên Stack Overflow
3. Kiểm tra GitHub issues
4. Liên hệ support team

## Changelog

### Version 1.0.0
- ✅ Refactor UI cho Flashcards và Luyện nghe
- ✅ Thêm flip animation cho flashcards
- ✅ Thêm pulse animation cho luyện nghe
- ✅ Thêm progress tracking
- ✅ Thêm responsive design
- ✅ Sửa lỗi Positioned widget
- ✅ Cải thiện performance
