// lib/resources/cloudinary_service.dart
import 'dart:typed_data';
import 'package:cloudinary_public/cloudinary_public.dart';

class CloudinaryService {
  final CloudinaryPublic _cloudinary = CloudinaryPublic(
    'dz2vmhyws', // ← replace
    'instagram', // ← replace
    cache: false,
  );

  /// Convenience: profile photos
  Future<String> uploadProfileImage(Uint8List file) {
    return uploadFile(
      file: file,
      fileType: 'image',
      folder: 'profilePics',
      identifier: 'profile_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  /// Generic uploader for posts (image/video/raw)
  Future<String> uploadFile({
    required Uint8List file,
    required String fileType, // 'image' | 'video' | 'raw'
    String folder = 'posts',
    String? identifier, // optional custom id
  }) async {
    final CloudinaryResourceType resourceType = fileType == 'video'
        ? CloudinaryResourceType.Video
        : fileType == 'raw'
        ? CloudinaryResourceType.Raw
        : CloudinaryResourceType.Image;

    final res = await _cloudinary.uploadFile(
      CloudinaryFile.fromBytesData(
        file,
        folder: folder,
        identifier:
            identifier ?? 'file_${DateTime.now().millisecondsSinceEpoch}',
        resourceType: resourceType,
      ),
    );
    return res.secureUrl; // Cloudinary HTTPS URL
  }
}
