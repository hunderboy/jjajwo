import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/formation/model/formation.dart';
import 'package:jjajwo/formation/model/lineup.dart';
import 'package:jjajwo/formation/model/lineup_planner.dart';
import 'package:jjajwo/formation/model/player.dart';

/// 포메이션 화면 상태
class FormationState {
  final Formation formation;

  /// 쿼터별 배치 (4개)
  final List<QuarterLineup> lineups;

  /// 화면에서 보고 있는 쿼터 (0 ~ 3)
  final int quarter;

  const FormationState({
    required this.formation,
    required this.lineups,
    this.quarter = 0,
  });

  QuarterLineup get currentLineup => lineups[quarter];

  FormationState copyWith({
    Formation? formation,
    List<QuarterLineup>? lineups,
    int? quarter,
  }) {
    return FormationState(
      formation: formation ?? this.formation,
      lineups: lineups ?? this.lineups,
      quarter: quarter ?? this.quarter,
    );
  }
}

/// 포메이션 / 쿼터별 배치 관리
///   생성 시 전체 선수를 4쿼터에 자동 배치하고,
///   포메이션 변경 시 같은 선수로 선호 포지션에 맞춰 재배치한다.
class FormationCubit extends Cubit<FormationState> {
  final List<Player> players;

  late final Map<int, Player> playersById = {for (final p in players) p.id: p};

  FormationCubit({
    required this.players,
    Formation formation = Formation.defaultFormation,
  }) : super(
         FormationState(
           formation: formation,
           lineups: LineupPlanner.plan(players, formation),
         ),
       );

  void selectQuarter(int quarter) => emit(state.copyWith(quarter: quarter));

  void changeFormation(Formation formation) {
    if (formation == state.formation) return;
    emit(
      state.copyWith(
        formation: formation,
        lineups: LineupPlanner.rearrange(state.lineups, players, formation),
      ),
    );
  }

  /// 처음 자동 배치로 되돌린다. (드래그 교체 내용 초기화)
  void autoAssign() {
    emit(state.copyWith(lineups: LineupPlanner.plan(players, state.formation)));
  }

  /// 현재 쿼터의 [slotIndex] 자리에 [playerId] 선수를 놓는다. (드래그 교체)
  void dropPlayer(int playerId, int slotIndex) {
    final lineups = [...state.lineups];
    lineups[state.quarter] = LineupPlanner.dropPlayer(
      state.currentLineup,
      playerId: playerId,
      slotIndex: slotIndex,
    );
    emit(state.copyWith(lineups: lineups));
  }
}
