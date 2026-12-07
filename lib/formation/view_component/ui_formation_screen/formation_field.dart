import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/const/colors.dart';
import 'package:jjajwo/formation/cubit/formation_cubit.dart';
import 'package:jjajwo/formation/model/lineup.dart';
import 'package:jjajwo/formation/model/player.dart';
import 'package:jjajwo/formation/model/position.dart';

const _chipWidth = 76.0;
const _chipHeight = 66.0;

/// 그라운드 + 현재 쿼터의 선수 배치
/// 선수를 끌어 다른 자리에 놓으면 두 자리를 맞바꾼다.
class FormationField extends StatelessWidget {
  const FormationField({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FormationCubit>().state;
    final players = context.read<FormationCubit>().playersById;
    final lineup = state.currentLineup;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColor.Pitch_Green,
        borderRadius: BorderRadius.circular(8),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _PitchPainter())),
            for (var i = 0; i < lineup.length; i++)
              Positioned(
                left:
                    state.formation.slots[i].x * constraints.maxWidth -
                    _chipWidth / 2,
                top:
                    state.formation.slots[i].y * constraints.maxHeight -
                    _chipHeight / 2,
                width: _chipWidth,
                height: _chipHeight,
                child: _SlotTarget(
                  slotIndex: i,
                  position: state.formation.slots[i].position,
                  assignment: lineup[i],
                  players: players,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 한 자리 : 선수를 끌어 놓을 수 있고(DragTarget), 이 자리 선수를 끌 수도 있다(Draggable)
class _SlotTarget extends StatelessWidget {
  final int slotIndex;
  final Position position;
  final SlotAssignment assignment;
  final Map<int, Player> players;

  const _SlotTarget({
    required this.slotIndex,
    required this.position,
    required this.assignment,
    required this.players,
  });

  @override
  Widget build(BuildContext context) {
    final first = players[assignment.firstHalf]!;
    final second = assignment.hasSubstitution
        ? players[assignment.secondHalf]
        : null;

    return DragTarget<int>(
      onAcceptWithDetails: (details) =>
          context.read<FormationCubit>().dropPlayer(details.data, slotIndex),
      builder: (context, candidates, _) {
        final chip = _FieldPlayerChip(
          position: position,
          first: first,
          second: second,
          highlighted: candidates.isNotEmpty,
        );
        return Draggable<int>(
          data: first.id,
          feedback: Material(
            color: Colors.transparent,
            child: SizedBox(width: _chipWidth, child: chip),
          ),
          childWhenDragging: Opacity(opacity: 0.3, child: chip),
          child: chip,
        );
      },
    );
  }
}

/// 그라운드 위 선수 표시 (쿼터 중간 교체면 후반 선수를 주황색으로 함께 표시)
class _FieldPlayerChip extends StatelessWidget {
  final Position position;
  final Player first;
  final Player? second;
  final bool highlighted;

  const _FieldPlayerChip({
    required this.position,
    required this.first,
    required this.second,
    required this.highlighted,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: highlighted ? AppColor.Primary : Colors.transparent,
              width: 3,
            ),
          ),
          child: Text(
            position.label,
            style: const TextStyle(
              color: AppColor.Pitch_Green,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          first.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (second != null)
          Container(
            margin: const EdgeInsets.only(top: 1),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            decoration: BoxDecoration(
              color: AppColor.Substitution_Orange,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.swap_horiz_rounded,
                  size: 10,
                  color: Colors.white,
                ),
                Flexible(
                  child: Text(
                    second!.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 그라운드 라인 (위가 상대 골문)
class _PitchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColor.Pitch_Line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final w = size.width;
    final h = size.height;
    const inset = 6.0;

    canvas
      ..drawRect(Rect.fromLTRB(inset, inset, w - inset, h - inset), paint)
      ..drawLine(Offset(inset, h / 2), Offset(w - inset, h / 2), paint)
      ..drawCircle(Offset(w / 2, h / 2), h * 0.09, paint)
      // 페널티 박스 / 골 에어리어
      ..drawRect(Rect.fromLTWH(w * 0.22, inset, w * 0.56, h * 0.15), paint)
      ..drawRect(Rect.fromLTWH(w * 0.36, inset, w * 0.28, h * 0.06), paint)
      ..drawRect(
        Rect.fromLTWH(w * 0.22, h - inset - h * 0.15, w * 0.56, h * 0.15),
        paint,
      )
      ..drawRect(
        Rect.fromLTWH(w * 0.36, h - inset - h * 0.06, w * 0.28, h * 0.06),
        paint,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
