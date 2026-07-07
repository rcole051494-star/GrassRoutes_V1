import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:grassroutes/src/features/community_feed/domain/post_model.dart';
import 'package:grassroutes/src/features/community_feed/presentation/widgets/feed_card.dart';
import 'package:grassroutes/src/features/community_feed/data/feed_repository.dart';
class _TestBookmarksNotifier extends StateNotifier<Set<String>> implements BookmarksNotifier {
  _TestBookmarksNotifier() : super({});

  @override
  void toggle(String postId) {
    if (state.contains(postId)) {
      state = {...state}..remove(postId);
    } else {
      state = {...state, postId};
    }
  }

  @override
  bool isBookmarked(String postId) => state.contains(postId);
}

class _TestUnfollowedNotifier extends StateNotifier<Set<String>> implements UnfollowedNotifier {
  _TestUnfollowedNotifier() : super({});

  @override
  void toggle(String authorName) {
    if (state.contains(authorName)) {
      state = {...state}..remove(authorName);
    } else {
      state = {...state, authorName};
    }
  }

  @override
  bool isUnfollowed(String authorName) => state.contains(authorName);
}

class _TestWidget extends StatelessWidget {
  const _TestWidget({required this.post});

  final Post post;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 180,
            child: FeedCard(post: post),
          ),
        ),
      ),
    );
  }
}
void main() {
  testWidgets('FeedCard lays out without overflow on narrow widths', (tester) async {
    final post = Post(
      id: '1',
      authorId: 'test_id',
      authorName: 'A very long author name that should stay visible without breaking the header layout on narrow phones',
      content: 'Short content',
      createdAt: DateTime.now(),
      isVerifiedBusiness: true,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookmarksProvider.overrideWith((ref) => _TestBookmarksNotifier()),
          unfollowedProvider.overrideWith((ref) => _TestUnfollowedNotifier()),
        ],
        child: _TestWidget(post: post),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
