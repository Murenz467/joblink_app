import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../../services/auth_exception.dart';
import '../widgets/app_components.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  final _code = TextEditingController();
  final _emailInput = TextEditingController();
  bool _loading = false;
  bool _resending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _code.addListener(_onFormChanged);
    _emailInput.addListener(_onFormChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadEmail());
  }

  void _onFormChanged() {
    if (mounted) setState(() {});
  }

  void _loadEmail() {
    if (!mounted) return;

    final fromRoute = GoRouterState.of(context).uri.queryParameters['email'];
    final auth = ref.read(authProvider);
    final email = fromRoute ?? auth.pendingEmail ?? '';

    if (email.isNotEmpty && _emailInput.text.isEmpty) {
      _emailInput.text = Uri.decodeComponent(email);
    }

    final devCode = auth.devVerificationCode;
    if (devCode != null && devCode.isNotEmpty && _code.text.isEmpty) {
      _code.text = devCode;
    }

    if (email.isNotEmpty && email != auth.pendingEmail) {
      ref.read(authProvider.notifier).setPendingEmail(
            email,
            devCode: devCode,
          );
    }
  }

  @override
  void dispose() {
    _code.removeListener(_onFormChanged);
    _emailInput.removeListener(_onFormChanged);
    _code.dispose();
    _emailInput.dispose();
    super.dispose();
  }

  String get _email => _emailInput.text.trim();

  bool get _canVerify =>
      !_loading && !_resending && _email.isNotEmpty && _code.text.trim().length == 6;

  Future<void> _verify() async {
    if (!_canVerify) return;

    final email = _email;
    final code = _code.text.trim();

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await ref.read(authProvider.notifier).verifyEmail(email, code);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).verifySuccess)),
      );
      context.go('/login');
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resend() async {
    final email = _email;
    if (email.isEmpty || _resending) return;

    setState(() {
      _resending = true;
      _error = null;
    });

    try {
      await ref.read(authProvider.notifier).setPendingEmail(email);
      final devCode =
          await ref.read(authProvider.notifier).resendVerificationCode();
      if (devCode != null && devCode.isNotEmpty && mounted) {
        _code.text = devCode;
      }
      if (mounted) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              devCode != null && devCode.isNotEmpty
                  ? l10n.codeSent
                  : l10n.emailSentCheckInbox,
            ),
          ),
        );
      }
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final devCode = ref.watch(authProvider.select((s) => s.devVerificationCode));

    if (devCode != null &&
        devCode.isNotEmpty &&
        _code.text.isEmpty &&
        !_loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _code.text.isEmpty) {
          _code.text = devCode;
        }
      });
    }

    return AuthScaffold(
      title: l10n.verifyEmail,
      child: AuthFormCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  size: 40,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.checkInbox,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.verifyEmailHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (devCode == null || devCode.isEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  l10n.emailSentCheckInbox,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.primaryDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ] else if (kDebugMode) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.warning.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      l10n.devCodeHint,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        devCode,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 8,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            AppTextField(
              controller: _emailInput,
              label: l10n.email,
              icon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _code,
              label: l10n.verify,
              icon: Icons.pin_outlined,
              keyboardType: TextInputType.number,
              maxLength: 6,
            ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              ErrorBanner(message: _error!),
            ],
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: l10n.verify,
              loading: _loading,
              onPressed: _canVerify ? _verify : null,
            ),
            if (!_canVerify && !_loading && _code.text.trim().length < 6) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.verifyEmailHint,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: _resending ? null : _resend,
              child: _resending
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.resendCode),
            ),
            TextButton(
              onPressed: _loading
                  ? null
                  : () async {
                      await ref
                          .read(authProvider.notifier)
                          .clearPendingVerification();
                      if (mounted) context.go('/login');
                    },
              child: Text(l10n.useDifferentAccount),
            ),
          ],
        ),
      ),
    );
  }
}

