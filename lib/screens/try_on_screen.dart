import 'package:flutter/material.dart';
import 'package:fablefit/models/clothing_item.dart';
import 'package:fablefit/models/user_photo.dart';
import 'package:fablefit/models/try_on_result.dart';
import 'package:fablefit/services/storage_service.dart';
import 'package:fablefit/services/try_on_service.dart';
import 'package:fablefit/widgets/image_picker_widget.dart';
import 'package:fablefit/widgets/clothing_card.dart';

class TryOnScreen extends StatefulWidget {
  const TryOnScreen({super.key});

  @override
  State<TryOnScreen> createState() => _TryOnScreenState();
}

class _TryOnScreenState extends State<TryOnScreen> {
  String? _selectedUserImagePath;
  ClothingItem? _selectedClothingItem;
  List<ClothingItem> _clothingItems = [];
  List<UserPhoto> _userPhotos = [];
  bool _isLoading = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    await StorageService.initializeSampleData();
    final clothingItems = await StorageService.getClothingItems();
    final userPhotos = await StorageService.getUserPhotos();
    
    setState(() {
      _clothingItems = clothingItems;
      _userPhotos = userPhotos;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Virtual Try-On'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStepIndicator(),
                  const SizedBox(height: 24),
                  _buildUserPhotoSection(),
                  const SizedBox(height: 24),
                  _buildClothingSelectionSection(),
                  const SizedBox(height: 32),
                  _buildTryOnButton(),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildStepIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildStepIcon(1, _selectedUserImagePath != null, 'Photo'),
          const SizedBox(width: 16),
          Expanded(
            child: Container(
              height: 2,
              color: _selectedClothingItem != null
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey.shade300,
            ),
          ),
          const SizedBox(width: 16),
          _buildStepIcon(2, _selectedClothingItem != null, 'Clothing'),
        ],
      ),
    );
  }

  Widget _buildStepIcon(int step, bool isCompleted, String label) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted
                ? Theme.of(context).colorScheme.primary
                : Colors.grey.shade300,
          ),
          child: Center(
            child: isCompleted
                ? Icon(Icons.check, color: Colors.white, size: 20)
                : Text(
                    step.toString(),
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: isCompleted
                    ? Theme.of(context).colorScheme.primary
                    : Colors.grey.shade600,
              ),
        ),
      ],
    );
  }

  Widget _buildUserPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '📸 Your Photo',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Upload a photo of yourself to try on clothes',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
        ),
        const SizedBox(height: 16),
        ImagePickerWidget(
          currentImagePath: _selectedUserImagePath,
          onImageSelected: (imagePath) {
            setState(() {
              _selectedUserImagePath = imagePath;
            });
            _saveUserPhoto(imagePath);
          },
        ),
      ],
    );
  }

  Widget _buildClothingSelectionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '👔 Select Clothing',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          'Choose an item from your wardrobe to try on',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 250,
          child: _clothingItems.isEmpty
              ? _buildEmptyClothingState()
              : GridView.builder(
                  scrollDirection: Axis.horizontal,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    childAspectRatio: 1.4,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: _clothingItems.length,
                  itemBuilder: (context, index) {
                    final item = _clothingItems[index];
                    return ClothingCard(
                      item: item,
                      isSelected: _selectedClothingItem?.id == item.id,
                      onTap: () => setState(() => _selectedClothingItem = item),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildEmptyClothingState() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.checkroom, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'No clothing items yet',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey.shade600,
                ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => _navigateToWardrobe(),
            child: Text('Add Clothing Items'),
          ),
        ],
      ),
    );
  }

  Widget _buildTryOnButton() {
    final canTryOn = _selectedUserImagePath != null && _selectedClothingItem != null;
    
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: canTryOn && !_isProcessing ? _performTryOn : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _isProcessing
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Processing...',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.face_retouching_natural, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Try On Virtually',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Colors.white,
                        ),
                  ),
                ],
              ),
      ),
    );
  }

  Future<void> _saveUserPhoto(String imagePath) async {
    final userPhoto = UserPhoto(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      imagePath: imagePath,
      name: 'User Photo ${DateTime.now().day}/${DateTime.now().month}',
      createdAt: DateTime.now(),
    );
    
    await StorageService.saveUserPhoto(userPhoto);
  }

  Future<void> _performTryOn() async {
    if (_selectedUserImagePath == null || _selectedClothingItem == null) return;
    
    setState(() => _isProcessing = true);
    
    try {
      final userPhoto = UserPhoto(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        imagePath: _selectedUserImagePath!,
        name: 'Try-on photo',
        createdAt: DateTime.now(),
      );
      
      final result = await TryOnService.processVirtualTryOn(
        userPhoto,
        _selectedClothingItem!,
      );
      
      if (result != null) {
        _showTryOnResult(result);
      } else {
        _showErrorDialog('Failed to process try-on. Please try again.');
      }
    } catch (e) {
      _showErrorDialog('An error occurred: $e');
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  void _showTryOnResult(TryOnResult result) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '✨ Try-On Complete!',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Your virtual try-on has been processed successfully!'),
            const SizedBox(height: 16),
            Text(
              'You can view the result in your History.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Continue'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToHistory();
            },
            child: Text('View Result'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _navigateToWardrobe() {
    // Navigate to wardrobe screen
  }

  void _navigateToHistory() {
    // Navigate to history screen
  }
}