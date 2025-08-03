import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;

class ImageService {
  static final ImagePicker _picker = ImagePicker();

  static Future<String?> pickImageFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image == null) return null;
      
      return await _saveImageToLocalStorage(image);
    } catch (e) {
      print('Error picking image from gallery: $e');
      return null;
    }
  }

  static Future<String?> pickImageFromCamera() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.camera);
      if (image == null) return null;
      
      return await _saveImageToLocalStorage(image);
    } catch (e) {
      print('Error taking photo: $e');
      return null;
    }
  }

  static Future<String> _saveImageToLocalStorage(XFile image) async {
    final Directory appDir = await getApplicationDocumentsDirectory();
    final String fileName = '${DateTime.now().millisecondsSinceEpoch}${path.extension(image.path)}';
    final String localPath = path.join(appDir.path, 'images', fileName);
    
    final Directory imageDir = Directory(path.dirname(localPath));
    if (!await imageDir.exists()) {
      await imageDir.create(recursive: true);
    }
    
    final File localFile = File(localPath);
    await localFile.writeAsBytes(await image.readAsBytes());
    
    return localPath;
  }

  static Future<void> deleteImage(String imagePath) async {
    try {
      final File file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      print('Error deleting image: $e');
    }
  }

  static bool isValidImagePath(String imagePath) {
    return imagePath.isNotEmpty && (
      imagePath.startsWith('assets/') ||
      File(imagePath).existsSync()
    );
  }
}