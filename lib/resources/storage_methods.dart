import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:instagram_clone/models/post.dart';
import 'package:instagram_clone/resources/cloudinary_service.dart';
import 'package:uuid/uuid.dart';

class StorageMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final CloudinaryService _cloudinaryService = CloudinaryService();

  // Upload a post (image/video) to Cloudinary + Firestore
  Future<String> uploadPost({
    required String description,
    required Uint8List file,
    required String fileType, // "image" or "video"
    required String uid,
    required String username,
    required String profImage,
  }) async {
    String res = "Some error occurred";
    try {
      // 🔹 Upload media to Cloudinary
      String postUrl = await _cloudinaryService.uploadFile(
        file: file,
        fileType: fileType,
        folder: "posts",
        identifier: const Uuid().v1(),
      );

      // 🔹 Generate unique post ID
      String postId = const Uuid().v1();

      // 🔹 Create Post object
      Post post = Post(
        description: description,
        uid: uid,
        username: username,
        likes: [],
        postId: postId,
        datePublished: DateTime.now(),
        postUrl: postUrl,
        profImage: profImage,
      );

      // 🔹 Save post to Firestore
      await _firestore.collection('posts').doc(postId).set(post.toJson());

      res = "success";
    } catch (err) {
      res = err.toString();
    }
    return res;
  }
}
