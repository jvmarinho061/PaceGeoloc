import 'package:flutter/widgets.dart';

import '../../domain/route_point.dart';


typedef RunMapBuilder = Widget Function(RunMapData data);

class RunMapData {
  const RunMapData({
    required this.segments,
    required this.currentPosition,
    required this.isFollowing,
    required this.onFollowingChanged,
  });

  // Trechos separados por pausas: não devem ser ligados entre si.
  final List<List<RoutePoint>> segments;

  // Nulo enquanto o GPS procura sinal.
  final RoutePoint? currentPosition;

  // Se a câmera acompanha o corredor.
  final bool isFollowing;

  // O mapa avisa com `false` quando o usuário o arrasta.
  final ValueChanged<bool> onFollowingChanged;
}
