import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:taste_log/services/storage_service.dart';

class ImagePickerWidget extends StatelessWidget {
  final List<String> images;
  final int coverIndex;
  final Function(List<String>) onImagesChanged;
  final Function(int) onCoverChanged;

  const ImagePickerWidget({
    super.key,
    required this.images,
    required this.coverIndex,
    required this.onImagesChanged,
    required this.onCoverChanged,
  });

  Future<void> _pickImage(BuildContext context, ImageSource source) async {
    if (images.length >= 9) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('最多只能添加9张图片')));
      return;
    }

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 1920,
      maxHeight: 1920,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      final savedPath = await StorageService.instance.saveImage(
        File(pickedFile.path),
      );
      onImagesChanged([...images, savedPath]);
    }
  }

  void _removeImage(int index) {
    final newImages = List<String>.from(images);
    newImages.removeAt(index);
    onImagesChanged(newImages);

    if (coverIndex >= newImages.length) {
      onCoverChanged(newImages.isEmpty ? 0 : newImages.length - 1);
    }
  }

  void _showImageSourceDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('拍照'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('从相册选择'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: [
        ...List.generate(
          images.length,
          (index) => _buildImageItem(context, index),
        ),
        if (images.length < 9) _buildAddButton(context),
      ],
    );
  }

  Widget _buildImageItem(BuildContext context, int index) {
    final isCover = index == coverIndex;

    return Stack(
      children: [
        GestureDetector(
          onTap: () => _showImagePreview(context, index),
          onLongPress: () {
            if (!isCover) {
              onCoverChanged(index);
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('已设为封面')));
            }
          },
          child: Container(
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: isCover
                    ? Theme.of(context).colorScheme.primary
                    : Colors.transparent,
                width: 2,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6.r),
              child: Image.file(
                File(images[index]),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.broken_image),
                ),
              ),
            ),
          ),
        ),
        if (isCover)
          Positioned(
            left: 0,
            top: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(6.r),
                  bottomRight: Radius.circular(6.r),
                ),
              ),
              child: Text(
                '封面',
                style: TextStyle(color: Colors.white, fontSize: 10.sp),
              ),
            ),
          ),
        Positioned(
          right: 0,
          top: 0,
          child: GestureDetector(
            onTap: () => _removeImage(index),
            child: Container(
              padding: EdgeInsets.all(2.r),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: 14.sp, color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return GestureDetector(
      onTap: () => _showImageSourceDialog(context),
      child: Container(
        width: 80.w,
        height: 80.w,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Icon(
          Icons.add_photo_alternate_outlined,
          size: 32.sp,
          color: Colors.grey,
        ),
      ),
    );
  }

  void _showImagePreview(BuildContext context, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            ImagePreviewPage(images: images, initialIndex: initialIndex),
      ),
    );
  }
}

class ImagePreviewPage extends StatelessWidget {
  final List<String> images;
  final int initialIndex;

  const ImagePreviewPage({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: PageView.builder(
        controller: PageController(initialPage: initialIndex),
        itemCount: images.length,
        itemBuilder: (context, index) {
          return Center(
            child: InteractiveViewer(
              child: Image.file(File(images[index]), fit: BoxFit.contain),
            ),
          );
        },
      ),
    );
  }
}
