import 'package:flutter/material.dart';
import '../theme.dart';
import '../l10n/ui_text.dart';

/// Top app bar used across most screens: optional back button and GramUdyam title.
class GramTopBar extends StatelessWidget implements PreferredSizeWidget {
  final bool showBack;
  final String title;
  final VoidCallback? onBack;

  const GramTopBar({
    super.key,
    this.showBack = true,
    this.title = 'GramUdyam',
    this.onBack,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: showBack
          ? IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: onBack ??
                  () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
            )
          : null,
      automaticallyImplyLeading: false,
      title: Text(
        title,
        style: AppText.headlineMd.copyWith(color: AppColors.primary),
      ),
    );
  }
}

void showVoiceSnack(BuildContext context, [String msg = 'Listening…']) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(msg), duration: const Duration(seconds: 1)),
  );
}

/// Bottom action bar with Home / Back / Help — mirrors the persistent
/// bottom nav seen on the mid-flow screens.
class GramBottomNav extends StatelessWidget {
  const GramBottomNav({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLowest,
          border: Border(top: BorderSide(color: AppColors.outlineVariant)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _NavItem(
              icon: Icons.home,
              label: uiText(context, 'Home'),
              onTap: () => Navigator.of(context).pushNamedAndRemoveUntil(
                '/my-businesses',
                (route) => false,
              ),
            ),
            _NavItem(
              icon: Icons.arrow_back,
              label: uiText(context, 'Back'),
              onTap: () {
                if (Navigator.of(context).canPop()) {
                  Navigator.of(context).pop();
                }
              },
            ),
            _NavItem(
              icon: Icons.record_voice_over,
              label: uiText(context, 'Help'),
              onTap: () => showVoiceSnack(context, 'Connecting you to help…'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _NavItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.onSurfaceVariant),
            const SizedBox(height: 2),
            Text(label,
                style: AppText.labelLg.copyWith(
                    fontSize: 12, color: AppColors.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

/// Filled pill button (primary CTA style).
class GramPrimaryButton extends StatelessWidget {
  final String label;
  final IconData? trailingIcon;
  final IconData? leadingIcon;
  final VoidCallback onPressed;
  final Color? background;
  final Color? foreground;

  const GramPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.trailingIcon,
    this.leadingIcon,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.touchTargetMin,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: background ?? AppColors.primary,
          foregroundColor: foreground ?? AppColors.onPrimary,
          shape: const StadiumBorder(),
          elevation: 1,
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 20),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                style: AppText.labelLg.copyWith(color: foreground ?? AppColors.onPrimary),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 8),
              Icon(trailingIcon, size: 20),
            ],
          ],
        ),
      ),
    );
  }
}

/// Outlined pill button (secondary CTA style).
class GramOutlineButton extends StatelessWidget {
  final String label;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final VoidCallback onPressed;
  final Color? borderColor;
  final Color? foreground;

  const GramOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
    this.borderColor,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    final color = foreground ?? AppColors.primary;
    return SizedBox(
      width: double.infinity,
      height: AppSpacing.touchTargetMin,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: borderColor ?? AppColors.primary, width: 2),
          shape: const StadiumBorder(),
        ),
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadingIcon != null) ...[
              Icon(leadingIcon, size: 20, color: color),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(label,
                  style: AppText.labelLg.copyWith(color: color),
                  overflow: TextOverflow.ellipsis),
            ),
            if (trailingIcon != null) ...[
              const SizedBox(width: 8),
              Icon(trailingIcon, size: 20, color: color),
            ],
          ],
        ),
      ),
    );
  }
}

/// A simple icon-based illustration block, used in place of the original
/// network illustrations (this build intentionally ships with no images).
class IconIllustration extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? background;
  final Color? foreground;

  const IconIllustration({
    super.key,
    required this.icon,
    this.size = 160,
    this.background,
    this.foreground,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? AppColors.primaryContainer.withOpacity(0.12),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: size * 0.5, color: foreground ?? AppColors.primary),
    );
  }
}

/// A rounded card container matching the surface-container styling.
class GramCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const GramCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: child,
    );
  }
}

/// Step progress label, e.g. "Step 10 of 12".
class StepLabel extends StatelessWidget {
  final int step;
  final int total;
  const StepLabel({super.key, required this.step, required this.total});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Text('Step $step of $total',
          style: AppText.labelLg.copyWith(
              fontSize: 13, color: AppColors.onSurfaceVariant)),
    );
  }
}
