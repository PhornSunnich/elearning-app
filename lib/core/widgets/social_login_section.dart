import 'package:material_ui/material_ui.dart';

/// "or continue with" divider plus Google and GitHub buttons.
///
/// With no callbacks it shows a "not available yet" message, so no button
/// is silently dead. When the backend supports social sign-in, pass
/// [onGoogle] and [onGithub].
///
/// These use plain Material icons. Use the providers' official logos and
/// follow their brand guidelines before you publish the app.
class SocialLoginSection extends StatelessWidget {
  const SocialLoginSection({
    super.key,
    this.onGoogle,
    this.onGithub,
    this.enabled = true,
  });

  final VoidCallback? onGoogle;
  final VoidCallback? onGithub;
  final bool enabled;

  void _notAvailable(BuildContext context, String provider) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('$provider sign-in is not available yet.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: scheme.outlineVariant)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'or continue with',
                style:
                    theme.textTheme.bodySmall?.copyWith(color: scheme.outline),
              ),
            ),
            Expanded(child: Divider(color: scheme.outlineVariant)),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _SocialButton(
                label: 'Google',
                icon: Icons.g_mobiledata_rounded,
                onPressed: !enabled
                    ? null
                    : (onGoogle ?? () => _notAvailable(context, 'Google')),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SocialButton(
                label: 'GitHub',
                icon: Icons.code_rounded,
                onPressed: !enabled
                    ? null
                    : (onGithub ?? () => _notAvailable(context, 'GitHub')),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 24),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
  }
}