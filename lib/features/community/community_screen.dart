import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/post_categories.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/community_provider.dart';
import 'guest_participation_gate.dart';
import '../shared/widgets/admob_native_ad.dart';
import '../shared/widgets/gradient_scaffold.dart';
import 'widgets/community_empty_state.dart';
import 'widgets/community_header.dart';
import 'widgets/community_post_skeleton.dart';
import 'widgets/post_card.dart';

class CommunityScreen extends ConsumerWidget {
  const CommunityScreen({super.key});

  Future<void> _openCreatePost(BuildContext context, WidgetRef ref) async {
    final ok = await ensureParticipationAccess(context, ref);
    if (ok && context.mounted) context.push('/create-post');
  }

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(communityPostsProvider);
    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final allPostsAsync = ref.watch(communityPostsProvider);
    final filteredAsync = ref.watch(filteredCommunityPostsProvider);
    final selectedCategory = ref.watch(communityCategoryFilterProvider);

    return GradientScaffold(
      nested: true,
      body: filteredAsync.when(
        data: (postList) {
          final totalCount = allPostsAsync.value?.length ?? postList.length;

          if (postList.isEmpty) {
            final isFiltered = selectedCategory != PostCategories.all;
            return Column(
              children: [
                CommunityHeader(
                  postCount: totalCount,
                  selectedCategory: selectedCategory,
                  onCategoryChanged: (key) => ref
                      .read(communityCategoryFilterProvider.notifier)
                      .state = key,
                  onCreatePost: () => _openCreatePost(context, ref),
                ),
                Expanded(
                  child: isFiltered
                      ? _FilteredEmptyState(
                          category: selectedCategory,
                          onClearFilter: () => ref
                              .read(communityCategoryFilterProvider.notifier)
                              .state = PostCategories.all,
                        )
                      : CommunityEmptyState(
                          onCreatePost: () => _openCreatePost(context, ref),
                        ),
                ),
              ],
            );
          }

          return RefreshIndicator(
            color: AppColors.accentBright,
            backgroundColor: AppColors.cardBackground,
            onRefresh: () => _refresh(ref),
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              slivers: [
                SliverToBoxAdapter(
                  child: CommunityHeader(
                    postCount: totalCount,
                    selectedCategory: selectedCategory,
                    onCategoryChanged: (key) => ref
                        .read(communityCategoryFilterProvider.notifier)
                        .state = key,
                    onCreatePost: () => _openCreatePost(context, ref),
                  ),
                ),
                const SliverToBoxAdapter(
                  child: AdMobNativeAd(
                    templateType: TemplateType.medium,
                    margin: EdgeInsets.fromLTRB(16, 8, 16, 8),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: postList.length,
                    separatorBuilder: (_, index) => const SizedBox(height: 14),
                    itemBuilder: (context, index) =>
                        PostCard(post: postList[index]),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: CommunityHeader(
                postCount: 0,
                selectedCategory: selectedCategory,
                onCategoryChanged: (key) => ref
                    .read(communityCategoryFilterProvider.notifier)
                    .state = key,
                onCreatePost: () => _openCreatePost(context, ref),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              sliver: SliverList.separated(
                itemCount: 3,
                separatorBuilder: (_, index) => const SizedBox(height: 14),
                itemBuilder: (_, index) => const CommunityPostSkeleton(),
              ),
            ),
          ],
        ),
        error: (e, _) => _CommunityErrorView(
          error: e,
          onRetry: () => _refresh(ref),
        ),
      ),
    );
  }
}

class _FilteredEmptyState extends StatelessWidget {
  final String category;
  final VoidCallback onClearFilter;

  const _FilteredEmptyState({
    required this.category,
    required this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              PostCategories.icon(category),
              size: 48,
              color: AppColors.textMuted,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.noPostsInCategory(PostCategories.filterLabel(category, l10n)),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.beFirstToShare,
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 20),
            TextButton(
              onPressed: onClearFilter,
              child: Text(l10n.showAll),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityErrorView extends StatefulWidget {
  final Object error;
  final Future<void> Function() onRetry;

  const _CommunityErrorView({
    required this.error,
    required this.onRetry,
  });

  @override
  State<_CommunityErrorView> createState() => _CommunityErrorViewState();
}

class _CommunityErrorViewState extends State<_CommunityErrorView> {
  bool _isRetrying = false;

  Future<void> _retry() async {
    if (_isRetrying) return;
    setState(() => _isRetrying = true);
    await widget.onRetry();
    if (mounted) setState(() => _isRetrying = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: AppDecorations.glassCard(radius: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.errorRed.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.cloud_off_rounded,
                    size: 40,
                    color: AppColors.errorRed.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  l10n.failedLoadPosts,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _communityErrorMessage(widget.error, l10n),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isRetrying ? null : _retry,
                    icon: _isRetrying
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded, size: 20),
                    label: Text(
                      _isRetrying ? l10n.retrying : l10n.retry,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
    );
  }

  String _communityErrorMessage(Object error, AppLocalizations l10n) {
    final message = error.toString();
    if (message.contains('PERMISSION_DENIED') ||
        message.contains('permission-denied')) {
      return l10n.firestorePermissionError;
    }
    if (message.contains('FAILED_PRECONDITION') ||
        message.contains('index')) {
      return l10n.firestoreIndexError(l10n.firestorePostsIndexSteps);
    }
    return l10n.checkInternetError;
  }
}
