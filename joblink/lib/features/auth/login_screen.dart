import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../core/l10n/app_localizations.dart';

import '../../core/theme/app_theme.dart';

import '../../providers/app_providers.dart';

import '../../services/auth_exception.dart';

import '../widgets/app_components.dart';



class LoginScreen extends ConsumerStatefulWidget {

  const LoginScreen({super.key});



  @override

  ConsumerState<LoginScreen> createState() => _LoginScreenState();

}



class _LoginScreenState extends ConsumerState<LoginScreen> {

  final _formKey = GlobalKey<FormState>();

  final _email = TextEditingController();

  final _password = TextEditingController();

  bool _loading = false;

  String? _error;



  @override

  void dispose() {

    _email.dispose();

    _password.dispose();

    super.dispose();

  }



  Future<void> _submit() async {

    if (!_formKey.currentState!.validate()) return;

    setState(() {

      _loading = true;

      _error = null;

    });

    try {

      await ref.read(authProvider.notifier).login(

            _email.text.trim(),

            _password.text,

          );

    } on AuthException catch (e) {

      if (e.needsVerification && e.email != null) {

        await ref.read(authProvider.notifier).setPendingEmail(e.email!);

        if (mounted) {

          context.go(

            '/verify-email?email=${Uri.encodeComponent(e.email!)}',

          );

        }

        return;

      }

      setState(() => _error = e.message);

    } catch (e) {

      setState(() => _error = e.toString());

    } finally {

      if (mounted) setState(() => _loading = false);

    }

  }



  @override

  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context);

    return Scaffold(

      backgroundColor: AppColors.background,

      body: SingleChildScrollView(

        child: Column(

          children: [

            Container(

              width: double.infinity,

              padding: const EdgeInsets.fromLTRB(

                AppSpacing.lg,

                AppSpacing.xxl,

                AppSpacing.lg,

                AppSpacing.xxl + 16,

              ),

              decoration: const BoxDecoration(

                gradient: AppColors.heroShine,

                borderRadius: BorderRadius.only(

                  bottomLeft: Radius.circular(AppRadius.xxl),

                  bottomRight: Radius.circular(AppRadius.xxl),

                ),

              ),

              child: const SafeArea(

                bottom: false,

                child: Center(

                  child: AppLogo(size: 88, showTagline: true, light: true),

                ),

              ),

            ),

            Transform.translate(

              offset: const Offset(0, -28),

              child: Padding(

                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),

                child: Form(

                  key: _formKey,

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.stretch,

                    children: [

                      AuthFormCard(

                        child: Column(

                          crossAxisAlignment: CrossAxisAlignment.stretch,

                          children: [

                            Text(

                              l10n.login,

                              style: Theme.of(context).textTheme.titleLarge,

                            ),

                            const SizedBox(height: AppSpacing.xs),

                            Text(

                              l10n.tagline,

                              style: Theme.of(context).textTheme.bodySmall,

                            ),

                            const SizedBox(height: AppSpacing.lg),

                            AppTextField(

                              controller: _email,

                              label: l10n.email,

                              icon: Icons.email_outlined,

                              keyboardType: TextInputType.emailAddress,

                              validator: (v) =>

                                  v == null || v.isEmpty ? l10n.email : null,

                            ),

                            const SizedBox(height: AppSpacing.md),

                            AppTextField(

                              controller: _password,

                              label: l10n.password,

                              icon: Icons.lock_outline_rounded,

                              obscure: true,

                              validator: (v) => v == null || v.length < 6

                                  ? l10n.password

                                  : null,

                            ),

                            if (_error != null) ...[

                              const SizedBox(height: AppSpacing.md),

                              ErrorBanner(message: _error!),

                            ],

                            const SizedBox(height: AppSpacing.lg),

                            PrimaryButton(

                              label: l10n.login,

                              loading: _loading,

                              onPressed: _submit,

                            ),

                            Align(

                              alignment: Alignment.centerRight,

                              child: TextButton(

                                onPressed: () => context.push('/forgot-password'),

                                child: Text(l10n.forgotPassword),

                              ),

                            ),

                          ],

                        ),

                      ),

                      const SizedBox(height: AppSpacing.lg),

                      Row(

                        mainAxisAlignment: MainAxisAlignment.center,

                        children: [

                          Text(

                            l10n.noAccount,

                            style: Theme.of(context).textTheme.bodySmall,

                          ),

                          TextButton(

                            onPressed: () => context.push('/register'),

                            child: Text(l10n.register),

                          ),

                        ],

                      ),

                      TextButton(

                        onPressed: () => context.push('/verify-email'),

                        child: Text(l10n.verifyEmail),

                      ),

                      const SizedBox(height: AppSpacing.lg),

                    ],

                  ),

                ),

              ),

            ),

          ],

        ),

      ),

    );

  }

}


