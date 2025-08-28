import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:instagram_clone/models/post.dart';
import 'package:instagram_clone/resources/cloudinary_service.dart';
import 'package:uuid/uuid.dart';

class FireStoreMethods {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ---------------- UPLOAD POST ----------------
  Future<String> uploadPost(
    String description,
    Uint8List file,
    String uid,
    String username,
    String profImage,
  ) async {
    String res = "Some error occurred";
    try {
      // ✅ Upload to Cloudinary
      String photoUrl = await CloudinaryService().uploadFile(
        file: file,
        fileType: "image", // change to "video" if you add video uploads
        identifier: const Uuid().v1(),
      );

      String postId = const Uuid().v1();

      Post post = Post(
        description: description,
        uid: uid,
        username: username,
        likes: [],
        postId: postId,
        datePublished: DateTime.now(),
        postUrl: photoUrl,
        profImage: profImage,
      );

      await _firestore.collection('posts').doc(postId).set(post.toJson());
      res = "success";
    } catch (err) {
      debugPrint(" uploadPost error: $err");
      res = err.toString();
    }
    return res;
  }

  // ---------------- LIKE POST ----------------
  Future<void> likePost(String postId, String uid, bool liked) async {
    try {
      if (liked) {
        // unlike
        await FirebaseFirestore.instance.collection('posts').doc(postId).update(
          {
            'likes': FieldValue.arrayRemove([uid]),
          },
        );
      } else {
        // like
        await FirebaseFirestore.instance.collection('posts').doc(postId).update(
          {
            'likes': FieldValue.arrayUnion([uid]),
          },
        );
      }
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  // ---------------- POST COMMENT ----------------
  Future<String> postComment(
    String postId,
    String text,
    String uid,
    String name,
    String profilePic,
  ) async {
    String res = "Some error occurred";
    try {
      if (text.trim().isNotEmpty) {
        String commentId = const Uuid().v1();
        await _firestore
            .collection('posts')
            .doc(postId)
            .collection('comments')
            .doc(commentId)
            .set({
              'profilePic': profilePic,
              'name': name,
              'uid': uid,
              'text': text.trim(),
              'commentId': commentId,
              'datePublished': DateTime.now(),
            });
        res = 'success';
      } else {
        res = "Please enter text";
      }
    } catch (err) {
      debugPrint(" postComment error: $err");
      res = err.toString();
    }
    return res;
  }

  // ---------------- DELETE POST ----------------
  Future<String> deletePost(String postId) async {
    String res = "Some error occurred";
    try {
      await _firestore.collection('posts').doc(postId).delete();
      res = 'success';
    } catch (err) {
      debugPrint(" deletePost error: $err");
      res = err.toString();
    }
    return res;
  }

  // ---------------- FOLLOW USER ----------------
  Future<void> followUser(String uid, String followId) async {
    try {
      DocumentSnapshot snap = await _firestore
          .collection('users')
          .doc(uid)
          .get();
      List following = (snap.data()! as dynamic)['following'];

      if (following.contains(followId)) {
        // Unfollow
        await _firestore.collection('users').doc(followId).update({
          'followers': FieldValue.arrayRemove([uid]),
        });

        await _firestore.collection('users').doc(uid).update({
          'following': FieldValue.arrayRemove([followId]),
        });
      } else {
        // Follow
        await _firestore.collection('users').doc(followId).update({
          'followers': FieldValue.arrayUnion([uid]),
        });

        await _firestore.collection('users').doc(uid).update({
          'following': FieldValue.arrayUnion([followId]),
        });
      }
    } catch (e) {
      debugPrint(" followUser error: $e");
    }
  }

  // Existing methods: likePost, deletePost, followUser, etc.

  Future<void> addNotification({
    required String userId,
    required String username,
    required String profilePic,
    String? postId,
    required String type,
  }) async {
    try {
      final notifRef = _firestore
          .collection('notifications')
          .doc(userId)
          .collection('userNotifications');

      await notifRef.add({
        'type': type,
        'username': username,
        'profilePic': profilePic,
        'postId': postId ?? '',
        'text': type == 'like'
            ? 'liked your post'
            : type == 'comment'
            ? 'commented on your post'
            : 'started following you',
        'datePublished': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding notification: $e');
    }
  }
}
