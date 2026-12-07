import 'package:jjajwo/formation/model/position.dart';

/// 선수 (우리팀 / 용병)
class Player {
  final int id;
  final String name;

  /// 용병 여부 (false 면 우리팀)
  final bool isMercenary;

  /// 선호 포지션 1 ~ 3 순위 (앞일수록 우선)
  final List<Position> preferredPositions;

  const Player({
    required this.id,
    required this.name,
    required this.preferredPositions,
    this.isMercenary = false,
  });
}
