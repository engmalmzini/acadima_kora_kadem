import 'package:flutter_riverpod/flutter_riverpod.dart';

class PostLikeOverride {
  final bool isLiked;
  final int likesCount;

  const PostLikeOverride({
    required this.isLiked,
    required this.likesCount,
  });
}

class PostLikeOverridesNotifier
    extends StateNotifier<Map<String, PostLikeOverride>> {
  PostLikeOverridesNotifier() : super(const {});

  void apply(String postId, PostLikeOverride override) {
    state = {...state, postId: override};
  }

  void clear(String postId) {
    if (!state.containsKey(postId)) return;
    final next = Map<String, PostLikeOverride>.from(state);
    next.remove(postId);
    state = next;
  }
}

final postLikeOverridesProvider = StateNotifierProvider<
    PostLikeOverridesNotifier, Map<String, PostLikeOverride>>(
  (ref) => PostLikeOverridesNotifier(),
);
