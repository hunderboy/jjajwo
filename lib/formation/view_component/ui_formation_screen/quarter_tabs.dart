import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/formation/cubit/formation_cubit.dart';
import 'package:jjajwo/formation/model/lineup_planner.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 1 ~ 4 쿼터 선택
class QuarterTabs extends StatelessWidget {
  const QuarterTabs({super.key});

  @override
  Widget build(BuildContext context) {
    final quarter = context.select(
      (FormationCubit cubit) => cubit.state.quarter,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            for (var q = 0; q < LineupPlanner.quarterCount; q++)
              ButtonSegment(
                value: q,
                label: Text(context.l10n.formationQuarter(q + 1)),
              ),
          ],
          selected: {quarter},
          onSelectionChanged: (selected) =>
              context.read<FormationCubit>().selectQuarter(selected.first),
        ),
      ),
    );
  }
}
