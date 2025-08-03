import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fablefit/models/user_photo.dart';
import 'package:fablefit/models/clothing_item.dart';
import 'package:fablefit/models/try_on_result.dart';
import 'package:fablefit/models/user_profile.dart';

class StorageService {
  static const String _userPhotosKey = 'user_photos';
  static const String _clothingItemsKey = 'clothing_items';
  static const String _tryOnResultsKey = 'try_on_results';
  static const String _userProfileKey = 'user_profile';

  static Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  // User Photos
  static Future<List<UserPhoto>> getUserPhotos() async {
    final prefs = await _prefs;
    final String? photosJson = prefs.getString(_userPhotosKey);
    if (photosJson == null) return [];
    
    final List<dynamic> photosList = json.decode(photosJson);
    return photosList.map((json) => UserPhoto.fromJson(json)).toList();
  }

  static Future<void> saveUserPhoto(UserPhoto photo) async {
    final photos = await getUserPhotos();
    photos.add(photo);
    await _saveUserPhotos(photos);
  }

  static Future<void> _saveUserPhotos(List<UserPhoto> photos) async {
    final prefs = await _prefs;
    final String photosJson = json.encode(photos.map((photo) => photo.toJson()).toList());
    await prefs.setString(_userPhotosKey, photosJson);
  }

  // Clothing Items
  static Future<List<ClothingItem>> getClothingItems() async {
    final prefs = await _prefs;
    final String? itemsJson = prefs.getString(_clothingItemsKey);
    if (itemsJson == null) return [];
    
    final List<dynamic> itemsList = json.decode(itemsJson);
    return itemsList.map((json) => ClothingItem.fromJson(json)).toList();
  }

  static Future<void> saveClothingItem(ClothingItem item) async {
    final items = await getClothingItems();
    items.add(item);
    await _saveClothingItems(items);
  }

  static Future<void> _saveClothingItems(List<ClothingItem> items) async {
    final prefs = await _prefs;
    final String itemsJson = json.encode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_clothingItemsKey, itemsJson);
  }

  // Try-On Results
  static Future<List<TryOnResult>> getTryOnResults() async {
    final prefs = await _prefs;
    final String? resultsJson = prefs.getString(_tryOnResultsKey);
    if (resultsJson == null) return [];
    
    final List<dynamic> resultsList = json.decode(resultsJson);
    return resultsList.map((json) => TryOnResult.fromJson(json)).toList();
  }

  static Future<void> saveTryOnResult(TryOnResult result) async {
    final results = await getTryOnResults();
    results.add(result);
    await _saveTryOnResults(results);
  }

  static Future<void> updateTryOnResult(TryOnResult updatedResult) async {
    final results = await getTryOnResults();
    final index = results.indexWhere((result) => result.id == updatedResult.id);
    if (index != -1) {
      results[index] = updatedResult;
      await _saveTryOnResults(results);
    }
  }

  static Future<void> _saveTryOnResults(List<TryOnResult> results) async {
    final prefs = await _prefs;
    final String resultsJson = json.encode(results.map((result) => result.toJson()).toList());
    await prefs.setString(_tryOnResultsKey, resultsJson);
  }

  // User Profile
  static Future<UserProfile?> getUserProfile() async {
    final prefs = await _prefs;
    final String? profileJson = prefs.getString(_userProfileKey);
    if (profileJson == null) return null;
    
    return UserProfile.fromJson(json.decode(profileJson));
  }

  static Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await _prefs;
    final String profileJson = json.encode(profile.toJson());
    await prefs.setString(_userProfileKey, profileJson);
  }

  // Initialize with sample data
  static Future<void> initializeSampleData() async {
    final clothingItems = await getClothingItems();
    if (clothingItems.isEmpty) {
      await _createSampleClothingItems();
    }
  }

  static Future<void> _createSampleClothingItems() async {
    final sampleItems = [
      ClothingItem(
        id: '1',
        name: 'Summer Floral Dress',
        category: 'Dresses',
        imagePath: 'https://pixabay.com/get/g793a90388af5b125004bf292a068af75e3a28bef2eec609077597787bc7908b559313293e3073e83aef63407926fc98b022947011f6e0e5dbb3e4a8b66bd51f6_1280.jpg',
        brand: 'StyleCo',
        price: 79.99,
        size: 'M',
        color: 'Floral',
        createdAt: DateTime.now(),
      ),
      ClothingItem(
        id: '2',
        name: 'Classic Denim Jacket',
        category: 'Jackets',
        imagePath: 'https://pixabay.com/get/g95ca676089f15395010967259f6aa6fe31fc002ff94a9cb360925278dbd4843ba26ba040677b0fb93715a75c325e4d4297355caec8e4a6a1a5bf49c3db337b00_1280.jpg',
        brand: 'DenimWorks',
        price: 89.99,
        size: 'L',
        color: 'Blue',
        createdAt: DateTime.now(),
      ),
      ClothingItem(
        id: '3',
        name: 'Elegant Evening Gown',
        category: 'Dresses',
        imagePath: 'https://pixabay.com/get/g3f12c4fffa00248c5b6c5dba269157049e77215d6d42df79a03f87827016555daf3813fe6d59716d8502ea646897dbc6a5ad25ddb700c193e155432eeed45aad_1280.jpg',
        brand: 'Elegance',
        price: 199.99,
        size: 'S',
        color: 'Black',
        createdAt: DateTime.now(),
      ),
      ClothingItem(
        id: '4',
        name: 'Casual Cotton T-Shirt',
        category: 'Tops',
        imagePath: 'https://pixabay.com/get/ga8dfae6be27ecf7f28d16f82fd1e9ea58f387a9cd9307c62313f4963f1cf417c5423f9ec84d50efee3c459484ff999ba9d61115f2b330e640ed07b641c4928ef_1280.jpg',
        brand: 'ComfortWear',
        price: 29.99,
        size: 'M',
        color: 'White',
        createdAt: DateTime.now(),
      ),
      ClothingItem(
        id: '5',
        name: 'Professional Business Suit',
        category: 'Suits',
        imagePath: 'https://pixabay.com/get/g504b0666002044f53fe92d658e0a3d504fd6839c27dcc888b990762093f0a5c761cf9b10a70db5ffe08c07b3350b79027ab5ce8f974210069b225c6cb94b4324_1280.jpg',
        brand: 'Executive',
        price: 299.99,
        size: 'L',
        color: 'Navy Blue',
        createdAt: DateTime.now(),
      ),
      ClothingItem(
        id: '6',
        name: 'Warm Winter Coat',
        category: 'Coats',
        imagePath: 'https://pixabay.com/get/gd909894176b99da482b1d3dde3b72742be91e5b9006d3a64871d86ed5dd448fa5c7b21dbc7223a2fbe9c6f5a22310e6529e69afbdc1a50e032093ea04847c541_1280.jpg',
        brand: 'WarmWear',
        price: 149.99,
        size: 'M',
        color: 'Black',
        createdAt: DateTime.now(),
      ),
    ];

    for (final item in sampleItems) {
      await saveClothingItem(item);
    }
  }
}