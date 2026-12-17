import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/post_categories.dart';
import '../models/post_model.dart';
import 'auth_provider.dart';
import 'guest_post_provider.dart';
import 'guest_session_provider.dart';

final communityPostsProvider = StreamProvider<List<PostModel>>((ref) {
  return ref.watch(firestoreServiceProvider).getCommunityPosts();
});

final communityCategoryFilterProvider =
    StateProvider<String>((ref) => PostCategories.all);

final filteredCommunityPostsProvider = Provider<AsyncValue<List<PostModel>>>(
  (ref) {
    final postsAsync = ref.watch(communityPostsProvider);
    final filter = ref.watch(communityCategoryFilterProvider);

    return postsAsync.when(
      data: (posts) {
        if (filter == PostCategories.all) {
          return AsyncValue.data(posts);
        }
        return AsyncValue.data(
          posts.where((p) => p.category == filter).toList(),
        );
      },
      loading: () => const AsyncValue.loading(),
      error: (e, st) => AsyncValue.error(e, st),
    );
  },
);

final userPostsProvider = StreamProvider.family<List<PostModel>, String>(
  (ref, uid) => ref.watch(firestoreServiceProvider).getUserPosts(uid),
);

/// منشورات الملف الشخصي — حساب مسجّل أو ضيف محلي.
final myPostsProvider = StreamProvider<List<PostModel>>((ref) {
  final auth = ref.watch(authServiceProvider);
  final uid = auth.currentUser?.uid;

  if (uid != null) {
    final user = ref.watch(currentUserProvider).value;
    return ref.watch(firestoreServiceProvider).getMyPosts(
          uid,
          guestDeviceId: user?.guestDeviceId,
        );
  }

  return _localGuestPostsStream(ref);
});

Stream<List<PostModel>> _localGuestPostsStream(Ref ref) {
  final controller = StreamController<List<PostModel>>();

  Future<void> load() async {
    final local =
        await ref.read(guestSessionServiceProvider).getLocalGuestProfile();
    if (local == null) {
      if (!controller.isClosed) controller.add([]);
      return;
    }

    final ids = await ref.read(guestPostServiceProvider).getLocalGuestPostIds();
    final posts =
        await ref.read(firestoreServiceProvider).fetchPostsByIds(ids);
    if (!controller.isClosed) controller.add(posts);
  }

  load();
  return controller.stream;
}
