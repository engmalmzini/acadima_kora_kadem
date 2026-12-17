import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_colors.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../models/rating_assessment_model.dart';
import '../../services/admin_service.dart';
import '../shared/widgets/gradient_scaffold.dart';

class RatingTestsAdminScreen extends StatefulWidget {
  const RatingTestsAdminScreen({super.key});

  @override
  State<RatingTestsAdminScreen> createState() => _RatingTestsAdminScreenState();
}

class _RatingTestsAdminScreenState extends State<RatingTestsAdminScreen> {
  final _admin = AdminService();
  List<RatingAssessment> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await _admin
          .listRatingAssessments()
          .timeout(const Duration(seconds: 12));
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = context.l10n.adminRatingLoadFailed;
      });
    }
  }

  String _statusLabel(RatingAssessment item, AppLocalizations l10n) {
    switch (item.status) {
      case RatingAssessment.pendingReview:
        return l10n.adminRatingPendingReview;
      case RatingAssessment.published:
        return l10n.adminRatingPublished;
      case RatingAssessment.rejected:
        return l10n.adminRatingRejected;
      default:
        return l10n.adminRatingSubmitted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return GradientScaffold(
      appBar: AppBar(
        title: Text(l10n.adminRatingTests),
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBright),
            )
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _load,
                          child: Text(l10n.retry),
                        ),
                      ],
                    ),
                  ),
                )
              : _items.isEmpty
              ? Center(child: Text(l10n.adminRatingEmpty))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () async {
                            await context.push('/admin/rating-tests/${item.id}');
                            if (mounted) _load();
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: AppDecorations.glassCard(radius: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '@${item.username}  •  ${item.weekCode}',
                                  style: const TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '${_statusLabel(item, l10n)}  •  ${DateFormat.yMMMd().format(item.submittedAt)}',
                                  style: const TextStyle(
                                    color: AppColors.accentBright,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
