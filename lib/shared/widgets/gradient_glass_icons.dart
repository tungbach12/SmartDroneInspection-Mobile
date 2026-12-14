import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// Color tones matching SmartDroneInspection Web's Style 5 Gradient Glass SVG set.
enum GlassTone { blue, cyan, emerald, amber, indigo, rose, slate }

class GlassTonePalette {
  const GlassTonePalette({
    required this.g1,
    required this.g2,
    required this.lightColor,
    required this.darkColor,
  });

  final Color g1;
  final Color g2;
  final Color lightColor;
  final Color darkColor;
}

const Map<GlassTone, GlassTonePalette> glassTonePalettes = {
  GlassTone.blue: GlassTonePalette(
    g1: Color(0xFF3758F9),
    g2: Color(0xFF38BDF8),
    lightColor: Color(0xFF3758F9),
    darkColor: Color(0xFF5B7BFF),
  ),
  GlassTone.cyan: GlassTonePalette(
    g1: Color(0xFF0284C7),
    g2: Color(0xFF2DD4BF),
    lightColor: Color(0xFF0891B2),
    darkColor: Color(0xFF22D3EE),
  ),
  GlassTone.emerald: GlassTonePalette(
    g1: Color(0xFF059669),
    g2: Color(0xFF34D399),
    lightColor: Color(0xFF15803D),
    darkColor: Color(0xFF4ADE80),
  ),
  GlassTone.amber: GlassTonePalette(
    g1: Color(0xFFD97706),
    g2: Color(0xFFFBBF24),
    lightColor: Color(0xFFB45309),
    darkColor: Color(0xFFFBBF24),
  ),
  GlassTone.indigo: GlassTonePalette(
    g1: Color(0xFF4F46E5),
    g2: Color(0xFFA78BFA),
    lightColor: Color(0xFF4F46E5),
    darkColor: Color(0xFF818CF8),
  ),
  GlassTone.rose: GlassTonePalette(
    g1: Color(0xFFE11D48),
    g2: Color(0xFFFB7185),
    lightColor: Color(0xFFDC2626),
    darkColor: Color(0xFFF87171),
  ),
  GlassTone.slate: GlassTonePalette(
    g1: Color(0xFF475569),
    g2: Color(0xFF94A3B8),
    lightColor: Color(0xFF52525B),
    darkColor: Color(0xFFA1A1AA),
  ),
};

enum GlassIconKind {
  dashboard,
  drone,
  permit,
  inspection,
  aiFindings,
  report,
  payment,
  warning,
  airspace,
  restrictedZone,
  asset,
  contract,
  schedule,
  chat,
  bell,
  search,
  sun,
  moon,
  user,
  users,
  security,
  settings,
  palette,
  charts,
  checklist,
  catalog,
  inbox,
  logout,
}

GlassTone defaultToneForGlassIcon(GlassIconKind kind) => switch (kind) {
  GlassIconKind.dashboard ||
  GlassIconKind.permit ||
  GlassIconKind.report ||
  GlassIconKind.asset ||
  GlassIconKind.schedule ||
  GlassIconKind.search ||
  GlassIconKind.user ||
  GlassIconKind.inbox => GlassTone.blue,
  GlassIconKind.drone ||
  GlassIconKind.contract ||
  GlassIconKind.chat ||
  GlassIconKind.users ||
  GlassIconKind.catalog => GlassTone.cyan,
  GlassIconKind.inspection ||
  GlassIconKind.aiFindings ||
  GlassIconKind.moon ||
  GlassIconKind.settings ||
  GlassIconKind.palette ||
  GlassIconKind.charts => GlassTone.indigo,
  GlassIconKind.payment ||
  GlassIconKind.security ||
  GlassIconKind.checklist => GlassTone.emerald,
  GlassIconKind.warning ||
  GlassIconKind.restrictedZone ||
  GlassIconKind.bell ||
  GlassIconKind.sun => GlassTone.amber,
  GlassIconKind.airspace || GlassIconKind.logout => GlassTone.rose,
};

/// Style 5 Gradient Glass squircle badge matching Frontend `GlassIconBadge`.
class GlassIconBadge extends StatelessWidget {
  const GlassIconBadge({
    super.key,
    required this.child,
    this.size = 40,
    this.borderRadius = 12,
    this.muted = false,
    this.tone = GlassTone.blue,
  });

  final Widget child;
  final double size;
  final double borderRadius;
  final bool muted;
  final GlassTone tone;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : const Color(0xFF18181B).withValues(alpha: 0.08),
        ),
        color: muted
            ? (isDark
                  ? Colors.white.withValues(alpha: 0.03)
                  : const Color(0xFFF9FAFB))
            : null,
        gradient: muted
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? const [Color(0xFF22232A), Color(0xFF17171C)]
                    : [
                        Colors.white.withValues(alpha: 0.94),
                        const Color(0xFFF3F4F6),
                      ],
              ),
        boxShadow: muted
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.08),
                  blurRadius: isDark ? 16 : 12,
                  offset: Offset(0, isDark ? 6 : 4),
                ),
              ],
      ),
      alignment: Alignment.center,
      child: Opacity(opacity: muted ? 0.78 : 1, child: child),
    );
  }
}

/// Vector renderer for SmartDroneInspection Web's Style 5 Gradient Glass SVG set.
class GlassSvgIcon extends StatelessWidget {
  const GlassSvgIcon(
    this.kind, {
    super.key,
    this.size = 18,
    this.tone,
    this.muted = false,
  });

  final GlassIconKind kind;
  final double size;
  final GlassTone? tone;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final resolvedTone = muted
        ? GlassTone.slate
        : (tone ?? defaultToneForGlassIcon(kind));
    final palette = glassTonePalettes[resolvedTone]!;
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox.square(
        dimension: size,
        child: Opacity(
          opacity: muted ? 0.82 : 1.0,
          child: CustomPaint(
            painter: _GlassSvgPainter(
              kind: kind,
              g1: palette.g1,
              g2: palette.g2,
            ),
          ),
        ),
      ),
    );
  }
}

class GlassDashboardIcon extends StatelessWidget {
  const GlassDashboardIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.dashboard, size: size, muted: muted);
}

class GlassDroneIcon extends StatelessWidget {
  const GlassDroneIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.drone, size: size, muted: muted);
}

class GlassPermitIcon extends StatelessWidget {
  const GlassPermitIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.permit, size: size, muted: muted);
}

class GlassInspectionIcon extends StatelessWidget {
  const GlassInspectionIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.inspection, size: size, muted: muted);
}

class GlassAiFindingsIcon extends StatelessWidget {
  const GlassAiFindingsIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.aiFindings, size: size, muted: muted);
}

class GlassReportIcon extends StatelessWidget {
  const GlassReportIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.report, size: size, muted: muted);
}

class GlassPaymentIcon extends StatelessWidget {
  const GlassPaymentIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.payment, size: size, muted: muted);
}

class GlassWarningIcon extends StatelessWidget {
  const GlassWarningIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.warning, size: size, muted: muted);
}

class GlassAirspaceIcon extends StatelessWidget {
  const GlassAirspaceIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.airspace, size: size, muted: muted);
}

class GlassRestrictedZoneIcon extends StatelessWidget {
  const GlassRestrictedZoneIcon({
    super.key,
    this.size = 18,
    this.muted = false,
  });
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.restrictedZone, size: size, muted: muted);
}

class GlassAssetIcon extends StatelessWidget {
  const GlassAssetIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.asset, size: size, muted: muted);
}

class GlassContractIcon extends StatelessWidget {
  const GlassContractIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.contract, size: size, muted: muted);
}

class GlassScheduleIcon extends StatelessWidget {
  const GlassScheduleIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.schedule, size: size, muted: muted);
}

class GlassChatIcon extends StatelessWidget {
  const GlassChatIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.chat, size: size, muted: muted);
}

class GlassBellIcon extends StatelessWidget {
  const GlassBellIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.bell, size: size, muted: muted);
}

class GlassSearchIcon extends StatelessWidget {
  const GlassSearchIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.search, size: size, muted: muted);
}

class GlassSunIcon extends StatelessWidget {
  const GlassSunIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.sun, size: size, muted: muted);
}

class GlassMoonIcon extends StatelessWidget {
  const GlassMoonIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.moon, size: size, muted: muted);
}

class GlassUserIcon extends StatelessWidget {
  const GlassUserIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.user, size: size, muted: muted);
}

class GlassUsersIcon extends StatelessWidget {
  const GlassUsersIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.users, size: size, muted: muted);
}

class GlassSecurityIcon extends StatelessWidget {
  const GlassSecurityIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.security, size: size, muted: muted);
}

class GlassSettingsIcon extends StatelessWidget {
  const GlassSettingsIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.settings, size: size, muted: muted);
}

class GlassPaletteIcon extends StatelessWidget {
  const GlassPaletteIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.palette, size: size, muted: muted);
}

class GlassChartsIcon extends StatelessWidget {
  const GlassChartsIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.charts, size: size, muted: muted);
}

class GlassChecklistIcon extends StatelessWidget {
  const GlassChecklistIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.checklist, size: size, muted: muted);
}

class GlassCatalogIcon extends StatelessWidget {
  const GlassCatalogIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.catalog, size: size, muted: muted);
}

class GlassInboxIcon extends StatelessWidget {
  const GlassInboxIcon({super.key, this.size = 20, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.inbox, size: size, muted: muted);
}

class GlassLogoutIcon extends StatelessWidget {
  const GlassLogoutIcon({super.key, this.size = 18, this.muted = false});
  final double size;
  final bool muted;
  @override
  Widget build(BuildContext context) =>
      GlassSvgIcon(GlassIconKind.logout, size: size, muted: muted);
}

class _GlassSvgPainter extends CustomPainter {
  const _GlassSvgPainter({
    required this.kind,
    required this.g1,
    required this.g2,
  });

  final GlassIconKind kind;
  final Color g1;
  final Color g2;

  Shader _grad([double alpha = 1.0]) => ui.Gradient.linear(
    const Offset(3, 3),
    const Offset(21, 21),
    [g1.withValues(alpha: alpha), g2.withValues(alpha: alpha)],
  );

  Paint _fill([double alpha = 1.0]) => Paint()
    ..style = PaintingStyle.fill
    ..shader = _grad(alpha);

  Paint _stroke(
    double width, {
    StrokeCap cap = StrokeCap.butt,
    StrokeJoin join = StrokeJoin.miter,
  }) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = cap
    ..strokeJoin = join
    ..shader = _grad();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);

    switch (kind) {
      case GlassIconKind.dashboard:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(3.5, 3.5, 7.8, 9.5),
            const Radius.circular(2.4),
          ),
          _fill(),
        );
        final topRight = RRect.fromRectAndRadius(
          const Rect.fromLTWH(12.7, 3.5, 7.8, 5.5),
          const Radius.circular(2.2),
        );
        canvas.drawRRect(topRight, _fill(0.32));
        canvas.drawRRect(topRight, _stroke(1.2));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(12.7, 10.8, 7.8, 9.7),
            const Radius.circular(2.4),
          ),
          _fill(),
        );
        final bottomLeft = RRect.fromRectAndRadius(
          const Rect.fromLTWH(3.5, 14.8, 7.8, 5.7),
          const Radius.circular(2.2),
        );
        canvas.drawRRect(bottomLeft, _fill(0.32));
        canvas.drawRRect(bottomLeft, _stroke(1.2));

      case GlassIconKind.drone:
        for (final c in const [
          Offset(6, 6),
          Offset(18, 6),
          Offset(6, 18),
          Offset(18, 18),
        ]) {
          canvas.drawCircle(c, 2.9, _fill(0.28));
          canvas.drawCircle(c, 2.9, _stroke(1.3));
        }
        final armPaint = _stroke(1.8, cap: StrokeCap.round);
        canvas.drawLine(const Offset(8, 8), const Offset(10, 10), armPaint);
        canvas.drawLine(const Offset(16, 8), const Offset(14, 10), armPaint);
        canvas.drawLine(const Offset(8, 16), const Offset(10, 14), armPaint);
        canvas.drawLine(const Offset(16, 16), const Offset(14, 14), armPaint);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(9.2, 9.2, 5.6, 5.6),
            const Radius.circular(1.8),
          ),
          _fill(),
        );

      case GlassIconKind.permit:
        final shield = Path()
          ..moveTo(12, 3)
          ..lineTo(19.2, 5.9)
          ..lineTo(19.2, 11.6)
          ..cubicTo(19.2, 16.1, 16.2, 19.7, 12, 21.1)
          ..cubicTo(7.8, 19.7, 4.8, 16.1, 4.8, 11.6)
          ..lineTo(4.8, 5.9)
          ..close();
        canvas.drawPath(shield, _fill(0.24));
        canvas.drawPath(shield, _stroke(1.5));
        final check = Path()
          ..moveTo(9, 12.2)
          ..lineTo(11, 14.2)
          ..lineTo(15.2, 10);
        canvas.drawPath(
          check,
          _stroke(2.0, cap: StrokeCap.round, join: StrokeJoin.round),
        );

      case GlassIconKind.inspection:
        canvas.drawCircle(const Offset(12, 12), 7.8, _fill(0.22));
        canvas.drawCircle(const Offset(12, 12), 7.8, _stroke(1.5));
        canvas.drawCircle(const Offset(12, 12), 3.4, _fill());
        final p = _stroke(1.7, cap: StrokeCap.round);
        canvas.drawLine(const Offset(12, 2.5), const Offset(12, 5.5), p);
        canvas.drawLine(const Offset(12, 18.5), const Offset(12, 21.5), p);
        canvas.drawLine(const Offset(2.5, 12), const Offset(5.5, 12), p);
        canvas.drawLine(const Offset(18.5, 12), const Offset(21.5, 12), p);

      case GlassIconKind.aiFindings:
        final brackets = Path()
          ..moveTo(4.5, 8.5)
          ..lineTo(4.5, 6)
          ..arcToPoint(const Offset(6, 4.5), radius: const Radius.circular(1.5))
          ..lineTo(8.5, 4.5)
          ..moveTo(15.5, 4.5)
          ..lineTo(18, 4.5)
          ..arcToPoint(
            const Offset(19.5, 6),
            radius: const Radius.circular(1.5),
          )
          ..lineTo(19.5, 8.5)
          ..moveTo(19.5, 15.5)
          ..lineTo(19.5, 18)
          ..arcToPoint(
            const Offset(18, 19.5),
            radius: const Radius.circular(1.5),
          )
          ..lineTo(15.5, 19.5)
          ..moveTo(8.5, 19.5)
          ..lineTo(6, 19.5)
          ..arcToPoint(
            const Offset(4.5, 18),
            radius: const Radius.circular(1.5),
          )
          ..lineTo(4.5, 15.5);
        canvas.drawPath(brackets, _stroke(1.8, cap: StrokeCap.round));
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(7.5, 8, 9, 8),
            const Radius.circular(2),
          ),
          _fill(),
        );
        canvas.drawLine(
          const Offset(7.5, 12),
          const Offset(16.5, 12),
          Paint()
            ..color = Colors.white.withValues(alpha: 0.85)
            ..strokeWidth = 1.5,
        );

      case GlassIconKind.report:
        final doc = _foldedDocPath(5, 3.5, 18.5, 21, 13.8, 8.2, 1.5);
        canvas.drawPath(doc, _fill(0.22));
        canvas.drawPath(doc, _stroke(1.5));
        final fold = Path()
          ..moveTo(14, 3.5)
          ..lineTo(14, 8)
          ..lineTo(18.5, 8);
        canvas.drawPath(fold, _stroke(1.5, join: StrokeJoin.round));
        final check = Path()
          ..moveTo(8.8, 13.5)
          ..lineTo(10.7, 15.4)
          ..lineTo(15, 11);
        canvas.drawPath(
          check,
          _stroke(1.9, cap: StrokeCap.round, join: StrokeJoin.round),
        );

      case GlassIconKind.payment:
        final card = RRect.fromRectAndRadius(
          const Rect.fromLTWH(3, 5.5, 18, 13),
          const Radius.circular(2.8),
        );
        canvas.drawRRect(card, _fill(0.24));
        canvas.drawRRect(card, _stroke(1.5));
        canvas.drawLine(
          const Offset(3, 10),
          const Offset(21, 10),
          _stroke(1.6),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(6.5, 13.2, 5, 2),
            const Radius.circular(1),
          ),
          _fill(),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(14.5, 12.5, 3.5, 3.5),
            const Radius.circular(0.8),
          ),
          _fill(),
        );

      case GlassIconKind.warning:
        final tri = Path()
          ..moveTo(10.4, 4.3)
          ..lineTo(3.5, 16.5)
          ..arcToPoint(
            const Offset(5.1, 19.3),
            radius: const Radius.circular(1.9),
            clockwise: false,
          )
          ..lineTo(18.9, 19.3)
          ..arcToPoint(
            const Offset(20.5, 16.5),
            radius: const Radius.circular(1.9),
            clockwise: false,
          )
          ..lineTo(13.6, 4.3)
          ..arcToPoint(
            const Offset(10.4, 4.3),
            radius: const Radius.circular(1.9),
            clockwise: false,
          )
          ..close();
        canvas.drawPath(tri, _fill(0.25));
        canvas.drawPath(tri, _stroke(1.5));
        canvas.drawLine(
          const Offset(12, 9.2),
          const Offset(12, 13.3),
          _stroke(2.0, cap: StrokeCap.round),
        );
        canvas.drawCircle(const Offset(12, 16), 1.0, _fill());

      case GlassIconKind.airspace:
        canvas.drawCircle(const Offset(12, 12), 8.5, _fill(0.20));
        canvas.drawCircle(const Offset(12, 12), 8.5, _stroke(1.5));
        canvas.drawCircle(const Offset(12, 12), 4.5, _fill(0.30));
        canvas.drawCircle(const Offset(12, 12), 4.5, _stroke(1.3));
        canvas.drawLine(
          const Offset(12, 12),
          const Offset(17.5, 6.5),
          _stroke(1.8, cap: StrokeCap.round),
        );
        canvas.drawCircle(const Offset(12, 12), 1.5, _fill());

      case GlassIconKind.restrictedZone:
        canvas.drawCircle(const Offset(12, 12), 8.8, _fill(0.16));
        canvas.drawCircle(const Offset(12, 12), 8.8, _stroke(1.6));
        _drawDashedCircle(
          canvas,
          const Offset(12, 12),
          4.8,
          _stroke(1.25),
          dashSegments: 7,
        );
        canvas.drawLine(
          const Offset(12, 8.2),
          const Offset(12, 12.5),
          _stroke(1.8, cap: StrokeCap.round),
        );
        canvas.drawCircle(const Offset(12, 15.3), 1.05, _fill());

      case GlassIconKind.asset:
        final tower = RRect.fromRectAndCorners(
          const Rect.fromLTWH(4.5, 4, 11, 16),
          topLeft: const Radius.circular(1.5),
          topRight: const Radius.circular(1.5),
        );
        canvas.drawRRect(tower, _fill(0.24));
        canvas.drawRRect(tower, _stroke(1.5));
        final wing = RRect.fromRectAndCorners(
          const Rect.fromLTWH(15.5, 9.5, 4, 10.5),
          topRight: const Radius.circular(1.5),
        );
        canvas.drawRRect(wing, _fill(0.14));
        final wingStroke = Path()
          ..moveTo(15.5, 9.5)
          ..lineTo(18, 9.5)
          ..arcToPoint(
            const Offset(19.5, 11),
            radius: const Radius.circular(1.5),
          )
          ..lineTo(19.5, 20);
        canvas.drawPath(wingStroke, _stroke(1.5));
        final linePaint = _stroke(1.5, cap: StrokeCap.round);
        canvas.drawLine(
          const Offset(2.5, 20),
          const Offset(21.5, 20),
          linePaint,
        );
        canvas.drawLine(const Offset(8, 8.5), const Offset(12, 8.5), linePaint);
        canvas.drawLine(const Offset(8, 12), const Offset(12, 12), linePaint);
        canvas.drawLine(
          const Offset(8, 15.5),
          const Offset(12, 15.5),
          linePaint,
        );

      case GlassIconKind.contract:
        final contract = _foldedDocPath(4.5, 4, 19, 21, 15, 8, 1.5);
        canvas.drawPath(contract, _fill(0.22));
        canvas.drawPath(contract, _stroke(1.5));
        final corner = Path()
          ..moveTo(15, 4)
          ..lineTo(15, 8)
          ..lineTo(19, 8);
        canvas.drawPath(corner, _stroke(1.6, cap: StrokeCap.round));
        final ink = _stroke(1.6, cap: StrokeCap.round);
        canvas.drawLine(const Offset(8, 11.5), const Offset(15.5, 11.5), ink);
        canvas.drawLine(const Offset(8, 15), const Offset(12.5, 15), ink);
        canvas.drawCircle(const Offset(15.8, 16.5), 1.6, _fill());

      case GlassIconKind.schedule:
        final cal = RRect.fromRectAndRadius(
          const Rect.fromLTWH(3.5, 5, 17, 15.5),
          const Radius.circular(2.6),
        );
        canvas.drawRRect(cal, _fill(0.22));
        canvas.drawRRect(cal, _stroke(1.5));
        final bar = _stroke(1.7, cap: StrokeCap.round);
        canvas.drawLine(const Offset(3.5, 9.8), const Offset(20.5, 9.8), bar);
        canvas.drawLine(const Offset(8, 3), const Offset(8, 6.2), bar);
        canvas.drawLine(const Offset(16, 3), const Offset(16, 6.2), bar);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(7.5, 12.8, 3.8, 3.2),
            const Radius.circular(0.9),
          ),
          _fill(),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(13, 12.8, 3.8, 3.2),
            const Radius.circular(0.9),
          ),
          _fill(0.45),
        );

      case GlassIconKind.chat:
        final bubble = Path()
          ..moveTo(4.5, 6.5)
          ..arcToPoint(const Offset(7, 4), radius: const Radius.circular(2.5))
          ..lineTo(17, 4)
          ..arcToPoint(
            const Offset(19.5, 6.5),
            radius: const Radius.circular(2.5),
          )
          ..lineTo(19.5, 14)
          ..arcToPoint(
            const Offset(17, 16.5),
            radius: const Radius.circular(2.5),
          )
          ..lineTo(10, 16.5)
          ..lineTo(5.8, 19.7)
          ..arcToPoint(
            const Offset(4.9, 19.2),
            radius: const Radius.circular(0.6),
          )
          ..lineTo(4.9, 16.4)
          ..arcToPoint(
            const Offset(4.5, 14),
            radius: const Radius.circular(2.5),
          )
          ..close();
        canvas.drawPath(bubble, _fill(0.24));
        canvas.drawPath(bubble, _stroke(1.5));
        final lines = _stroke(1.7, cap: StrokeCap.round);
        canvas.drawLine(const Offset(8.5, 9.3), const Offset(15.5, 9.3), lines);
        canvas.drawLine(const Offset(8.5, 12.3), const Offset(13, 12.3), lines);

      case GlassIconKind.bell:
        final bell = Path()
          ..moveTo(17.5, 10)
          ..arcToPoint(
            const Offset(6.5, 10),
            radius: const Radius.circular(5.5),
            clockwise: false,
          )
          ..cubicTo(6.5, 13.2, 5.2, 15, 4.3, 16)
          ..lineTo(19.7, 16)
          ..cubicTo(18.8, 15, 17.5, 13.2, 17.5, 10)
          ..close();
        canvas.drawPath(bell, _fill(0.25));
        canvas.drawPath(bell, _stroke(1.5, join: StrokeJoin.round));
        final clapper = Path()
          ..moveTo(9.8, 18.5)
          ..arcToPoint(
            const Offset(14.2, 18.5),
            radius: const Radius.circular(2.4),
            clockwise: false,
          );
        canvas.drawPath(clapper, _stroke(1.7, cap: StrokeCap.round));
        canvas.drawLine(
          const Offset(12, 3.2),
          const Offset(12, 4.5),
          _stroke(1.7, cap: StrokeCap.round),
        );

      case GlassIconKind.search:
        canvas.drawCircle(const Offset(10.8, 10.8), 6.8, _fill(0.20));
        canvas.drawCircle(const Offset(10.8, 10.8), 6.8, _stroke(1.6));
        canvas.drawLine(
          const Offset(16, 16),
          const Offset(20.2, 20.2),
          _stroke(1.9, cap: StrokeCap.round),
        );

      case GlassIconKind.sun:
        canvas.drawCircle(const Offset(12, 12), 4.6, _fill(0.32));
        canvas.drawCircle(const Offset(12, 12), 4.6, _stroke(1.6));
        final ray = _stroke(1.7, cap: StrokeCap.round);
        for (final seg in const [
          (Offset(12, 2.5), Offset(12, 4.7)),
          (Offset(12, 19.3), Offset(12, 21.5)),
          (Offset(4.8, 4.8), Offset(6.4, 6.4)),
          (Offset(17.6, 17.6), Offset(19.2, 19.2)),
          (Offset(2.5, 12), Offset(4.7, 12)),
          (Offset(19.3, 12), Offset(21.5, 12)),
          (Offset(4.8, 19.2), Offset(6.4, 17.6)),
          (Offset(17.6, 6.4), Offset(19.2, 4.8)),
        ]) {
          canvas.drawLine(seg.$1, seg.$2, ray);
        }

      case GlassIconKind.moon:
        final crescent = Path()
          ..moveTo(19.4, 13.8)
          ..arcToPoint(
            const Offset(10.2, 4.6),
            radius: const Radius.circular(7.6),
          )
          ..arcToPoint(
            const Offset(19.4, 13.8),
            radius: const Radius.circular(7.8),
            largeArc: true,
            clockwise: false,
          )
          ..close();
        canvas.drawPath(crescent, _fill(0.28));
        canvas.drawPath(crescent, _stroke(1.6, join: StrokeJoin.round));

      case GlassIconKind.user:
        canvas.drawCircle(const Offset(12, 7.5), 3.6, _fill(0.28));
        canvas.drawCircle(const Offset(12, 7.5), 3.6, _stroke(1.5));
        final torso = Path()
          ..moveTo(5, 19.2)
          ..cubicTo(5, 16.2, 8.1, 14, 12, 14)
          ..cubicTo(15.9, 14, 19, 16.2, 19, 19.2)
          ..close();
        canvas.drawPath(torso, _fill(0.20));
        final torsoStroke = Path()
          ..moveTo(5, 19.2)
          ..cubicTo(5, 16.2, 8.1, 14, 12, 14)
          ..cubicTo(15.9, 14, 19, 16.2, 19, 19.2);
        canvas.drawPath(torsoStroke, _stroke(1.5, cap: StrokeCap.round));

      case GlassIconKind.users:
        canvas.drawCircle(const Offset(9.2, 7.8), 3.2, _fill(0.28));
        canvas.drawCircle(const Offset(9.2, 7.8), 3.2, _stroke(1.5));
        final mainUser = Path()
          ..moveTo(3.5, 18.8)
          ..cubicTo(3.5, 16.2, 6, 14.2, 9.2, 14.2)
          ..cubicTo(12.4, 14.2, 14.9, 16.2, 14.9, 18.8)
          ..close();
        canvas.drawPath(mainUser, _fill(0.20));
        final usersStroke = Path()
          ..moveTo(3.5, 18.8)
          ..cubicTo(3.5, 16.2, 6, 14.2, 9.2, 14.2)
          ..cubicTo(12.4, 14.2, 14.9, 16.2, 14.9, 18.8)
          ..moveTo(15.4, 5.4)
          ..arcToPoint(
            const Offset(15.4, 10.6),
            radius: const Radius.circular(2.7),
          )
          ..moveTo(17.2, 14.5)
          ..cubicTo(19.2, 15.1, 20.5, 16.5, 20.5, 18.3);
        canvas.drawPath(usersStroke, _stroke(1.5, cap: StrokeCap.round));

      case GlassIconKind.security:
        final body = RRect.fromRectAndRadius(
          const Rect.fromLTWH(4.5, 10.2, 15, 10.3),
          const Radius.circular(2.6),
        );
        canvas.drawRRect(body, _fill(0.24));
        canvas.drawRRect(body, _stroke(1.5));
        final shackle = Path()
          ..moveTo(8, 10.2)
          ..lineTo(8, 7.6)
          ..arcToPoint(const Offset(16, 7.6), radius: const Radius.circular(4))
          ..lineTo(16, 10.2);
        canvas.drawPath(shackle, _stroke(1.6, cap: StrokeCap.round));
        canvas.drawCircle(const Offset(12, 15.3), 1.5, _fill());

      case GlassIconKind.settings:
        final track = _stroke(1.6, cap: StrokeCap.round);
        canvas.drawLine(const Offset(4.5, 7.5), const Offset(19.5, 7.5), track);
        canvas.drawLine(
          const Offset(4.5, 16.5),
          const Offset(19.5, 16.5),
          track,
        );
        canvas.drawCircle(const Offset(9, 7.5), 2.6, _fill(0.32));
        canvas.drawCircle(const Offset(9, 7.5), 2.6, _stroke(1.5));
        canvas.drawCircle(const Offset(15, 16.5), 2.6, _fill(0.32));
        canvas.drawCircle(const Offset(15, 16.5), 2.6, _stroke(1.5));

      case GlassIconKind.palette:
        final pal = Path()
          ..moveTo(12, 3.2)
          ..cubicTo(7.1, 3.2, 3.2, 7.1, 3.2, 12)
          ..cubicTo(3.2, 16.9, 7.1, 20.8, 12, 20.8)
          ..cubicTo(13.2, 20.8, 13.9, 20, 13.9, 19)
          ..cubicTo(13.9, 18.5, 13.7, 18.1, 13.4, 17.7)
          ..cubicTo(13.1, 17.3, 13, 17, 13, 16.5)
          ..cubicTo(13, 15.5, 13.8, 14.7, 14.8, 14.7)
          ..lineTo(16.8, 14.7)
          ..cubicTo(19, 14.7, 20.8, 12.9, 20.8, 10.7)
          ..cubicTo(20.8, 6.5, 16.8, 3.2, 12, 3.2)
          ..close();
        canvas.drawPath(pal, _fill(0.22));
        canvas.drawPath(pal, _stroke(1.5));
        canvas.drawCircle(const Offset(8, 10.2), 1.3, _fill());
        canvas.drawCircle(const Offset(11.5, 7.5), 1.3, _fill());
        canvas.drawCircle(const Offset(15.5, 9.5), 1.3, _fill());

      case GlassIconKind.charts:
        canvas.drawCircle(const Offset(12, 12), 8.5, _fill(0.20));
        canvas.drawCircle(const Offset(12, 12), 8.5, _stroke(1.5));
        final spokes = Path()
          ..moveTo(12, 3.5)
          ..lineTo(12, 12)
          ..lineTo(18, 18);
        canvas.drawPath(
          spokes,
          _stroke(1.7, cap: StrokeCap.round, join: StrokeJoin.round),
        );
        canvas.drawLine(
          const Offset(12, 12),
          const Offset(20.5, 12),
          _stroke(1.5, cap: StrokeCap.round),
        );

      case GlassIconKind.checklist:
        final clip = RRect.fromRectAndRadius(
          const Rect.fromLTWH(4, 3.5, 16, 17),
          const Radius.circular(2.8),
        );
        canvas.drawRRect(clip, _fill(0.22));
        canvas.drawRRect(clip, _stroke(1.5));
        final marks = Path()
          ..moveTo(8, 9.2)
          ..lineTo(9.6, 10.8)
          ..lineTo(12.8, 7.6)
          ..moveTo(8, 14.8)
          ..lineTo(16, 14.8);
        canvas.drawPath(
          marks,
          _stroke(1.7, cap: StrokeCap.round, join: StrokeJoin.round),
        );

      case GlassIconKind.catalog:
        final hex = Path()
          ..moveTo(12, 3.5)
          ..lineTo(20, 7.8)
          ..lineTo(20, 16.2)
          ..lineTo(12, 20.5)
          ..lineTo(4, 16.2)
          ..lineTo(4, 7.8)
          ..close();
        canvas.drawPath(hex, _fill(0.22));
        canvas.drawPath(hex, _stroke(1.5, join: StrokeJoin.round));
        final inner = Path()
          ..moveTo(4, 7.8)
          ..lineTo(12, 12.2)
          ..lineTo(20, 7.8)
          ..moveTo(12, 12.2)
          ..lineTo(12, 20.5);
        canvas.drawPath(inner, _stroke(1.5, join: StrokeJoin.round));

      case GlassIconKind.inbox:
        final tray = Path()
          ..moveTo(4.5, 13)
          ..lineTo(6.7, 6.2)
          ..arcToPoint(const Offset(8.4, 5), radius: const Radius.circular(1.8))
          ..lineTo(15.6, 5)
          ..arcToPoint(
            const Offset(17.3, 6.2),
            radius: const Radius.circular(1.8),
          )
          ..lineTo(19.5, 13)
          ..lineTo(19.5, 18)
          ..arcToPoint(
            const Offset(17.7, 19.8),
            radius: const Radius.circular(1.8),
          )
          ..lineTo(6.3, 19.8)
          ..arcToPoint(
            const Offset(4.5, 18),
            radius: const Radius.circular(1.8),
          )
          ..close();
        canvas.drawPath(tray, _fill(0.22));
        canvas.drawPath(tray, _stroke(1.5, join: StrokeJoin.round));
        final lip = Path()
          ..moveTo(4.5, 13)
          ..lineTo(8.7, 13)
          ..lineTo(10, 15.1)
          ..lineTo(14, 15.1)
          ..lineTo(15.3, 13)
          ..lineTo(19.5, 13);
        canvas.drawPath(lip, _stroke(1.5, join: StrokeJoin.round));

      case GlassIconKind.logout:
        final frame = Path()
          ..moveTo(10, 4.5)
          ..lineTo(6.5, 4.5)
          ..arcToPoint(
            const Offset(4.5, 6.5),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(4.5, 17.5)
          ..arcToPoint(
            const Offset(6.5, 19.5),
            radius: const Radius.circular(2),
            clockwise: false,
          )
          ..lineTo(10, 19.5);
        canvas.drawPath(frame, _stroke(1.6, cap: StrokeCap.round));
        final arrow = Path()
          ..moveTo(10, 12)
          ..lineTo(19.5, 12)
          ..moveTo(16.3, 8.8)
          ..lineTo(19.5, 12)
          ..lineTo(16.3, 15.2);
        canvas.drawPath(
          arrow,
          _stroke(1.7, cap: StrokeCap.round, join: StrokeJoin.round),
        );
    }

    canvas.restore();
  }

  Path _foldedDocPath(
    double left,
    double top,
    double right,
    double bottom,
    double foldX,
    double foldY,
    double radius,
  ) {
    return Path()
      ..moveTo(left + radius, top)
      ..lineTo(foldX, top)
      ..lineTo(right, foldY)
      ..lineTo(right, bottom - radius)
      ..arcToPoint(
        Offset(right - radius, bottom),
        radius: Radius.circular(radius),
      )
      ..lineTo(left + radius, bottom)
      ..arcToPoint(
        Offset(left, bottom - radius),
        radius: Radius.circular(radius),
      )
      ..lineTo(left, top + radius)
      ..arcToPoint(Offset(left + radius, top), radius: Radius.circular(radius))
      ..close();
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint, {
    int dashSegments = 7,
  }) {
    final step = (2 * math.pi) / dashSegments;
    final sweep = step * 0.54;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < dashSegments; i++) {
      canvas.drawArc(rect, i * step, sweep, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlassSvgPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.g1 != g1 || oldDelegate.g2 != g2;
}
