import 'package:jjajwo/formation/model/position.dart';

/// 그라운드 위 한 자리
/// x : 0(왼쪽) ~ 1(오른쪽), y : 0(상대 골문) ~ 1(우리 골문)
class FormationSlot {
  final Position position;
  final double x;
  final double y;

  const FormationSlot(this.position, this.x, this.y);
}

/// 11:11 포메이션 (slots 순서가 배치 데이터의 자리 순서)
enum Formation {
  f433('4-3-3', [
    FormationSlot(Position.gk, 0.5, 0.9),
    FormationSlot(Position.lb, 0.13, 0.68),
    FormationSlot(Position.cb, 0.38, 0.72),
    FormationSlot(Position.cb, 0.62, 0.72),
    FormationSlot(Position.rb, 0.87, 0.68),
    FormationSlot(Position.cm, 0.22, 0.47),
    FormationSlot(Position.dm, 0.5, 0.52),
    FormationSlot(Position.cm, 0.78, 0.47),
    FormationSlot(Position.lw, 0.16, 0.22),
    FormationSlot(Position.st, 0.5, 0.16),
    FormationSlot(Position.rw, 0.84, 0.22),
  ]),
  f442('4-4-2', [
    FormationSlot(Position.gk, 0.5, 0.9),
    FormationSlot(Position.lb, 0.13, 0.68),
    FormationSlot(Position.cb, 0.38, 0.72),
    FormationSlot(Position.cb, 0.62, 0.72),
    FormationSlot(Position.rb, 0.87, 0.68),
    FormationSlot(Position.lm, 0.12, 0.44),
    FormationSlot(Position.cm, 0.38, 0.48),
    FormationSlot(Position.cm, 0.62, 0.48),
    FormationSlot(Position.rm, 0.88, 0.44),
    FormationSlot(Position.st, 0.35, 0.18),
    FormationSlot(Position.st, 0.65, 0.18),
  ]),
  f4231('4-2-3-1', [
    FormationSlot(Position.gk, 0.5, 0.9),
    FormationSlot(Position.lb, 0.13, 0.68),
    FormationSlot(Position.cb, 0.38, 0.72),
    FormationSlot(Position.cb, 0.62, 0.72),
    FormationSlot(Position.rb, 0.87, 0.68),
    FormationSlot(Position.dm, 0.35, 0.53),
    FormationSlot(Position.dm, 0.65, 0.53),
    FormationSlot(Position.lw, 0.16, 0.33),
    FormationSlot(Position.am, 0.5, 0.36),
    FormationSlot(Position.rw, 0.84, 0.33),
    FormationSlot(Position.st, 0.5, 0.14),
  ]),
  f352('3-5-2', [
    FormationSlot(Position.gk, 0.5, 0.9),
    FormationSlot(Position.cb, 0.25, 0.71),
    FormationSlot(Position.cb, 0.5, 0.73),
    FormationSlot(Position.cb, 0.75, 0.71),
    FormationSlot(Position.lm, 0.1, 0.44),
    FormationSlot(Position.cm, 0.32, 0.47),
    FormationSlot(Position.dm, 0.5, 0.54),
    FormationSlot(Position.cm, 0.68, 0.47),
    FormationSlot(Position.rm, 0.9, 0.44),
    FormationSlot(Position.st, 0.35, 0.18),
    FormationSlot(Position.st, 0.65, 0.18),
  ]),
  f343('3-4-3', [
    FormationSlot(Position.gk, 0.5, 0.9),
    FormationSlot(Position.cb, 0.25, 0.71),
    FormationSlot(Position.cb, 0.5, 0.73),
    FormationSlot(Position.cb, 0.75, 0.71),
    FormationSlot(Position.lm, 0.12, 0.47),
    FormationSlot(Position.cm, 0.38, 0.5),
    FormationSlot(Position.cm, 0.62, 0.5),
    FormationSlot(Position.rm, 0.88, 0.47),
    FormationSlot(Position.lw, 0.18, 0.21),
    FormationSlot(Position.st, 0.5, 0.15),
    FormationSlot(Position.rw, 0.82, 0.21),
  ]);

  final String label;
  final List<FormationSlot> slots;

  const Formation(this.label, this.slots);

  /// 관리자가 정하지 않았을 때 쓰는 기본 포메이션
  static const defaultFormation = Formation.f433;
}
