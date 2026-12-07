import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/layout/default_layout.dart';
import 'package:jjajwo/formation/cubit/formation_cubit.dart';
import 'package:jjajwo/formation/model/sample_players.dart';
import 'package:jjajwo/formation/view_component/ui_formation_screen/formation_field.dart';
import 'package:jjajwo/formation/view_component/ui_formation_screen/formation_selector.dart';
import 'package:jjajwo/formation/view_component/ui_formation_screen/player_bench.dart';
import 'package:jjajwo/formation/view_component/ui_formation_screen/quarter_tabs.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 11:11 포메이션 자동 배치 화면
///   상단 2/3 : 쿼터 선택 + 그라운드 (드래그로 자리 교체)
///   하단 1/3 : 우리팀 → 용병 선수 목록 (길게 눌러 그라운드로 끌어 교체)
class FormationScreen extends StatelessWidget {
  static String get routeName => 'formation';

  const FormationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // TODO: 선수 API 가 생기면 samplePlayers 대신 실제 선수 목록을 넘긴다.
      create: (_) => FormationCubit(players: samplePlayers),
      child: Builder(
        builder: (context) => DefaultLayout(
          title: context.l10n.formationTitle,
          actions: [
            const FormationSelector(),
            IconButton(
              tooltip: context.l10n.formationAutoAssign,
              icon: const Icon(Icons.auto_fix_high_rounded),
              onPressed: context.read<FormationCubit>().autoAssign,
            ),
          ],
          body: const Column(
            children: [
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    QuarterTabs(),
                    Expanded(child: FormationField()),
                  ],
                ),
              ),
              Expanded(child: PlayerBench()),
            ],
          ),
        ),
      ),
    );
  }
}
