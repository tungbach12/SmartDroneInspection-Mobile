import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_drone_inspection/core/localization/app_localizations_context.dart';
import 'package:smart_drone_inspection/core/localization/locale_provider.dart';
import 'package:smart_drone_inspection/core/theme/app_theme.dart';
import 'package:smart_drone_inspection/core/theme/theme_mode_provider.dart';
import 'package:smart_drone_inspection/shared/widgets/gradient_glass_icons.dart';
import 'package:smart_drone_inspection/shared/widgets/motion_primitives.dart';
import 'package:smart_drone_inspection/shared/widgets/sdi_logo_mark.dart';

/// Shared atmospheric header (or photo hero banner) + responsive form sheet scaffold
/// for Customer auth screens.
class AuthScaffoldLayout extends ConsumerWidget {
  const AuthScaffoldLayout({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.footer,
    this.onBack,
    this.stepIndex,
    this.stepLabels,
    this.heroImageAsset,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? footer;
  final VoidCallback? onBack;
  final int? stepIndex;
  final List<String>? stepLabels;
  final String? heroImageAsset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final hasHero = heroImageAsset != null;

    final sheetBody = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasHero) ...[
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontSize: 27),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
          ],
          const SizedBox(height: 20),
        ],
        child,
        if (footer != null) ...[
          const SizedBox(height: 22),
          Divider(color: scheme.outlineVariant.withValues(alpha: 0.7)),
          const SizedBox(height: 16),
          footer!,
        ],
      ],
    );

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.0, 0.42, 1.0],
                  colors: isDark
                      ? [
                          const Color(0xFF0F1E3A),
                          AppTheme.darkCanvas,
                          AppTheme.darkCanvas,
                        ]
                      : [
                          const Color(0xFFE5EFFD),
                          const Color(0xFFF2F7FE),
                          AppTheme.lightCanvas,
                        ],
                ),
              ),
            ),
          ),
          if (!hasHero)
            Positioned(
              top: -44,
              right: -64,
              child: IgnorePointer(
                child: CustomPaint(
                  size: const Size(270, 270),
                  painter: _AuthOrbitBackdropPainter(
                    primary: scheme.primary.withValues(
                      alpha: isDark ? 0.14 : 0.08,
                    ),
                    teal: AppTheme.irisTeal.withValues(
                      alpha: isDark ? 0.12 : 0.07,
                    ),
                  ),
                ),
              ),
            ),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              if (!isWide && hasHero) {
                return _MobileHeroLayout(
                  constraints: constraints,
                  heroImageAsset: heroImageAsset!,
                  portalLabel: l10n.customerPortalSubtitle,
                  onBack: onBack,
                  sheetBody: sheetBody,
                );
              }
              if (!isWide) {
                return _MobileSkyLayout(
                  headerContent: _AuthHeaderContent(
                    title: title,
                    subtitle: subtitle,
                    onBack: onBack,
                    stepIndex: stepIndex,
                    stepLabels: stepLabels,
                    portalLabel: l10n.customerPortalSubtitle,
                  ),
                  sheetBody: sheetBody,
                );
              }

              return _WideCardLayout(
                constraints: constraints,
                heroImageAsset: heroImageAsset,
                portalLabel: l10n.customerPortalSubtitle,
                headerContent: hasHero
                    ? null
                    : _AuthHeaderContent(
                        title: title,
                        subtitle: subtitle,
                        onBack: onBack,
                        stepIndex: stepIndex,
                        stepLabels: stepLabels,
                        portalLabel: l10n.customerPortalSubtitle,
                      ),
                onBack: onBack,
                sheetBody: sheetBody,
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MobileHeroLayout extends StatelessWidget {
  const _MobileHeroLayout({
    required this.constraints,
    required this.heroImageAsset,
    required this.portalLabel,
    required this.onBack,
    required this.sheetBody,
  });

  final BoxConstraints constraints;
  final String heroImageAsset;
  final String portalLabel;
  final VoidCallback? onBack;
  final Widget sheetBody;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final heroHeight = (constraints.maxHeight * 0.34).clamp(236.0, 336.0);
    const lipRadius = 28.0;

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        SliverToBoxAdapter(
          child: SizedBox(
            height: heroHeight,
            child: Stack(
              fit: StackFit.expand,
              clipBehavior: Clip.none,
              children: [
                _HeroPhotoBackdrop(imageAsset: heroImageAsset),
                SafeArea(
                  bottom: false,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
                        child: _AuthTopUtilityBar(
                          onBack: onBack,
                          portalLabel: portalLabel,
                          overDarkHero: true,
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -1,
                  height: lipRadius + 1,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(lipRadius),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverFillRemaining(
          hasScrollBody: false,
          child: DecoratedBox(
            decoration: BoxDecoration(color: scheme.surface),
            child: SafeArea(
              top: false,
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                    child: MotionEntrance(
                      delay: const Duration(milliseconds: 50),
                      offset: const Offset(0, 10),
                      child: sheetBody,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MobileSkyLayout extends StatelessWidget {
  const _MobileSkyLayout({
    required this.headerContent,
    required this.sheetBody,
  });

  final Widget headerContent;
  final Widget sheetBody;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
                  child: headerContent,
                ),
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: false,
            child: MotionEntrance(
              delay: const Duration(milliseconds: 60),
              offset: const Offset(0, 14),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  border: Border(
                    top: BorderSide(
                      color: scheme.outlineVariant.withValues(
                        alpha: isDark ? 0.9 : 0.8,
                      ),
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: (isDark ? Colors.black : AppTheme.lightInk)
                          .withValues(alpha: isDark ? 0.28 : 0.045),
                      blurRadius: 24,
                      offset: const Offset(0, -6),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                        child: sheetBody,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideCardLayout extends StatelessWidget {
  const _WideCardLayout({
    required this.constraints,
    required this.heroImageAsset,
    required this.portalLabel,
    required this.headerContent,
    required this.onBack,
    required this.sheetBody,
  });

  final BoxConstraints constraints;
  final String? heroImageAsset;
  final String portalLabel;
  final Widget? headerContent;
  final VoidCallback? onBack;
  final Widget sheetBody;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: (constraints.maxHeight - 52).clamp(0.0, double.infinity),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 448),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (headerContent != null) ...[
                    headerContent!,
                    const SizedBox(height: 18),
                  ],
                  MotionEntrance(
                    delay: const Duration(milliseconds: 60),
                    offset: const Offset(0, 14),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: scheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: scheme.outlineVariant),
                        boxShadow: AppTheme.cardShadow(context),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (heroImageAsset != null)
                              SizedBox(
                                height: 196,
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    _HeroPhotoBackdrop(
                                      imageAsset: heroImageAsset!,
                                    ),
                                    Align(
                                      alignment: Alignment.topCenter,
                                      child: Padding(
                                        padding: const EdgeInsets.fromLTRB(
                                          20,
                                          16,
                                          20,
                                          0,
                                        ),
                                        child: _AuthTopUtilityBar(
                                          onBack: onBack,
                                          portalLabel: portalLabel,
                                          overDarkHero: true,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            Padding(
                              padding: EdgeInsets.fromLTRB(
                                26,
                                heroImageAsset != null ? 22 : 26,
                                26,
                                22,
                              ),
                              child: sheetBody,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroPhotoBackdrop extends StatelessWidget {
  const _HeroPhotoBackdrop({required this.imageAsset});

  final String imageAsset;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          imageAsset,
          fit: BoxFit.cover,
          alignment: const Alignment(0.18, -0.12),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 0.36, 0.78, 1.0],
              colors: [
                Color(0xAD081326),
                Color(0x24081326),
                Color(0x5C081326),
                Color(0xBD081326),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthHeaderContent extends StatelessWidget {
  const _AuthHeaderContent({
    required this.title,
    required this.subtitle,
    required this.onBack,
    required this.stepIndex,
    required this.stepLabels,
    required this.portalLabel,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final int? stepIndex;
  final List<String>? stepLabels;
  final String portalLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasBack = onBack != null;

    return MotionEntrance(
      offset: const Offset(0, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _AuthTopUtilityBar(onBack: onBack, portalLabel: portalLabel),
          SizedBox(height: hasBack ? 18 : 22),
          Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontSize: hasBack ? 25 : 28),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 5),
            Text(
              subtitle!,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
            ),
          ],
          if (stepLabels != null &&
              stepIndex != null &&
              stepLabels!.isNotEmpty) ...[
            const SizedBox(height: 16),
            _AuthStepBar(currentStep: stepIndex!, labels: stepLabels!),
          ],
        ],
      ),
    );
  }
}

class _AuthTopUtilityBar extends ConsumerWidget {
  const _AuthTopUtilityBar({
    required this.onBack,
    required this.portalLabel,
    this.overDarkHero = false,
  });

  final VoidCallback? onBack;
  final String portalLabel;
  final bool overDarkHero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    final currentLocale =
        ref.watch(localeNotifierProvider).value ??
        Localizations.localeOf(context);
    final isVietnamese = currentLocale.languageCode == 'vi';

    final controlBg = overDarkHero
        ? Colors.black.withValues(alpha: 0.34)
        : scheme.surface.withValues(alpha: isDark ? 0.85 : 0.94);
    final controlBorder = overDarkHero
        ? Colors.white.withValues(alpha: 0.24)
        : scheme.outlineVariant;
    final brandTextColor = overDarkHero ? Colors.white : scheme.onSurface;
    final dotColor = overDarkHero ? const Color(0xFF38BDF8) : scheme.primary;
    final portalColor = overDarkHero
        ? const Color(0xFFBAE6FD)
        : (isDark ? AppTheme.skyAccent : scheme.primary);

    return Row(
      children: [
        if (onBack != null) ...[
          Material(
            color: controlBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
              side: BorderSide(color: controlBorder),
            ),
            child: InkWell(
              onTap: onBack,
              borderRadius: BorderRadius.circular(11),
              child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 19,
                  color: overDarkHero ? Colors.white : scheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: overDarkHero ? 0.96 : 1),
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: overDarkHero
                  ? Colors.white.withValues(alpha: 0.4)
                  : scheme.outlineVariant,
            ),
            boxShadow: overDarkHero
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : AppTheme.cardShadow(context),
          ),
          child: const Center(child: SdiLogoMark(size: 22)),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text.rich(
                TextSpan(
                  text: 'SDI',
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    color: brandTextColor,
                    height: 1.05,
                  ),
                  children: [
                    TextSpan(
                      text: '.',
                      style: TextStyle(color: dotColor),
                    ),
                  ],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                portalLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: portalColor,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: l10n.themeModeLabel,
          child: Material(
            color: controlBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
              side: BorderSide(color: controlBorder),
            ),
            child: InkWell(
              key: const Key('auth-theme-toggle'),
              onTap: () => ref
                  .read(themeModeNotifierProvider.notifier)
                  .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
              borderRadius: BorderRadius.circular(11),
              child: SizedBox(
                width: 36,
                height: 36,
                child: Center(
                  child: isDark
                      ? const GlassSunIcon(size: 18)
                      : const GlassMoonIcon(size: 18),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Tooltip(
          message: l10n.language,
          child: Material(
            color: controlBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
              side: BorderSide(color: controlBorder),
            ),
            child: InkWell(
              key: const Key('auth-locale-toggle'),
              onTap: () => ref
                  .read(localeNotifierProvider.notifier)
                  .setLocale(
                    isVietnamese ? const Locale('en') : const Locale('vi'),
                  ),
              borderRadius: BorderRadius.circular(11),
              child: SizedBox(
                height: 36,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.language_rounded,
                        size: 15,
                        color: overDarkHero
                            ? const Color(0xFF7DD3FC)
                            : scheme.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isVietnamese ? 'VI' : 'EN',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: overDarkHero ? Colors.white : scheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthStepBar extends StatelessWidget {
  const _AuthStepBar({required this.currentStep, required this.labels});

  final int currentStep;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = scheme.brightness == Brightness.dark;
    return Row(
      children: [
        for (int i = 0; i < labels.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: i == currentStep
                    ? scheme.primaryContainer
                    : i < currentStep
                    ? AppTheme.success.withValues(alpha: isDark ? 0.18 : 0.1)
                    : scheme.surface.withValues(alpha: isDark ? 0.9 : 0.94),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: i == currentStep
                      ? scheme.primary.withValues(alpha: 0.45)
                      : i < currentStep
                      ? AppTheme.success.withValues(alpha: 0.35)
                      : scheme.outlineVariant,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: i < currentStep
                          ? AppTheme.success
                          : i == currentStep
                          ? scheme.primary
                          : scheme.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: i < currentStep
                          ? const Icon(
                              Icons.check_rounded,
                              size: 13,
                              color: Colors.white,
                            )
                          : Text(
                              '${i + 1}',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: i == currentStep
                                    ? Colors.white
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: i == currentStep
                            ? scheme.onPrimaryContainer
                            : i < currentStep
                            ? AppTheme.success
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Reusable alert banner styled with crisp status colors on auth screens.
class AuthStatusBanner extends StatelessWidget {
  const AuthStatusBanner({
    super.key,
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = isError ? scheme.error : AppTheme.success;
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: color,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthOrbitBackdropPainter extends CustomPainter {
  _AuthOrbitBackdropPainter({required this.primary, required this.teal});

  final Color primary;
  final Color teal;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.62, size.height * 0.38);
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = primary;

    canvas.drawCircle(center, 72, ringPaint);
    canvas.drawCircle(
      center,
      114,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = teal,
    );
    canvas.drawCircle(
      center,
      154,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = primary.withValues(alpha: primary.a * 0.6),
    );
  }

  @override
  bool shouldRepaint(covariant _AuthOrbitBackdropPainter oldDelegate) =>
      oldDelegate.primary != primary || oldDelegate.teal != teal;
}
