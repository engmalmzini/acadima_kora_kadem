import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/position_keys.dart';
import '../../core/theme/app_decorations.dart';
import '../../l10n/app_localizations.dart';
import '../../providers/auth_provider.dart';
import '../../providers/training_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../services/hostinger_upload_service.dart';
import '../../services/media_compression_service.dart';
import '../../services/storage_service.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  final bool setupPhoto;

  const EditProfileScreen({super.key, this.setupPhoto = false});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _displayNameController = TextEditingController();
  String? _selectedPosition;
  File? _newPhoto;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(currentUserProvider).value;
    if (user != null) {
      _displayNameController.text = user.displayName;
      _selectedPosition = PositionKeys.normalize(user.position);
    }
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) setState(() => _newPhoto = File(image.path));
  }

  Future<void> _save() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final l10n = context.l10n;

    setState(() => _isLoading = true);
    try {
      String? photoUrl = user.photoUrl;
      if (_newPhoto != null) {
        photoUrl = await StorageService().uploadProfilePhoto(
          user.uid,
          _newPhoto!,
        );
      }

      await ref.read(firestoreServiceProvider).updateUser(user.uid, {
        'displayName': _displayNameController.text.trim(),
        'position': _selectedPosition,
        if (photoUrl != null) 'photoUrl': photoUrl,
      });

      if (_selectedPosition != null) {
        await ref.read(positionProvider.notifier).setPosition(_selectedPosition!);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.profileUpdated)),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        final message = e is HostingerUploadException ||
                e is MediaCompressionException
            ? e.toString()
            : l10n.profileUpdateFailed('$e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final user = ref.watch(currentUserProvider).value;
    final existingPhotoUrl = user?.photoUrl;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfileTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.setupPhoto) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: AppDecorations.glassCard(radius: 14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: AppColors.accentBright,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l10n.registerSetupPhotoHint,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          height: 1.45,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            Center(
              child: GestureDetector(
                onTap: _pickPhoto,
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: AppColors.fieldGreen,
                      backgroundImage: _newPhoto != null
                          ? FileImage(_newPhoto!)
                          : existingPhotoUrl != null
                              ? CachedNetworkImageProvider(existingPhotoUrl)
                              : null,
                      child: _newPhoto == null && existingPhotoUrl == null
                          ? const Icon(Icons.person_rounded, size: 44)
                          : null,
                    ),
                    if (widget.setupPhoto || _newPhoto == null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          gradient: AppDecorations.heroGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardBackground,
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 16,
                          color: AppColors.textWhite,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _displayNameController,
              decoration: InputDecoration(labelText: l10n.personalNameLabel),
            ),
            const SizedBox(height: 16),
            Text(l10n.positionFieldLabel, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: PositionKeys.all.map((posKey) {
                return ChoiceChip(
                  label: Text(l10n.positionLabel(posKey)),
                  selected: _selectedPosition == posKey,
                  onSelected: (_) => setState(() => _selectedPosition = posKey),
                  selectedColor: AppColors.lightGreen,
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _save,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.saveChanges),
            ),
          ],
        ),
      ),
    );
  }
}
