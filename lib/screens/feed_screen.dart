import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:instagram_clone/providers/user_provider.dart';
import 'package:instagram_clone/utils/colors.dart';
import 'package:instagram_clone/utils/global_variable.dart';
import 'package:instagram_clone/widgets/post_card.dart';
import 'package:provider/provider.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  List<String> following = [];
  late Future<void> _initFuture;

  @override
  void initState() {
    super.initState();
    _initFuture = _initializeFeed();
  }

  /// Initializes following list and ensures currentUser + provider user are ready
  Future<void> _initializeFeed() async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;
      int retries = 0;
      while (currentUser == null && retries < 10) {
        await Future.delayed(const Duration(milliseconds: 100));
        currentUser = FirebaseAuth.instance.currentUser;
        retries++;
      }
      if (currentUser == null) {
        following = [];
        return;
      }

      // only access provider if widget is still mounted
      if (!mounted) return;
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      if (userProvider.getUser == null) {
        await userProvider.refreshUser();
      }

      final userSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      following = List<String>.from(userSnap['following'] ?? [])
        ..add(currentUser.uid);
    } catch (e) {
      debugPrint('Error initializing feed: $e');
      following = [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return FutureBuilder(
      future: _initFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }

        if (following.isEmpty) {
          return const Center(child: Text("No posts yet"));
        }

        return Scaffold(
          backgroundColor: width > webScreenSize
              ? webBackgroundColor
              : mobileBackgroundColor,
          appBar: width > webScreenSize
              ? null
              : AppBar(
                  backgroundColor: mobileBackgroundColor,
                  centerTitle: false,
                  title: SvgPicture.asset(
                    'assets/ic_instagram.svg',
                    color: primaryColor,
                    height: 32,
                  ),
                ),
          body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('posts')
                .orderBy('datePublished', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Center(child: Text("No posts yet"));
              }

              // Filter posts to only show posts from following + self
              final posts = snapshot.data!.docs.where((doc) {
                final uid = doc.data()['uid'];
                return uid != null && following.contains(uid);
              }).toList();

              if (posts.isEmpty) {
                return const Center(child: Text("No posts yet"));
              }

              return ListView.builder(
                itemCount: posts.length,
                itemBuilder: (context, index) {
                  final post = posts[index].data();
                  return Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: width > webScreenSize ? width * 0.3 : 0,
                      vertical: width > webScreenSize ? 15 : 0,
                    ),
                    child: PostCard(snap: post),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
