import 'package:flutter_test/flutter_test.dart';

import 'package:jjajwo/formation/cubit/formation_cubit.dart';
import 'package:jjajwo/formation/model/formation.dart';
import 'package:jjajwo/formation/model/lineup.dart';
import 'package:jjajwo/formation/model/lineup_planner.dart';
import 'package:jjajwo/formation/model/player.dart';
import 'package:jjajwo/formation/model/position.dart';
import 'package:jjajwo/formation/model/sample_players.dart';

/// 쿼터 / 전후반별로 뛴 선수 id
Set<int> _firstHalf(QuarterLineup q) => q.map((s) => s.firstHalf).toSet();
Set<int> _secondHalf(QuarterLineup q) => q.map((s) => s.secondHalf).toSet();

void main() {
  group('LineupPlanner', () {
    test('선수별 목표 하프 수는 최대 1(0.5쿼터) 차이이고, 남는 몫은 우리팀이 먼저 받는다', () {
      // 16명 → 88 하프 / 16 = 5 … 8
      final targets = LineupPlanner.targetHalves(samplePlayers, 11);

      expect(targets.values.fold(0, (a, b) => a + b), 88);
      expect(targets.values.toSet(), {5, 6});
      for (final p in samplePlayers.where((p) => p.isMercenary)) {
        expect(targets[p.id], 5);
      }
    });

    test('4쿼터 모두 전/후반 11명씩 중복 없이 배치하고, 모두 공평하게 뛴다', () {
      final lineups = LineupPlanner.plan(samplePlayers, Formation.f433);

      expect(lineups, hasLength(4));
      for (final q in lineups) {
        expect(q, hasLength(11));
        expect(_firstHalf(q), hasLength(11));
        expect(_secondHalf(q), hasLength(11));
      }

      final targets = LineupPlanner.targetHalves(samplePlayers, 11);
      for (final p in samplePlayers) {
        expect(LineupPlanner.playedHalves(lineups, p.id), targets[p.id]);
      }
    });

    test('선수가 11 ~ 22명이어도 쿼터마다 11명이고 출전은 0.5쿼터 이내로 공평하다', () {
      for (var n = 11; n <= 22; n++) {
        final players = [
          ...samplePlayers.take(n),
          for (var id = 17; id <= n; id++)
            Player(
              id: id,
              name: '용병$id',
              isMercenary: true,
              preferredPositions: const [Position.cm],
            ),
        ];

        final lineups = LineupPlanner.plan(players, Formation.f4231);

        for (final q in lineups) {
          expect(_firstHalf(q), hasLength(11), reason: '$n명');
          expect(_secondHalf(q), hasLength(11), reason: '$n명');
        }
        final played = [
          for (final p in players) LineupPlanner.playedHalves(lineups, p.id),
        ];
        expect(
          played.reduce((a, b) => a > b ? a : b) -
              played.reduce((a, b) => a < b ? a : b),
          lessThanOrEqualTo(1),
          reason: '$n명',
        );
      }
    });

    test('0.5쿼터만 뛰는 경우 같은 자리의 교체로 표시된다', () {
      final lineups = LineupPlanner.plan(samplePlayers, Formation.f433);

      final subs = lineups.expand((q) => q).where((s) => s.hasSubstitution);
      expect(subs, isNotEmpty);
      // 홀수 하프(x.5 쿼터)를 뛰는 선수는 모두 교체 자리에서 뛴다
      for (final p in samplePlayers) {
        if (LineupPlanner.playedHalves(lineups, p.id).isOdd) {
          expect(
            subs.any((s) => s.firstHalf == p.id || s.secondHalf == p.id),
            isTrue,
          );
        }
      }
    });

    test('선호 포지션을 고려해 배치한다 (골키퍼 자리는 GK 선호 선수)', () {
      final lineups = LineupPlanner.plan(samplePlayers, Formation.f433);
      final byId = {for (final p in samplePlayers) p.id: p};
      final gkIndex = Formation.f433.slots.indexWhere(
        (s) => s.position == Position.gk,
      );

      for (final q in lineups) {
        final gk = q[gkIndex];
        expect(byId[gk.firstHalf]!.preferredPositions, contains(Position.gk));
        expect(byId[gk.secondHalf]!.preferredPositions, contains(Position.gk));
      }

      // 1지망 자리에 선 선수가 절반 이상
      final first = lineups.first;
      var matched = 0;
      for (var i = 0; i < first.length; i++) {
        final pos = Formation.f433.slots[i].position;
        if (byId[first[i].firstHalf]!.preferredPositions.first == pos) {
          matched++;
        }
      }
      expect(matched, greaterThanOrEqualTo(6));
    });

    test('포메이션을 바꾸면 같은 선수로 새 포지션에 재배치한다', () {
      final before = LineupPlanner.plan(samplePlayers, Formation.f433);
      final after = LineupPlanner.rearrange(
        before,
        samplePlayers,
        Formation.f442,
      );

      for (var q = 0; q < 4; q++) {
        expect(_firstHalf(after[q]), _firstHalf(before[q]));
        expect(_secondHalf(after[q]), _secondHalf(before[q]));
      }
      // 4-4-2 의 ST 두 자리에 공격수가 선다
      final byId = {for (final p in samplePlayers) p.id: p};
      for (var i = 0; i < 11; i++) {
        if (Formation.f442.slots[i].position == Position.st) {
          final player = byId[after.first[i].firstHalf]!;
          expect(
            player.preferredPositions.any((p) => p.line == PositionLine.fw),
            isTrue,
          );
        }
      }
    });

    test('그라운드 선수끼리 드래그하면 자리를 맞바꾼다', () {
      const lineup = [
        SlotAssignment(firstHalf: 1, secondHalf: 1),
        SlotAssignment(firstHalf: 2, secondHalf: 3),
      ];

      final next = LineupPlanner.dropPlayer(lineup, playerId: 2, slotIndex: 0);

      expect(next[0], const SlotAssignment(firstHalf: 2, secondHalf: 3));
      expect(next[1], const SlotAssignment(firstHalf: 1, secondHalf: 1));
    });

    test('벤치 선수를 드래그하면 그 자리를 쿼터 전체로 교체한다', () {
      const lineup = [
        SlotAssignment(firstHalf: 1, secondHalf: 1),
        SlotAssignment(firstHalf: 2, secondHalf: 3),
      ];

      final next = LineupPlanner.dropPlayer(lineup, playerId: 9, slotIndex: 1);

      expect(next[0], lineup[0]);
      expect(next[1], const SlotAssignment(firstHalf: 9, secondHalf: 9));
    });
  });

  group('FormationCubit', () {
    test('포메이션을 정하지 않으면 4-3-3 으로 자동 배치한다', () async {
      final cubit = FormationCubit(players: samplePlayers);

      expect(cubit.state.formation, Formation.f433);
      expect(cubit.state.lineups, hasLength(4));
      expect(cubit.state.quarter, 0);
      await cubit.close();
    });

    test('포메이션 변경 / 쿼터 선택 / 드래그 교체가 상태에 반영된다', () async {
      final cubit = FormationCubit(players: samplePlayers);
      final players = _firstHalf(cubit.state.lineups[1]);

      cubit.selectQuarter(1);
      cubit.changeFormation(Formation.f352);

      expect(cubit.state.quarter, 1);
      expect(cubit.state.formation, Formation.f352);
      expect(_firstHalf(cubit.state.lineups[1]), players);

      final bench = samplePlayers
          .map((p) => p.id)
          .firstWhere((id) => !players.contains(id));
      cubit.dropPlayer(bench, 0);

      expect(
        cubit.state.lineups[1][0],
        SlotAssignment(firstHalf: bench, secondHalf: bench),
      );
      expect(cubit.state.lineups[0], isNot(same(cubit.state.lineups[1])));
      await cubit.close();
    });
  });

  test('샘플 선수는 우리팀 다음에 용병이고, 선호 포지션은 1~3개다', () {
    expect(samplePlayers.length, greaterThan(11));
    final firstMercenary = samplePlayers.indexWhere((p) => p.isMercenary);
    expect(
      samplePlayers.skip(firstMercenary).every((p) => p.isMercenary),
      isTrue,
    );
    for (final Player p in samplePlayers) {
      expect(p.preferredPositions.length, inInclusiveRange(1, 3));
    }
  });
}
