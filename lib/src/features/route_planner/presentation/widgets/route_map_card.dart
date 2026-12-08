import 'package:material_ui/material_ui.dart';

import '../../domain/entities/route_leg.dart';
import '../../domain/entities/trip_route.dart';

class RouteMapCard extends StatelessWidget {
  const RouteMapCard({super.key, required this.route});

  final TripRoute? route;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        height: 150,
        child: CustomPaint(
          painter: _RouteLegsPainter(route: route, colors: colors),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}

class _RouteLegsPainter extends CustomPainter {
  _RouteLegsPainter({required this.route, required this.colors});

  final TripRoute? route;
  final ColorScheme colors;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()
      ..color = colors.surfaceContainerHighest.withValues(alpha: 0.55);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = colors.outlineVariant.withValues(alpha: 0.35)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * (i / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      final x = size.width * (i / 4);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    final legs = route?.legs ?? const <RouteLeg>[];
    if (legs.isEmpty) {
      return;
    }

    final points = <Offset>[
      _toCanvasOffset(legs.first.departureCoordinates, size),
      for (final leg in legs) _toCanvasOffset(leg.destinationCoordinates, size),
    ];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    final routePaint = Paint()
      ..color = colors.primary
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, routePaint);

    final dotPaint = Paint()..color = colors.primary;
    for (final pt in points) {
      canvas.drawCircle(pt, 5, dotPaint);
    }
  }

  Offset _toCanvasOffset(dynamic geo, Size size) {
    final lat = (geo.latitude as double).clamp(-90.0, 90.0);
    final lng = (geo.longitude as double).clamp(-180.0, 180.0);
    final nx = (lng + 180.0) / 360.0;
    final ny = 1.0 - ((lat + 90.0) / 180.0);
    const padX = 24.0;
    const padY = 20.0;
    return Offset(
      padX + nx * (size.width - padX * 2),
      padY + ny * (size.height - padY * 2),
    );
  }

  @override
  bool shouldRepaint(covariant _RouteLegsPainter oldDelegate) =>
      oldDelegate.route != route || oldDelegate.colors != colors;
}
