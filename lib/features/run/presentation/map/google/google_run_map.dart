import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../domain/route_point.dart';
import '../run_map.dart';
import 'route_markers.dart';
import 'route_point_lat_lng.dart';
import 'route_polylines.dart';
import 'run_map_style.dart';

class GoogleRunMap extends StatefulWidget {
  const GoogleRunMap({super.key, required this.data});

  final RunMapData data;

  @override
  State<GoogleRunMap> createState() => _GoogleRunMapState();
}

class _GoogleRunMapState extends State<GoogleRunMap> {
  static const _initialZoom = 17.0;

  final _polylines = RoutePolylines();
  GoogleMapController? _controller;

  // Continua valendo quando o sinal cai, para o mapa não sumir.
  RoutePoint? _lastPosition;

  @override
  void initState() {
    super.initState();
    _lastPosition = widget.data.currentPosition;
  }

  @override
  void didUpdateWidget(GoogleRunMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previousPosition = _lastPosition;
    _lastPosition = widget.data.currentPosition ?? previousPosition;

    final hasMoved = _lastPosition != previousPosition;
    final hasRecentered =
        widget.data.isFollowing && !oldWidget.data.isFollowing;
    if (hasMoved || hasRecentered) _followRunner();
  }

  void _onMapCreated(GoogleMapController controller) {
    _controller = controller;
    // O corredor pode ter andado enquanto o mapa era criado.
    _followRunner();
  }

  void _followRunner() {
    final position = _lastPosition;
    if (!widget.data.isFollowing || position == null) return;
    // Só o centro muda: o zoom escolhido pelo usuário é mantido.
    unawaited(
      _controller?.animateCamera(CameraUpdate.newLatLng(position.toLatLng())),
    );
  }

  @override
  Widget build(BuildContext context) {
    final position = _lastPosition;
    if (position == null) return const _WaitingForPosition();

    final segments = widget.data.segments;
    return _DragListener(
      onDrag: () => widget.data.onFollowingChanged(false),
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: position.toLatLng(),
          zoom: _initialZoom,
        ),
        onMapCreated: _onMapCreated,
        style: runMapStyle,
        polylines: _polylines.build(segments),
        markers: RouteMarkers.build(
          start: segments.expand((segment) => segment).firstOrNull,
          position: position,
        ),
        // Afasta o logo do Google dos cantos arredondados do cartão.
        padding: const EdgeInsets.all(AppSpacing.sm),
        rotateGesturesEnabled: false,
        tiltGesturesEnabled: false,
        compassEnabled: false,
        buildingsEnabled: false,
        mapToolbarEnabled: false,
        zoomControlsEnabled: false,
        myLocationButtonEnabled: false,
      ),
    );
  }
}

class _WaitingForPosition extends StatelessWidget {
  const _WaitingForPosition();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        // Deixa livres a legenda e os botões que ficam sobre o mapa.
        padding: EdgeInsets.symmetric(horizontal: 64),
        child: Text(
          'O mapa aparece quando o GPS encontrar você.',
          textAlign: TextAlign.center,
          style: AppTextStyles.bodySmall,
        ),
      ),
    );
  }
}

// O onCameraMoveStarted do mapa não diz se foi o dedo do usuário ou a animação
// do app que moveu a câmera, então o arrasto é detectado pelos toques.
class _DragListener extends StatefulWidget {
  const _DragListener({required this.onDrag, required this.child});

  final VoidCallback onDrag;
  final Widget child;

  @override
  State<_DragListener> createState() => _DragListenerState();
}

class _DragListenerState extends State<_DragListener> {
  Offset? _start;

  void _onPointerMove(PointerMoveEvent event) {
    final start = _start;
    if (start == null || (event.position - start).distance <= kTouchSlop) {
      return;
    }
    _start = null;
    widget.onDrag();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) => _start = event.position,
      onPointerMove: _onPointerMove,
      child: widget.child,
    );
  }
}
