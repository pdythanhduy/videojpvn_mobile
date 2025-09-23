import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/favorite_item.dart';

class FavoritesService {
  static const String _favoritesKey = 'favorites';
  
  // Lấy danh sách yêu thích
  Future<List<FavoriteItem>> getFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];
      
      return favoritesJson
          .map((json) => FavoriteItem.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      return [];
    }
  }

  // Thêm vào yêu thích
  Future<bool> addToFavorites(FavoriteItem item) async {
    try {
      final favorites = await getFavorites();
      
      // Kiểm tra xem đã tồn tại chưa
      if (favorites.any((fav) => fav.id == item.id)) {
        return false; // Đã tồn tại
      }
      
      favorites.add(item);
      await _saveFavorites(favorites);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Xóa khỏi yêu thích
  Future<bool> removeFromFavorites(String id) async {
    try {
      final favorites = await getFavorites();
      favorites.removeWhere((fav) => fav.id == id);
      await _saveFavorites(favorites);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Kiểm tra có trong yêu thích không
  Future<bool> isFavorite(String id) async {
    try {
      final favorites = await getFavorites();
      return favorites.any((fav) => fav.id == id);
    } catch (e) {
      return false;
    }
  }

  // Lưu danh sách yêu thích
  Future<void> _saveFavorites(List<FavoriteItem> favorites) async {
    final prefs = await SharedPreferences.getInstance();
    final favoritesJson = favorites
        .map((item) => jsonEncode(item.toJson()))
        .toList();
    
    await prefs.setStringList(_favoritesKey, favoritesJson);
  }

  // Lấy yêu thích theo loại
  Future<List<FavoriteItem>> getFavoritesByType(String type) async {
    try {
      final favorites = await getFavorites();
      return favorites.where((fav) => fav.type == type).toList();
    } catch (e) {
      return [];
    }
  }

  // Lấy yêu thích theo cấp độ
  Future<List<FavoriteItem>> getFavoritesByLevel(String level) async {
    try {
      final favorites = await getFavorites();
      return favorites.where((fav) => fav.level == level).toList();
    } catch (e) {
      return [];
    }
  }

  // Lấy yêu thích theo chủ đề
  Future<List<FavoriteItem>> getFavoritesByTopic(String topicId) async {
    try {
      final favorites = await getFavorites();
      return favorites.where((fav) => fav.topicId == topicId).toList();
    } catch (e) {
      return [];
    }
  }

  // Xóa tất cả yêu thích
  Future<bool> clearAllFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_favoritesKey);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Lấy số lượng yêu thích
  Future<int> getFavoritesCount() async {
    try {
      final favorites = await getFavorites();
      return favorites.length;
    } catch (e) {
      return 0;
    }
  }
}
