import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_primary_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/auth_scaffold.dart';
import '../viewmodels/password_reset_viewmodel.dart';

class ResetPasswordScreen extends ConsumerStatefulWidget {
  const ResetPasswordScreen({super.key, required this.email});

  final String email;

  @override
  ConsumerState<ResetPasswordScreen> createState() =>
      _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends ConsumerState<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    ref.read(passwordResetProvider.notifier).reset(
          email: widget.email,
          code: _code.text.trim(),
          newPassword: _password.text,
        );
  }

  void _resend() {
    ref.read(passwordResetProvider.notifier).requestCode(widget.email);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(passwordResetProvider);

    ref.listen<PasswordResetState>(passwordResetProvider, (previous, next) {
      if (!(ModalRoute.of(context)?.isCurrent ?? false)) return;
      final messenger = ScaffoldMessenger.of(context);

      if (next.status == ResetStatus.success) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Password updated. Please log in.')),
          );
        context.go(AppRoutes.login);
      } else if (next.status == ResetStatus.codeSent) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('A new code was sent.')),
          );
      } else if (next.status == ResetStatus.failure &&
          next.errorMessage != null) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });

    return AuthScaffold(
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRoutes.login),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthHeader(
              title: 'Reset password',
              subtitle:
                  'Enter the 6-digit code sent to ${widget.email} and choose a new password.',
              icon: Icons.password_rounded,
            ),
            const SizedBox(height: 32),
            AppTextField(
              label: 'Code',
              controller: _code,
              prefixIcon: Icons.pin_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.trim().length != 6)
                  ? 'Enter the 6-digit code'
                  : null,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: state.isLoading ? null : _resend,
                child: const Text('Resend code'),
              ),
            ),
            const SizedBox(height: 8),
            AppTextField(
              label: 'New password',
              controller: _password,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: Validators.password,
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Confirm new password',
              controller: _confirm,
              prefixIcon: Icons.lock_outline,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (v) => Validators.confirmPassword(v, _password.text),
            ),
            const SizedBox(height: 24),
            AppPrimaryButton(
              label: 'Reset password',
              isLoading: state.isLoading,
              onPressed: _submit,
            ),
            const SizedBox(height: 8),
            Text(
              'Codes expire after a few minutes.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.outline),
            ),
          ],
        ),
      ),
    );
  }
}