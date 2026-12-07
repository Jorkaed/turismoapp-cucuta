import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' hide Path;

import '../theme/colors.dart';

double _rand(int seed) {
  final x = math.sin(seed * 12.9898) * 43758.5453;
  return x - x.floorToDouble();
}

/// Capa de respaldo con estilo OpenStreetMap (manzanas, parques y avenidas),
/// tomada del mapa ilustrativo del prototipo. Se ve cuando los mosaicos de
/// OSM no cargan (sin conexión); cuando cargan, quedan encima.
class IllustrativeMapBase extends StatelessWidget {
  const IllustrativeMapBase({super.key, required this.origin});
  final LatLng origin;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    return IgnorePointer(child: CustomPaint(size: Size.infinite, painter: _MapBasePainter(camera, origin)));
  }
}

class _MapBasePainter extends CustomPainter {
  _MapBasePainter(this.camera, this.origin);
  final MapCamera camera;
  final LatLng origin;

  static const step = 0.0009; // ~100 m
  static const parks = {'0,0', '5,-3', '-6,-5', '2,6', '11,5'};

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Colors.white);
    final tl = camera.screenOffsetToLatLng(Offset.zero);
    final br = camera.screenOffsetToLatLng(Offset(size.width, size.height));
    final i0 = ((math.min(tl.longitude, br.longitude) - origin.longitude) / step).floor() - 1;
    final i1 = ((math.max(tl.longitude, br.longitude) - origin.longitude) / step).ceil() + 1;
    final j0 = ((math.min(tl.latitude, br.latitude) - origin.latitude) / step).floor() - 1;
    final j1 = ((math.max(tl.latitude, br.latitude) - origin.latitude) / step).ceil() + 1;
    if ((i1 - i0) * (j1 - j0) > 6000) return;

    final block = Paint()..color = const Color(0xFFEDE6DE);
    final blockStroke = Paint()
      ..color = const Color(0xFFD9CFC5)
      ..style = PaintingStyle.stroke;
    final b1 = Paint()..color = const Color(0xFFDDD3C9);
    final b2 = Paint()..color = const Color(0xFFE2D9CF);
    final park = Paint()..color = const Color(0xFFC8FACC);
    final tree = Paint()..color = const Color(0xFFADD19E);

    Offset at(double i, double j) =>
        camera.latLngToScreenOffset(LatLng(origin.latitude + (j - 0.5) * step, origin.longitude + (i - 0.5) * step));

    for (var i = i0; i < i1; i++) {
      for (var j = j0; j < j1; j++) {
        final r = Rect.fromPoints(at(i + 0.07, j + 0.93), at(i + 0.93, j + 0.07));
        final seed = (i * 73856093) ^ (j * 19349663);
        if (parks.contains('$i,$j')) {
          canvas.drawRRect(RRect.fromRectAndRadius(r, const Radius.circular(4)), park);
          for (var k = 0; k < 5; k++) {
            canvas.drawCircle(
              Offset(r.left + r.width * (0.15 + 0.7 * _rand(seed + k)), r.top + r.height * (0.15 + 0.7 * _rand(seed + k + 9))),
              r.width * (0.06 + 0.04 * _rand(seed + k + 3)),
              tree,
            );
          }
          continue;
        }
        canvas.drawRect(r, block);
        canvas.drawRect(r, blockStroke);
        final d = r.deflate(r.width * 0.05);
        final half = d.width / 2;
        if (_rand(seed) > 0.5) {
          canvas.drawRect(Rect.fromLTWH(d.left, d.top, half - 2, d.height), b1);
          canvas.drawRect(Rect.fromLTWH(d.left + half + 2, d.top, half - 2, half - 2), b1);
          canvas.drawRect(Rect.fromLTWH(d.left + half + 2, d.top + half + 2, half - 2, half - 2), b2);
        } else {
          canvas.drawRect(Rect.fromLTWH(d.left, d.top, d.width, half - 2), b1);
          canvas.drawRect(Rect.fromLTWH(d.left, d.top + half + 2, d.width * 0.6, half - 2), b2);
        }
      }
    }

    void avenue(Offset a, Offset b, Color fill, Color casing, double w) {
      canvas.drawLine(a, b, Paint()
        ..color = casing
        ..strokeWidth = w + 4
        ..strokeCap = StrokeCap.round);
      canvas.drawLine(a, b, Paint()
        ..color = fill
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round);
    }

    final zw = (camera.zoom - 13).clamp(1, 6) * 2.5;
    for (final j in [-5, 5]) {
      avenue(at(i0.toDouble(), j + 0.0), at(i1.toDouble(), j + 0.0), const Color(0xFFF7FABF), const Color(0xFFD6D99A), zw);
    }
    avenue(at(-5, j0.toDouble()), at(-5, j1.toDouble()), const Color(0xFFFCD6A4), const Color(0xFFE3B57A), zw);
    avenue(at(5, j0.toDouble()), at(5, j1.toDouble()), const Color(0xFFF7FABF), const Color(0xFFD6D99A), zw);
    // Río (al oriente del centro)
    canvas.drawLine(at(16, j0.toDouble()), at(13, j1.toDouble()), Paint()
      ..color = const Color(0xFFAAD3DF)
      ..strokeWidth = zw * 3);
  }

  @override
  bool shouldRepaint(covariant _MapBasePainter old) => true;
}

/// Ilustración de fachada patrimonial (arcos y torre) en la paleta de la app.
/// Se muestra mientras carga la foto de referencia o si no está disponible.
class FacadeIllustration extends StatelessWidget {
  const FacadeIllustration({super.key, this.seed = 0});
  final int seed;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _FacadePainter(seed), size: Size.infinite);
}

class _FacadePainter extends CustomPainter {
  _FacadePainter(this.seed);
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final sky = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFFF7E7DF), AppColors.blushStrong],
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, sky);
    // Sol
    canvas.drawCircle(Offset(w * (0.2 + 0.6 * _rand(seed + 1)), h * 0.22), math.min(w, h) * 0.09,
        Paint()..color = AppColors.gold.withValues(alpha: 0.35));

    final wall = Paint()..color = const Color(0xFFE9C9C0);
    final wallShade = Paint()..color = const Color(0xFFD9AFA4);
    final roof = Paint()..color = AppColors.brick;
    final dark = Paint()..color = AppColors.wine.withValues(alpha: 0.85);
    final trim = Paint()..color = Colors.white.withValues(alpha: 0.85);

    final base = h * 0.92;
    final top = h * 0.48;
    // Torre
    final tw = w * 0.18;
    final tx = w * (0.62 + 0.12 * (_rand(seed + 2) - 0.5));
    final towerTop = h * 0.16;
    canvas.drawRect(Rect.fromLTRB(tx, towerTop + tw * 0.4, tx + tw, base), wallShade);
    canvas.drawPath(
      Path()
        ..moveTo(tx - tw * 0.1, towerTop + tw * 0.45)
        ..lineTo(tx + tw / 2, towerTop - tw * 0.35)
        ..lineTo(tx + tw * 1.1, towerTop + tw * 0.45)
        ..close(),
      roof,
    );
    canvas.drawCircle(Offset(tx + tw / 2, towerTop + tw * 0.95), tw * 0.22, trim);
    canvas.drawCircle(Offset(tx + tw / 2, towerTop + tw * 0.95), tw * 0.16, Paint()..color = AppColors.goldInk);
    // Cuerpo principal
    canvas.drawRect(Rect.fromLTRB(w * 0.06, top, w * 0.94, base), wall);
    canvas.drawRect(Rect.fromLTRB(w * 0.04, top - h * 0.035, w * 0.96, top), roof);
    canvas.drawRect(Rect.fromLTRB(w * 0.06, top, w * 0.94, top + h * 0.015), trim);
    // Arcada
    const n = 5;
    final aw = (w * 0.84) / n;
    for (var i = 0; i < n; i++) {
      final x = w * 0.08 + i * aw;
      final r = RRect.fromRectAndCorners(
        Rect.fromLTRB(x + aw * 0.14, top + (base - top) * 0.32, x + aw * 0.86, base),
        topLeft: Radius.circular(aw * 0.36),
        topRight: Radius.circular(aw * 0.36),
      );
      canvas.drawRRect(r, dark);
    }
    // Ventanas superiores
    for (var i = 0; i < n; i++) {
      final x = w * 0.08 + i * aw;
      canvas.drawRect(Rect.fromLTWH(x + aw * 0.32, top + (base - top) * 0.08, aw * 0.36, (base - top) * 0.14), dark);
    }
    // Suelo
    canvas.drawRect(Rect.fromLTRB(0, base, w, h), Paint()..color = const Color(0xFFD9C8BF));
    // Árbol
    final tr = math.min(w, h) * 0.12;
    final tx2 = w * 0.14;
    canvas.drawRect(Rect.fromLTWH(tx2 - tr * 0.08, base - tr * 1.2, tr * 0.16, tr * 1.2), Paint()..color = const Color(0xFF6E4F3A));
    canvas.drawCircle(Offset(tx2, base - tr * 1.5), tr, Paint()..color = const Color(0xFF7FA56B));
    canvas.drawCircle(Offset(tx2 + tr * 0.5, base - tr * 1.2), tr * 0.7, Paint()..color = const Color(0xFF6C9459));
  }

  @override
  bool shouldRepaint(covariant _FacadePainter old) => old.seed != seed;
}
