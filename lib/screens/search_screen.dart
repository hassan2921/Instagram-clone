import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:instagram_clone/screens/profile_screen.dart';
import 'package:instagram_clone/utils/colors.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController searchController = TextEditingController();
  bool isShowUsers = false;
  List<String> following = [];
  bool isLoadingFollowing = true;

  @override
  void initState() {
    super.initState();
    fetchFollowing();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Future<void> fetchFollowing() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        if (!mounted) return;
        setState(() {
          following = [];
          isLoadingFollowing = false;
        });
        return;
      }

      final userSnap = await FirebaseFirestore.instance
          .collection('users')
          .doc(currentUser.uid)
          .get();

      if (!userSnap.exists) {
        if (!mounted) return;
        setState(() {
          following = [currentUser.uid];
          isLoadingFollowing = false;
        });
        return;
      }

      final followingList = List<String>.from(userSnap['following'] ?? []);
      followingList.add(currentUser.uid); // include self

      if (!mounted) return;
      setState(() {
        following = followingList;
        isLoadingFollowing = false;
      });
    } catch (e) {
      debugPrint('Error fetching following: $e');
      if (!mounted) return;
      setState(() => isLoadingFollowing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoadingFollowing) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: mobileBackgroundColor,
        title: Form(
          child: TextFormField(
            controller: searchController,
            decoration: const InputDecoration(
              labelText: 'Search for a user...',
            ),
            onFieldSubmitted: (_) {
              if (!mounted) return;
              setState(() => isShowUsers = true);
            },
          ),
        ),
      ),
      body: isShowUsers
          // 🔎 Search Users
          ? FutureBuilder<QuerySnapshot>(
              future: FirebaseFirestore.instance
                  .collection('users')
                  .where(
                    'username',
                    isGreaterThanOrEqualTo: searchController.text,
                  )
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No users found"));
                }

                final users = snapshot.data!.docs;
                return ListView.builder(
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final userDoc = users[index];
                    return InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProfileScreen(uid: userDoc['uid']),
                        ),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(userDoc['photoUrl']),
                          radius: 16,
                        ),
                        title: Text(userDoc['username']),
                      ),
                    );
                  },
                );
              },
            )
          // 🖼 Show Posts from following + self
          : FutureBuilder<QuerySnapshot>(
              future: FirebaseFirestore.instance
                  .collection('posts')
                  .orderBy('datePublished', descending: true)
                  .get(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData) {
                  return const Center(child: Text("No posts yet"));
                }

                final posts = snapshot.data!.docs
                    .where((doc) => following.contains(doc['uid']))
                    .toList();

                if (posts.isEmpty) {
                  return const Center(child: Text("No posts yet"));
                }

                final screenWidth = MediaQuery.of(context).size.width;
                final crossAxisCount = screenWidth > 600 ? 3 : 2;

                return MasonryGridView.count(
                  shrinkWrap: true,
                  physics: const BouncingScrollPhysics(),
                  crossAxisCount: crossAxisCount,
                  itemCount: posts.length,
                  itemBuilder: (context, index) =>
                      Image.network(posts[index]['postUrl'], fit: BoxFit.cover),
                  mainAxisSpacing: 8.0,
                  crossAxisSpacing: 8.0,
                );
              },
            ),
    );
  }
}
