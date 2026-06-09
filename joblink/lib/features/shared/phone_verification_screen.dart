import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';

class PhoneVerificationScreen extends ConsumerStatefulWidget {
  const PhoneVerificationScreen({super.key});

  @override
  ConsumerState<PhoneVerificationScreen> createState() =>
      _PhoneVerificationScreenState();
}

class _PhoneVerificationScreenState
    extends ConsumerState<PhoneVerificationScreen> {
  final _code = TextEditingController();
  bool _sending = false;
  bool _verifying = false;
  bool _verified = false;
  bool _initialized = false;
  String? _error;
  String? _devOtp;
  bool _smsSent = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final status =
          await ref.read(userServiceProvider).getVerificationStatus();
      if (status['phone_verified'] == true && mounted) {
        setState(() => _verified = true);
        return;
      }
    } catch (_) {}
    await _send(auto: true);
  }

  Future<void> _send({bool auto = false}) async {
    setState(() {
      _sending = true;
      if (!auto) _error = null;
    });
    try {
      final result = await ref.read(userServiceProvider).sendPhoneOtp();
      if (mounted) {
        setState(() {
          _devOtp = result.devOtp;
          _smsSent = result.smsSent;
        });
        if (!auto) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(result.message)),
          );
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _verify() async {
    final code = _code.text.trim();
    if (code.length < 4) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    try {
      await ref.read(userServiceProvider).confirmPhoneOtp(code);
      if (mounted) {
        setState(() => _verified = true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).phoneVerified),
          ),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final phone = ref.watch(authProvider).user?.phoneNumber ?? '';

    return Scaffold(
      appBar: AppPageHeader(
        title: l10n.phoneVerification,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: AuthFormCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.verifyPhoneHint),
              const SizedBox(height: AppSpacing.sm),
              Text(
                phone,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              if (_verified) ...[
                const SizedBox(height: AppSpacing.lg),
                const Icon(Icons.verified_rounded,
                    color: AppColors.primary, size: 48),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.phoneVerified,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ] else ...[
                if (_sending)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                if (_smsSent) ...[
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.smsSentCheckPhone,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: l10n.resendOtp,
                  loading: _sending,
                  onPressed: _send,
                ),
                if (_devOtp != null && !_smsSent) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      children: [
                        Text(
                          l10n.devOtpHint,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _devOtp!,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 6,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  controller: _code,
                  label: l10n.enterOtp,
                  icon: Icons.pin_outlined,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                ),
                const SizedBox(height: AppSpacing.md),
                PrimaryButton(
                  label: l10n.verifyPhone,
                  loading: _verifying,
                  onPressed: _verify,
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                ErrorBanner(message: _error!),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
