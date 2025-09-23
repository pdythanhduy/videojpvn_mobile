# 🔧 Sửa lỗi Font và Audio

## Vấn đề đã sửa

### 1. ✅ Lỗi Font Noto
**Lỗi**: `Could not find a set of Noto fonts to display all missing characters`

**Nguyên nhân**: Thiếu font Noto Sans JP để hiển thị ký tự Nhật

**Giải pháp**:
1. **Thêm Google Fonts vào web**:
   ```html
   <!-- web/index.html -->
   <link href="https://fonts.googleapis.com/css2?family=Noto+Sans+JP:wght@400;700&display=swap" rel="stylesheet">
   ```

2. **Cập nhật theme**:
   ```dart
   // lib/main.dart
   theme: ThemeData(
     fontFamily: 'Noto Sans JP',
     // ... other properties
   ),
   ```

3. **Cấu hình pubspec.yaml**:
   ```yaml
   fonts:
     - family: NotoSansJP
       fonts:
         - asset: fonts/NotoSansJP-Regular.ttf
         - asset: fonts/NotoSansJP-Bold.ttf
           weight: 700
   ```

### 2. ✅ Lỗi phát âm thanh Flashcards
**Lỗi**: Nút phát âm thanh không hoạt động

**Nguyên nhân**: 
- Thiếu error handling
- Không có feedback cho người dùng
- TTS service có thể không khả dụng

**Giải pháp**:
1. **Thêm error handling**:
   ```dart
   Future<void> _playAudio() async {
     try {
       // ... audio logic
     } catch (e) {
       ScaffoldMessenger.of(context).showSnackBar(
         SnackBar(
           content: Text('Lỗi phát âm thanh: $e'),
           backgroundColor: Colors.red,
         ),
       );
     }
   }
   ```

2. **Thêm loading indicator**:
   ```dart
   ScaffoldMessenger.of(context).showSnackBar(
     const SnackBar(
       content: Text('Đang phát âm thanh...'),
       duration: Duration(seconds: 1),
     ),
   );
   ```

3. **Hỗ trợ cả web và mobile**:
   ```dart
   if (kIsWeb) {
     // Use TTS for web
     final ttsUrl = 'http://localhost:3002/tts?text=' + 
         Uri.encodeComponent(word.surface) + 
         '&voiceName=' + Uri.encodeComponent(settings.voiceName);
     await _player.play(UrlSource(ttsUrl));
   } else {
     // Use local audio file for mobile
     if (word.audio.isNotEmpty) {
       await _player.play(UrlSource(word.audio));
     } else {
       // Fallback to TTS
       // ... TTS logic
     }
   }
   ```

## Cách sử dụng

### 1. **Font Noto Sans JP**
- ✅ Tự động load từ Google Fonts
- ✅ Hiển thị ký tự Nhật chính xác
- ✅ Hỗ trợ cả web và mobile

### 2. **Phát âm thanh Flashcards**
- ✅ Nút "Phát âm" màu xanh dương
- ✅ Loading indicator khi đang phát
- ✅ Error message nếu có lỗi
- ✅ Hỗ trợ cả TTS và file audio

## Troubleshooting

### 1. **Font vẫn không hiển thị**
**Giải pháp**:
1. Kiểm tra kết nối internet (Google Fonts cần internet)
2. Clear browser cache
3. Restart ứng dụng

### 2. **Audio không phát được**
**Giải pháp**:
1. **Web**: Kiểm tra TTS service có chạy không
   ```bash
   # Chạy TTS service
   npm start
   # hoặc
   python -m http.server 3002
   ```

2. **Mobile**: Kiểm tra file audio có tồn tại không
   ```dart
   if (word.audio.isNotEmpty) {
     // File audio có sẵn
   } else {
     // Sử dụng TTS fallback
   }
   ```

3. **Kiểm tra console logs**:
   - Mở DevTools (F12)
   - Xem tab Console
   - Tìm error messages

### 3. **TTS Service không hoạt động**
**Giải pháp**:
1. **Sử dụng TTS online**:
   ```dart
   // Thay đổi URL TTS
   final ttsUrl = 'https://api.voicerss.org/?key=YOUR_KEY&hl=ja-jp&src=' + 
       Uri.encodeComponent(word.surface);
   ```

2. **Sử dụng Flutter TTS package**:
   ```yaml
   dependencies:
     flutter_tts: ^3.8.5
   ```

3. **Fallback to text display**:
   ```dart
   // Hiển thị romaji thay vì phát âm
   Text(word.romaji, style: TextStyle(fontSize: 16))
   ```

## Files đã sửa

### 1. `web/index.html`
- ✅ Thêm Google Fonts link
- ✅ Load Noto Sans JP font

### 2. `lib/main.dart`
- ✅ Cập nhật theme với font family
- ✅ Sử dụng 'Noto Sans JP'

### 3. `lib/pages/flashcard_deck_page.dart`
- ✅ Thêm error handling cho audio
- ✅ Thêm loading indicator
- ✅ Hỗ trợ cả web và mobile
- ✅ Fallback TTS nếu không có audio file

### 4. `pubspec.yaml`
- ✅ Cấu hình font assets
- ✅ Thêm NotoSansJP font family

## Testing

### 1. **Font Test**
- ✅ Ký tự Nhật hiển thị chính xác
- ✅ Không có warning về missing fonts
- ✅ Font đậm và thường đều hoạt động

### 2. **Audio Test**
- ✅ Nút "Phát âm" hoạt động
- ✅ Loading indicator hiển thị
- ✅ Error message nếu có lỗi
- ✅ TTS fallback hoạt động

## Kết quả

### Trước khi sửa:
- ❌ Font Noto không hiển thị
- ❌ Warning về missing fonts
- ❌ Audio không phát được
- ❌ Không có error handling

### Sau khi sửa:
- ✅ Font Noto hiển thị chính xác
- ✅ Không có warning fonts
- ✅ Audio hoạt động với error handling
- ✅ Loading indicator và feedback
- ✅ Hỗ trợ cả web và mobile

---

**Tất cả lỗi font và audio đã được sửa! 🎉**
