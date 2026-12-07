/// 한 자리의 쿼터 전반 / 후반 선수 id
/// 둘이 다르면 쿼터 중간에 교체 (각자 0.5 쿼터)
class SlotAssignment {
  final int firstHalf;
  final int secondHalf;

  const SlotAssignment({required this.firstHalf, required this.secondHalf});

  /// 쿼터 전체를 한 선수가 뛴다
  const SlotAssignment.full(int playerId)
    : firstHalf = playerId,
      secondHalf = playerId;

  bool get hasSubstitution => firstHalf != secondHalf;

  bool contains(int playerId) =>
      firstHalf == playerId || secondHalf == playerId;

  @override
  bool operator ==(Object other) =>
      other is SlotAssignment &&
      other.firstHalf == firstHalf &&
      other.secondHalf == secondHalf;

  @override
  int get hashCode => Object.hash(firstHalf, secondHalf);
}

/// 한 쿼터의 배치 : [i] 는 Formation.slots[i] 자리
typedef QuarterLineup = List<SlotAssignment>;
