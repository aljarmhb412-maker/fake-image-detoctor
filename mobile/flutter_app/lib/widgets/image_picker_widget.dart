import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../utils/constants.dart';
import '../config/app_config.dart';

class ImagePickerWidget extends StatelessWidget {
  final File? selectedImage;
  final Function(ImageSource) onImagePicked;
  final VoidCallback onImageCleared;
  final bool isLoading;

  const ImagePickerWidget({
    super.key,
    required this.selectedImage,
    required this.onImagePicked,
    required this.onImageCleared,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedImage != null) {
      return _buildImagePreview();
    } else {
      return _buildImagePicker();
    }
  }

  Widget _buildImagePicker() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
        border: Border.all(
          color: Colors.grey[300]!,
          style: BorderStyle.solid,  // ← الكلمة الصحيحة
        ),
      ),
      child: Column(
        children: [
          Icon(
            Icons.cloud_upload,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          const Text(
            AppStrings.selectImageText,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${AppConstants.supportedImageFormats.join(', ').toUpperCase()}  - Maximum ${AppConstants.maxImageSize ~/ 1024 ~/ 1024}MB',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => onImagePicked(ImageSource.camera),
                icon: const Icon(Icons.camera_alt),
                label: const Text(AppStrings.selectFromCamera),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConfig.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => onImagePicked(ImageSource.gallery),
                icon: const Icon(Icons.photo_library),
                label: const Text(AppStrings.selectFromGallery),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppConfig.primaryColor,
                  side: BorderSide(color: AppConfig.primaryColor),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildImagePreview() {
    return Column(
      children: [
        Container(
          width: double.infinity,
          height: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
            child: Stack(
              children: [
                Image.file(
                  selectedImage!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error,
                            size: 64,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Error loading image',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                if (isLoading)
                  Container(
                    color: Colors.black54,
                    child: const Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: isLoading ? null : onImageCleared,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppConfig.errorColor,
            side: BorderSide(color: AppConfig.errorColor),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.delete, size: 18),
              SizedBox(width: 8),
              Text(AppStrings.changeImageButton),
            ],
          ),
        ),
      ],
    );
  }
}