import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/rating_test_catalog.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../models/rating_assessment_model.dart';
import '../../services/admin_service.dart';
import '../../services/hostinger_upload_service.dart';
import '../../services/push_notify_service.dart';
import '../shared/widgets/gradient_scaffold.dart';

class RatingTestDetailScreen extends StatefulWidget {
  const RatingTestDetailScreen({super.key, required this.assessmentId});

  final String assessmentId;

  @override
  State<RatingTestDetailScreen> createState() => _RatingTestDetailScreenState();
}

class _RatingTestDetailScreenState extends State<RatingTestDetailScreen> {
  final _admin = AdminService();
  final _overallCtrl = TextEditingController();
  final Map<String, TextEditingController> _scoreCtrls = {};
  RatingAssessment? _item;
  bool _loading = true;
  bool _busy = false;
  String? _localPath;
  String? _uploadedUrl;
  String? _playerPhotoUrl;
  bool _downloadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _overallCtrl.dispose();
    for (final c in _scoreCtrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  List<RatingTestQuestion> get _questions =>
      RatingTestCatalog.forPosition(_item?.position);

  Future<void> _load() async {
    final item = await _admin.getRatingAssessment(widget.assessmentId);
    if (!mounted) return;
    for (final q in RatingTestCatalog.forPosition(item?.position)) {
      _scoreCtrls[q.id]?.dispose();
      _scoreCtrls[q.id] = TextEditingController(
        text: item?.scores[q.id]?.toString() ?? '',
      );
    }
    _overallCtrl.text = item?.overall?.toString() ?? '';
    var photoUrl = item?.photoUrl?.trim();
    if ((photoUrl == null || photoUrl.isEmpty) && item != null) {
      final user = await _admin.getUser(item.uid);
      photoUrl = user?.photoUrl?.trim();
    }
    if (!mounted) return;
    setState(() {
      _item = item;
      _uploadedUrl = item?.cardPhotoUrl;
      _playerPhotoUrl =
          photoUrl != null && photoUrl.isNotEmpty ? photoUrl : null;
      _loading = false;
    });
  }

  int? _parseScore(String raw) {
    final n = int.tryParse(raw.trim());
    if (n == null || n < 40 || n > 99) return null;
    return n;
  }

  Map<String, int>? _readScores() {
    final scores = <String, int>{};
    for (final q in _questions) {
      final value = _parseScore(_scoreCtrls[q.id]?.text ?? '');
      if (value == null) return null;
      scores[q.id] = value;
    }
    return scores;
  }

  int? _readOverall(Map<String, int> scores) {
    final typed = _parseScore(_overallCtrl.text);
    if (typed != null) return typed;
    if (scores.isEmpty) return null;
    return (scores.values.reduce((a, b) => a + b) / scores.length).round();
  }

  Future<void> _downloadProfilePhoto() async {
    final l10n = context.l10n;
    final url = _playerPhotoUrl;
    final item = _item;
    if (url == null || url.isEmpty || item == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminRatingNoPhoto)),
      );
      return;
    }
    if (_downloadingPhoto) return;
    setState(() => _downloadingPhoto = true);
    try {
      final access = await Gal.hasAccess();
      if (!access) {
        final granted = await Gal.requestAccess();
        if (!granted) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.adminRatingPhotoFailed)),
          );
          return;
        }
      }
      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 20),
          );
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('http ${response.statusCode}');
      }
      final bytes = Uint8List.fromList(response.bodyBytes);
      final name =
          'acadima_${item.username}_${item.weekCode}'.replaceAll(' ', '_');
      await Gal.putImageBytes(bytes, name: name);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminRatingPhotoSaved)),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminRatingPhotoFailed)),
      );
    } finally {
      if (mounted) setState(() => _downloadingPhoto = false);
    }
  }

  Future<void> _pickCard() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      requestFullMetadata: true,
    );
    if (picked == null) return;
    setState(() {
      _localPath = picked.path;
      _uploadedUrl = null;
    });
  }

  Future<void> _send() async {
    final item = _item;
    if (item == null || _busy) return;
    final l10n = context.l10n;
    final path = _localPath;
    if (path == null && (_uploadedUrl == null || _uploadedUrl!.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminRatingFillAll)),
      );
      return;
    }
    final scores = _readScores();
    if (scores == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminRatingFillAll)),
      );
      return;
    }
    final overall = _readOverall(scores);
    if (overall == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminRatingScoreRange)),
      );
      return;
    }

    setState(() => _busy = true);
    try {
      var url = _uploadedUrl;
      if (path != null) {
        url = await HostingerUploadService().uploadPostMedia(
          'rating_${item.id}',
          File(path),
          'image',
        );
      }
      if (url == null || url.isEmpty) return;
      final postId = await _admin.deliverRatingCard(
        assessment: item,
        cardImageUrl: url,
        content: l10n.ratingSharePostContent(overall),
        scores: scores,
        overall: overall,
      );
      await PushNotifyService().notifyUser(
        targetUid: item.uid,
        actorName: '',
        type: PushNotifyType.ratingCardReady,
        route: '/post/$postId',
      );
      final updated = await _admin.getRatingAssessment(item.id);
      if (!mounted) return;
      setState(() {
        _item = updated;
        _uploadedUrl = url;
        _localPath = null;
        _overallCtrl.text = '$overall';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adminRatingSent)),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reject() async {
    final item = _item;
    if (item == null || _busy) return;
    setState(() => _busy = true);
    try {
      await _admin.updateRatingAssessment(item.id, {
        'status': RatingAssessment.rejected,
        'reviewedAt': DateTime.now().toIso8601String(),
      });
      final updated = await _admin.getRatingAssessment(item.id);
      if (!mounted) return;
      setState(() => _item = updated);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final item = _item;
    final preview = _localPath ?? _uploadedUrl;
    return GradientScaffold(
      appBar: AppBar(title: Text(item?.displayName ?? l10n.adminRatingTests)),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.accentBright),
            )
          : item == null
              ? Center(child: Text(l10n.adminRatingEmpty))
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: AppDecorations.glassCard(radius: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 32,
                                backgroundColor: AppColors.primaryDark,
                                backgroundImage: _playerPhotoUrl == null
                                    ? null
                                    : CachedNetworkImageProvider(
                                        _playerPhotoUrl!,
                                      ),
                                child: _playerPhotoUrl == null
                                    ? const Icon(Icons.person_rounded, size: 32)
                                    : null,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.displayName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 18,
                                      ),
                                    ),
                                    Text(
                                      '@${item.username}  •  ${item.weekCode}',
                                      style: const TextStyle(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    Text(l10n.positionLabel(item.position)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _downloadingPhoto
                                ? null
                                : _downloadProfilePhoto,
                            icon: _downloadingPhoto
                                ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.download_rounded),
                            label: Text(l10n.adminRatingDownloadPhoto),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l10n.adminRatingScores,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.adminRatingScoreRange,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._questions.map(
                      (q) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TextField(
                          controller: _scoreCtrls[q.id],
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2),
                          ],
                          decoration: InputDecoration(
                            labelText: l10n.ratingStatLabel(q.labelKey),
                            hintText: '40–99',
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    TextField(
                      controller: _overallCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(2),
                      ],
                      decoration: InputDecoration(
                        labelText: l10n.adminRatingOverall,
                        hintText: l10n.adminRatingOverallHint,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (preview != null) ...[
                      Container(
                        height: 280,
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0B1220),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.rankGold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: _localPath != null
                            ? Image.file(
                                File(_localPath!),
                                fit: BoxFit.contain,
                              )
                            : CachedNetworkImage(
                                imageUrl: preview,
                                fit: BoxFit.contain,
                              ),
                      ),
                      const SizedBox(height: 16),
                    ],
                    Text(
                      l10n.adminRatingPickCardHint,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : _pickCard,
                      icon: const Icon(Icons.image_outlined),
                      label: Text(l10n.adminRatingPickCard),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _busy ? null : _send,
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l10n.adminRatingSendImage),
                    ),
                    if (item.status == RatingAssessment.submitted) ...[
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _busy ? null : _reject,
                        child: Text(l10n.adminRatingReject),
                      ),
                    ],
                  ],
                ),
    );
  }
}
