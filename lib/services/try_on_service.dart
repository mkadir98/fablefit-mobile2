import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:fablefit/models/try_on_result.dart';
import 'package:fablefit/models/user_photo.dart';
import 'package:fablefit/models/clothing_item.dart';
import 'package:fablefit/services/storage_service.dart';

class TryOnService {
  static Future<TryOnResult?> processVirtualTryOn(
    UserPhoto userPhoto,
    ClothingItem clothingItem,
  ) async {
    try {
      // Simulate processing time
      await Future.delayed(const Duration(seconds: 2));
      
      // Create a composite image (simulation)
      final String resultImagePath = await _createCompositeImage(
        userPhoto.imagePath,
        clothingItem.imagePath,
      );
      
      final result = TryOnResult(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userPhotoId: userPhoto.id,
        clothingItemId: clothingItem.id,
        resultImagePath: resultImagePath,
        createdAt: DateTime.now(),
      );
      
      await StorageService.saveTryOnResult(result);
      return result;
    } catch (e) {
      print('Error processing virtual try-on: $e');
      return null;
    }
  }

  static Future<String> _createCompositeImage(
    String userImagePath,
    String clothingImagePath,
  ) async {
    // In a real app, this would use ML models to composite the images
    // For now, we'll simulate by copying the user image as the result
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String fileName = '${DateTime.now().millisecondsSinceEpoch}_tryon.jpg';
    final String resultPath = path.join(appDir.path, 'try_on_results', fileName);
    
    final Directory resultDir = Directory(path.dirname(resultPath));
    if (!await resultDir.exists()) {
      await resultDir.create(recursive: true);
    }
    
    // Copy user image as simulation result
    if (userImagePath.startsWith('assets/')) {
      // For asset images, we'll use the clothing image as result
      if (clothingImagePath.startsWith('assets/')) {
        // Both are assets, create a placeholder
        final File resultFile = File(resultPath);
        await resultFile.writeAsString('placeholder_result_image');
        return resultPath;
      } else {
        final File clothingFile = File(clothingImagePath);
        await clothingFile.copy(resultPath);
      }
    } else {
      final File userFile = File(userImagePath);
      await userFile.copy(resultPath);
    }
    
    return resultPath;
  }

  static Future<Widget> buildTryOnWidget({
    required String userImagePath,
    required String clothingImagePath,
    required double width,
    required double height,
  }) async {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade200,
      ),
      child: Stack(
        children: [
          // User image as background
          _buildImageWidget(userImagePath, width, height),
          // Clothing overlay (simplified simulation)
          Positioned(
            top: height * 0.3,
            left: width * 0.2,
            child: Container(
              width: width * 0.6,
              height: height * 0.4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white.withValues(alpha: 0.8),
              ),
              child: _buildImageWidget(clothingImagePath, width * 0.6, height * 0.4),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildImageWidget(String imagePath, double width, double height) {
    if (imagePath.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.asset(
          imagePath,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: width,
            height: height,
            color: Colors.grey.shade300,
            child: const Icon(Icons.image, size: 50, color: Colors.grey),
          ),
        ),
      );
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(imagePath),
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: width,
            height: height,
            color: Colors.grey.shade300,
            child: const Icon(Icons.image, size: 50, color: Colors.grey),
          ),
        ),
      );
    }
  }
}