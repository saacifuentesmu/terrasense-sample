import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:terrasense/core/extensions/extensions.dart';
import 'package:terrasense/core/utils/error_handler.dart';
import 'package:terrasense/features/auth/data/auth_service.dart';
import 'package:terrasense/features/auth/providers/auth_providers.dart';
import 'package:terrasense/features/sync/providers/sync_providers.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isLoading = false;

  Future<void> _signIn() async {
    setState(() => _isLoading = true);
    try {
      final authService = ref.read(authServiceProvider);
      final user = await authService.signInWithGoogle();
      if (user != null && mounted) {
        // Fire-and-forget: download latest files for all devices.
        // Force past the throttle — this is a one-shot per session.
        unawaited(ref.read(syncStateProvider.notifier).sync(force: true));
        context.go('/devices');
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.signInCancelled)),
        );
      }
    } on UnauthorizedUserException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${context.l10n.unauthorizedAccount}: ${e.email ?? ""}',
            ),
            duration: const Duration(seconds: 5),
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) ErrorHandler.showSnackBar(context, e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 150,
            ),
            const SizedBox(height: 32),
            if (_isLoading)
              const CircularProgressIndicator()
            else
              FilledButton.icon(
                onPressed: _signIn,
                icon: const Icon(Icons.login),
                label: Text(l.loginWithGoogle),
              ),
          ],
        ),
      ),
    );
  }
}
