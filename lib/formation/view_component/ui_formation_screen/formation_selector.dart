import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/formation/cubit/formation_cubit.dart';
import 'package:jjajwo/formation/model/formation.dart';

/// AppBar 의 포메이션 선택 (변경 시 같은 선수로 재배치)
class FormationSelector extends StatelessWidget {
  const FormationSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final formation = context.select(
      (FormationCubit cubit) => cubit.state.formation,
    );

    return PopupMenuButton<Formation>(
      initialValue: formation,
      onSelected: context.read<FormationCubit>().changeFormation,
      itemBuilder: (_) => [
        for (final f in Formation.values)
          PopupMenuItem(value: f, child: Text(f.label)),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formation.label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            const Icon(Icons.arrow_drop_down_rounded),
          ],
        ),
      ),
    );
  }
}
