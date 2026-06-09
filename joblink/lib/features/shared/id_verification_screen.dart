import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';

class IdVerificationScreen extends ConsumerStatefulWidget {
  const IdVerificationScreen({super.key});

  @override
  ConsumerState<IdVerificationScreen> createState() =>
      _IdVerificationScreenState();
}

class _IdVerificationScreenState extends ConsumerState<IdVerificationScreen> {
  final _idNumber = TextEditingController();
  final _picker = ImagePicker();
  XFile? _idPhoto;
  XFile? _selfie;
  bool _submitting = false;
  String? _error;
  String? _status;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  @override
  void dispose() {
    _idNumber.dispose();
    super.dispose();
  }

  Future<void> _loadStatus() async {
    try {
      final s = await ref.read(userServiceProvider).getVerificationStatus();
      if (mounted) setState(() => _status = s['status'] as String?);
    } catch (_) {}
  }

  Future<void> _pick(bool id) async {
    final file = await _picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    if (file != null && mounted) {
      setState(() {
        if (id) {
          _idPhoto = file;
        } else {
          _selfie = file;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (_idPhoto == null || _selfie == null) {
      setState(() => _error = AppLocalizations.of(context).uploadIdPhoto);
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      await ref.read(userServiceProvider).submitIdVerification(
            idPhoto: File(_idPhoto!.path),
            selfiePhoto: File(_selfie!.path),
            idNumber: _idNumber.text.trim(),
          );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).verificationSubmitted),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppPageHeader(
        title: l10n.verifyId,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: AuthFormCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.getVerified),
              if (_status == 'pending') ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.verificationPending,
                  style: const TextStyle(color: AppColors.accent),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: () => _pick(true),
                icon: const Icon(Icons.badge_outlined),
                label: Text(
                  _idPhoto == null ? l10n.uploadIdPhoto : l10n.photoSelected,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () => _pick(false),
                icon: const Icon(Icons.face_outlined),
                label: Text(
                  _selfie == null ? l10n.uploadSelfie : l10n.photoSelected,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _idNumber,
                label: l10n.idNumber,
                icon: Icons.numbers_outlined,
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                ErrorBanner(message: _error!),
              ],
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: l10n.submit,
                loading: _submitting,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
