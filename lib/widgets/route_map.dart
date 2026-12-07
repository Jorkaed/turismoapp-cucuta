import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';

import '../logic/generador_rutas.dart';
import '../data/models.dart';
import '../state/app_scope.dart';
import '../theme/app_theme.dart';
import '../theme/colors.dart';
import 'illustrations.dart';

/// Mapa de la ruta sobre OpenStreetMap (sin costo ni clave), con paradas
/// numeradas y el trazado en el orden propuesto por el motor.
class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.plan,
    this.activeIndex,
    this.doneCount = 0,
    this.onSelectStop,
    this.insetTop = 110,
    this.insetBottom = 56,
  });

  final RoutePlan plan;
  final int? activeIndex;
  final int doneCount;
  final ValueChanged<String>? onSelectStop;
  final double insetTop;
  final double insetBottom;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final stops = plan.stops.map((s) => s.site.location).toList();
    final startIsFirstStop = stops.isNotEmpty &&
        GeneradorRutas.haversineMeters(stops.first, plan.startCoords) < 30;
    final all = startIsFirstStop ? stops : [plan.startCoords, ...stops];
    final key = all.map((p) => '${p.latitude},${p.longitude}').join('|');

    return FlutterMap(
      key: ValueKey(key),
      options: MapOptions(
        initialCameraFit: CameraFit.coordinates(
          coordinates: all,
          padding: EdgeInsets.fromLTRB(70, insetTop, 70, insetBottom),
          maxZoom: 17,
        ),
        backgroundColor: const Color(0xFFF2EFE9),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.drag | InteractiveFlag.pinchZoom | InteractiveFlag.doubleTapZoom,
        ),
      ),
      children: [
        IllustrativeMapBase(origin: GeneradorRutas.parqueSantander),
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'co.edu.unipamplona.turismoapp',
          maxZoom: 19,
        ),
        PolylineLayer(polylines: [
          Polyline(
            points: all,
            strokeWidth: 5,
            color: AppColors.brick,
            borderStrokeWidth: 2.5,
            borderColor: Colors.white,
            strokeJoin: StrokeJoin.round,
            strokeCap: StrokeCap.round,
          ),
        ]),
        MarkerLayer(markers: [
          if (!startIsFirstStop)
            Marker(
              point: plan.startCoords,
              width: 260,
              height: 48,
              child: _Labeled(
                label: plan.start == StartPoint.ubicacion ? t.mapYourLocation : '${t.mapStart} · Parque Santander',
                dot: plan.start == StartPoint.ubicacion ? _locationDot() : _startDot(),
                radius: plan.start == StartPoint.ubicacion ? 9 : 11,
              ),
            ),
          for (var i = 0; i < plan.stops.length; i++)
            Marker(
              point: plan.stops[i].site.location,
              width: 260,
              height: 56,
              child: GestureDetector(
                onTap: onSelectStop == null ? null : () => onSelectStop!(plan.stops[i].site.id),
                child: _Labeled(
                  label: i == 0 && startIsFirstStop
                      ? '${plan.stops[i].site.shortName} · ${t.mapStart}'
                      : plan.stops[i].site.shortName,
                  radius: activeIndex == i ? 17 : 14,
                  left: i.isOdd,
                  dot: _stopDot(i, active: activeIndex == i, done: i < doneCount),
                ),
              ),
            ),
        ]),
        Positioned(
          right: 12,
          bottom: insetBottom - 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(6)),
            child: Text(t.mapCredit, style: txt(12, color: AppColors.inkMuted)),
          ),
        ),
      ],
    );
  }

  Widget _stopDot(int i, {required bool active, required bool done}) {
    final r = active ? 17.0 : 14.0;
    final fill = active ? AppColors.gold : (done ? AppColors.wine : AppColors.brick);
    return Container(
      width: r * 2 + (active ? 16 : 0),
      height: r * 2 + (active ? 16 : 0),
      alignment: Alignment.center,
      decoration: active
          ? BoxDecoration(color: AppColors.gold.withValues(alpha: 0.35), shape: BoxShape.circle)
          : null,
      child: Container(
        width: r * 2,
        height: r * 2,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.2), blurRadius: 4, offset: const Offset(0, 1))],
        ),
        child: Text('${i + 1}', style: txt(14, weight: FontWeight.w700, color: active ? AppColors.onGold : Colors.white)),
      ),
    );
  }

  Widget _startDot() => Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          color: AppColors.wine,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
      );

  Widget _locationDot() => Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: AppColors.locationBlue.withValues(alpha: 0.18), shape: BoxShape.circle),
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: AppColors.locationBlue,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
        ),
      );
}

/// Punto centrado en la coordenada con su etiqueta a la derecha (o izquierda).
class _Labeled extends StatelessWidget {
  const _Labeled({required this.label, required this.dot, required this.radius, this.left = false});
  final String label;
  final Widget dot;
  final double radius;
  final bool left;

  @override
  Widget build(BuildContext context) {
    final style = txt(14, weight: FontWeight.w600, color: const Color(0xFF3A2826));
    final text = Stack(children: [
      Text(label,
          style: style.copyWith(
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = 4
                ..strokeJoin = StrokeJoin.round
                ..color = Colors.white)),
      Text(label, style: style),
    ]);
    return LayoutBuilder(builder: (context, c) {
      final cx = c.maxWidth / 2;
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: Center(child: dot)),
          Positioned(
            top: 0,
            bottom: 0,
            left: left ? null : cx + radius + 6,
            right: left ? cx + radius + 6 : null,
            child: Align(alignment: left ? Alignment.centerRight : Alignment.centerLeft, child: text),
          ),
        ],
      );
    });
  }
}
