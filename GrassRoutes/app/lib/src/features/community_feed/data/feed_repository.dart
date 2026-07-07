import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/post_model.dart';
import '../../authentication/data/auth_provider.dart';

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  return FeedRepository(FirebaseFirestore.instance, FirebaseAuth.instance);
});

final feedProvider = StreamProvider<List<Post>>((ref) async* {
  final repo = ref.watch(feedRepositoryProvider);
  final blockedUsers = ref.watch(blockedUsersProvider).value ?? [];
  
  final postStream = repo.watchPosts();
  await for (final posts in postStream) {
    final now = DateTime.now();
    final seenAuthors = <String>{};
    final filteredPosts = <Post>[];
    
    for (final p in posts) {
      if (blockedUsers.contains(p.authorId)) continue;
      if (!p.isActive) continue;
      if (p.expiresAt != null && p.expiresAt!.isBefore(now)) continue;
      if (seenAuthors.contains(p.authorId)) continue;
      
      seenAuthors.add(p.authorId);
      filteredPosts.add(p);
    }
    
    yield filteredPosts;
  }
});

class FeedRepository {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  FeedRepository(this._firestore, this._auth);

  Stream<List<Post>> watchPosts() {
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Post.fromFirestore(doc))
            .toList());
  }

  Future<void> addPost(String content, {PostCategory category = PostCategory.community, DateTime? expiresAt}) async {
    final uid = _auth.currentUser?.uid ?? 'anonymous_uid';
    // In a real app, we'd fetch the user's display name from their profile or let rules handle it.
    // For now we'll write a default name, or fetch it.
    
    // Let's attempt to fetch the profile name
    String authorName = 'Anonymous Neighbor';
    try {
      final doc = await _firestore.collection('users').doc(uid).collection('private').doc('profile').get();
      if (doc.exists) {
         authorName = doc.data()?['legalName'] ?? authorName;
      }
    } catch (_) {}

    final post = Post(
      id: '', // Firestore will generate ID
      authorId: uid,
      authorName: authorName,
      content: content,
      createdAt: DateTime.now(),
      category: category,
      isActive: true,
      expiresAt: expiresAt,
    );
    
    await _firestore.collection('posts').add(post.toFirestore());
  }

  Future<void> likePost(String id) async {
    await _firestore.collection('posts').doc(id).update({
      'likes': FieldValue.increment(1)
    });
  }

  Future<void> unlikePost(String id) async {
    await _firestore.collection('posts').doc(id).update({
      'likes': FieldValue.increment(-1)
    });
  }

  Future<void> markCompleted(String id) async {
    await _firestore.collection('posts').doc(id).update({
      'isActive': false,
    });
  }

  Future<void> confirmActive(String id) async {
    await _firestore.collection('posts').doc(id).update({
      'lastConfirmedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<List<Post>> getMyActivePostsNeedingConfirmation() async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return [];
    
    final snapshot = await _firestore
        .collection('posts')
        .where('authorId', isEqualTo: uid)
        .where('isActive', isEqualTo: true)
        .get();
        
    final now = DateTime.now();
    final postsNeedingConfirmation = <Post>[];
    
    for (final doc in snapshot.docs) {
      final post = Post.fromFirestore(doc);
      final lastActivity = post.lastConfirmedAt ?? post.createdAt;
      
      // If > 3 days since last activity, needs confirmation
      if (now.difference(lastActivity).inDays >= 3) {
        postsNeedingConfirmation.add(post);
      }
    }
    
    return postsNeedingConfirmation;
  }
}

// ── Bookmarks ────────────────────────────────────────────────────────────────
class BookmarksNotifier extends StateNotifier<Set<String>> {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  BookmarksNotifier(this._firestore, this._auth) : super({}) {
    _loadBookmarks();
  }

  void _loadBookmarks() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _firestore.collection('users').doc(uid).snapshots().listen((doc) {
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data['bookmarkedPosts'] != null) {
          final List<dynamic> bookmarks = data['bookmarkedPosts'];
          state = bookmarks.map((e) => e.toString()).toSet();
        }
      }
    });
  }

  void toggle(String postId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    if (state.contains(postId)) {
      _firestore.collection('users').doc(uid).set({
        'bookmarkedPosts': FieldValue.arrayRemove([postId])
      }, SetOptions(merge: true));
    } else {
      _firestore.collection('users').doc(uid).set({
        'bookmarkedPosts': FieldValue.arrayUnion([postId])
      }, SetOptions(merge: true));
    }
  }

  bool isBookmarked(String postId) => state.contains(postId);
}

final bookmarksProvider = StateNotifierProvider<BookmarksNotifier, Set<String>>((ref) {
  return BookmarksNotifier(FirebaseFirestore.instance, FirebaseAuth.instance);
});

// ── Unfollowed users ─────────────────────────────────────────────────────────
class UnfollowedNotifier extends StateNotifier<Set<String>> {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  UnfollowedNotifier(this._firestore, this._auth) : super({}) {
    _loadUnfollowed();
  }

  void _loadUnfollowed() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    _firestore.collection('users').doc(uid).snapshots().listen((doc) {
      if (doc.exists) {
        final data = doc.data();
        if (data != null && data['unfollowedAuthors'] != null) {
          final List<dynamic> unfollowed = data['unfollowedAuthors'];
          state = unfollowed.map((e) => e.toString()).toSet();
        }
      }
    });
  }

  void toggle(String authorId) {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    if (state.contains(authorId)) {
      _firestore.collection('users').doc(uid).set({
        'unfollowedAuthors': FieldValue.arrayRemove([authorId])
      }, SetOptions(merge: true));
    } else {
      _firestore.collection('users').doc(uid).set({
        'unfollowedAuthors': FieldValue.arrayUnion([authorId])
      }, SetOptions(merge: true));
    }
  }

  bool isUnfollowed(String authorId) => state.contains(authorId);
}

final unfollowedProvider = StateNotifierProvider<UnfollowedNotifier, Set<String>>((ref) {
  return UnfollowedNotifier(FirebaseFirestore.instance, FirebaseAuth.instance);
});
