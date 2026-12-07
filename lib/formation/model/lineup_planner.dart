import 'package:jjajwo/formation/model/formation.dart';
import 'package:jjajwo/formation/model/lineup.dart';
import 'package:jjajwo/formation/model/player.dart';
import 'package:jjajwo/formation/model/position.dart';

/// 4쿼터 포메이션 자동 배치
///
/// 한 쿼터를 전반 / 후반(각 0.5 쿼터)으로 나눠 총 8구간을 차례로 채운다.
///   1. 선수별 목표 출전 구간 수를 정한다. (최대 1구간 = 0.5 쿼터 차이, 남는 몫은 우리팀 먼저)
///   2. 구간마다 남은 출전이 많은 선수부터 고른다.
///      - 남은 구간을 모두 뛰어야 하는 선수는 반드시 출전 (그래야 끝까지 공평하게 나눠진다)
///      - 쿼터마다 골키퍼 선호 선수를 한 명 지정해 출전시킨다.
///      - 후반에는 전반 선수를 최대한 유지한다. (바뀌는 자리가 쿼터 중간 교체)
///   3. 쿼터 전반은 선호 포지션 순위로 자리를 정하고, 후반에 들어오는 선수는 나간 선수 자리에 선다.
class LineupPlanner {
  LineupPlanner._();

  static const quarterCount = 4;
  static const _segments = quarterCount * 2;

  /// 선수별 목표 출전 구간 수 (1구간 = 0.5 쿼터)
  static Map<int, int> targetHalves(List<Player> players, int slotCount) {
    final total = slotCount * _segments;
    final base = total ~/ players.length;
    var extra = total % players.length;
    final ordered = [
      ...players.where((p) => !p.isMercenary),
      ...players.where((p) => p.isMercenary),
    ];
    return {for (final p in ordered) p.id: base + (extra-- > 0 ? 1 : 0)};
  }

  /// 선수가 뛴 구간 수 (1구간 = 0.5 쿼터)
  static int playedHalves(List<QuarterLineup> lineups, int playerId) {
    var halves = 0;
    for (final slot in lineups.expand((q) => q)) {
      if (slot.firstHalf == playerId) halves++;
      if (slot.secondHalf == playerId) halves++;
    }
    return halves;
  }

  /// 전체 선수를 4쿼터에 자동 배치한다. (선수는 자리 수 이상이어야 한다)
  static List<QuarterLineup> plan(List<Player> players, Formation formation) {
    final slotCount = formation.slots.length;
    assert(players.length >= slotCount, '선수가 $slotCount명 이상 필요합니다.');

    final remaining = targetHalves(players, slotCount);
    final keepers = _designateKeepers(players, remaining);

    final lineups = <QuarterLineup>[];
    for (var q = 0; q < quarterCount; q++) {
      final first = _pick(
        players,
        remaining,
        keepers,
        segment: q * 2,
        count: slotCount,
      );
      final second = _pick(
        players,
        remaining,
        keepers,
        segment: q * 2 + 1,
        count: slotCount,
        previous: first,
      );
      lineups.add(_assignQuarter(first, second, formation));
    }
    return lineups;
  }

  /// 같은 선수 구성으로 새 포메이션의 자리에 다시 배치한다. (포메이션 변경 시)
  static List<QuarterLineup> rearrange(
    List<QuarterLineup> lineups,
    List<Player> players,
    Formation formation,
  ) {
    final byId = {for (final p in players) p.id: p};
    return [
      for (final q in lineups)
        _assignQuarter(
          [for (final s in q) byId[s.firstHalf]!],
          [for (final s in q) byId[s.secondHalf]!],
          formation,
        ),
    ];
  }

  /// 드래그로 [playerId] 선수를 [slotIndex] 자리에 놓는다.
  ///   이미 이 쿼터에 뛰는 선수면 두 자리를 맞바꾸고, 벤치 선수면 그 자리를 쿼터 전체로 맡는다.
  static QuarterLineup dropPlayer(
    QuarterLineup lineup, {
    required int playerId,
    required int slotIndex,
  }) {
    final from = lineup.indexWhere((s) => s.contains(playerId));
    if (from == slotIndex) return lineup;

    final next = [...lineup];
    if (from >= 0) {
      next[from] = lineup[slotIndex];
      next[slotIndex] = lineup[from];
    } else {
      next[slotIndex] = SlotAssignment.full(playerId);
    }
    return next;
  }

  /// 쿼터별 골키퍼 (GK 선호 선수에게 쿼터를 이어서 나눠 주고, 목표 출전 수를 넘지 않게 한다)
  static List<Player?> _designateKeepers(
    List<Player> players,
    Map<int, int> targets,
  ) {
    final keepers =
        players
            .where((p) => p.preferredPositions.contains(Position.gk))
            .toList()
          ..sort(
            (a, b) => a.preferredPositions
                .indexOf(Position.gk)
                .compareTo(b.preferredPositions.indexOf(Position.gk)),
          );
    if (keepers.isEmpty) return List.filled(quarterCount, null);

    final used = <Player, int>{};
    return [
      for (var q = 0; q < quarterCount; q++)
        () {
          final keeper = keepers[q * keepers.length ~/ quarterCount];
          final quarters = used[keeper] ?? 0;
          if ((quarters + 1) * 2 > targets[keeper.id]!) return null;
          used[keeper] = quarters + 1;
          return keeper;
        }(),
    ];
  }

  /// [segment](0 ~ 7) 구간에 뛸 선수를 고르고 남은 출전 수를 줄인다.
  static List<Player> _pick(
    List<Player> players,
    Map<int, int> remaining,
    List<Player?> keepers, {
    required int segment,
    required int count,
    List<Player>? previous,
  }) {
    final segmentsLeft = _segments - segment;
    final keeper = keepers[segment ~/ 2];
    final mustCount = players
        .where((p) => remaining[p.id]! >= segmentsLeft)
        .length;

    // 이후 골키퍼로 뛸 몫을 뺀 출전 가능 수
    int available(Player p) {
      var reserved = 0;
      for (var s = segment + 1; s < _segments; s++) {
        if (keepers[s ~/ 2] == p) reserved++;
      }
      return remaining[p.id]! - reserved;
    }

    int priority(Player p) {
      if (remaining[p.id]! >= segmentsLeft) return 0; // 남은 구간을 모두 뛰어야 공평
      if (p == keeper && mustCount < count) return 0; // 이번 쿼터 골키퍼
      if (available(p) <= 0) return 3; // 남은 출전은 골키퍼로 아껴 둔다
      if (previous != null && !previous.contains(p)) return 2; // 후반 : 전반 선수 유지
      return 1;
    }

    final order = {for (var i = 0; i < players.length; i++) players[i]: i};
    final candidates = players.where((p) => remaining[p.id]! > 0).toList()
      ..sort((a, b) {
        final byPriority = priority(a).compareTo(priority(b));
        if (byPriority != 0) return byPriority;
        final byAvailable = available(b).compareTo(available(a));
        if (byAvailable != 0) return byAvailable;
        return order[a]!.compareTo(order[b]!);
      });

    final picked = candidates.take(count).toList();
    for (final p in picked) {
      remaining[p.id] = remaining[p.id]! - 1;
    }
    return picked;
  }

  /// 쿼터 전반은 선호 포지션으로 자리를 정하고, 후반에 들어오는 선수는 나간 선수 자리에 세운다.
  static QuarterLineup _assignQuarter(
    List<Player> first,
    List<Player> second,
    Formation formation,
  ) {
    final positions = formation.slots.map((s) => s.position).toList();
    final firstBySlot = _assignSlots(first, positions);

    final secondBySlot = [...firstBySlot];
    final vacant = [
      for (var i = 0; i < positions.length; i++)
        if (!second.contains(firstBySlot[i])) i,
    ];
    final incoming = second.where((p) => !first.contains(p)).toList();
    final placed = _assignSlots(incoming, [
      for (final i in vacant) positions[i],
    ]);
    for (var k = 0; k < vacant.length; k++) {
      secondBySlot[vacant[k]] = placed[k];
    }

    return [
      for (var i = 0; i < positions.length; i++)
        SlotAssignment(
          firstHalf: firstBySlot[i].id,
          secondHalf: secondBySlot[i].id,
        ),
    ];
  }

  /// 자리별 선수 (선호 포지션 비용의 합이 작아지도록 : 낮은 비용부터 채운 뒤 두 자리 맞바꾸기로 개선)
  static List<Player> _assignSlots(
    List<Player> players,
    List<Position> positions,
  ) {
    final n = positions.length;
    int cost(int slot, int player) =>
        _positionCost(players[player], positions[slot]);

    final pairs = [
      for (var s = 0; s < n; s++)
        for (var p = 0; p < n; p++) (s, p),
    ]..sort((a, b) => cost(a.$1, a.$2).compareTo(cost(b.$1, b.$2)));

    final bySlot = List.filled(n, -1);
    final used = <int>{};
    for (final (s, p) in pairs) {
      if (bySlot[s] != -1 || used.contains(p)) continue;
      bySlot[s] = p;
      used.add(p);
    }

    for (var improved = true; improved;) {
      improved = false;
      for (var a = 0; a < n; a++) {
        for (var b = a + 1; b < n; b++) {
          final now = cost(a, bySlot[a]) + cost(b, bySlot[b]);
          final swapped = cost(a, bySlot[b]) + cost(b, bySlot[a]);
          if (swapped < now) {
            final temp = bySlot[a];
            bySlot[a] = bySlot[b];
            bySlot[b] = temp;
            improved = true;
          }
        }
      }
    }
    return [for (final p in bySlot) players[p]];
  }

  /// 자리 적합도 비용 (작을수록 적합)
  ///   선호 1 ~ 3순위 : 0 ~ 2 / 같은 라인 : 4 ~ 6 / 그 밖 : 10 / 골키퍼 ↔ 필드 : 20
  static int _positionCost(Player player, Position slot) {
    final prefs = player.preferredPositions;
    final rank = prefs.indexOf(slot);
    if (rank >= 0) return rank;
    if (slot == Position.gk || prefs.first == Position.gk) return 20;
    final sameLine = prefs.indexWhere((p) => p.line == slot.line);
    if (sameLine >= 0) return 4 + sameLine;
    return 10;
  }
}
