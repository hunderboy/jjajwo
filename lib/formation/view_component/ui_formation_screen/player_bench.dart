import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/const/colors.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/formation/cubit/formation_cubit.dart';
import 'package:jjajwo/formation/model/lineup.dart';
import 'package:jjajwo/formation/model/lineup_planner.dart';
import 'package:jjajwo/formation/model/player.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 하단 선수 목록 : 우리팀 → 용병 순서, 한 줄에 4명
/// 선수를 길게 눌러 그라운드 자리에 놓으면 교체된다.
class PlayerBench extends StatelessWidget {
  const PlayerBench({super.key});

  @override
  Widget build(BuildContext context) {
    final players = context.read<FormationCubit>().players;
    final state = context.watch<FormationCubit>().state;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
          sliver: SliverToBoxAdapter(
            child: Text(
              context.l10n.formationDragHint,
              style: TextStyle(
                fontSize: 11,
                color: context.colors.textTertiary,
              ),
            ),
          ),
        ),
        ..._section(
          context,
          title: context.l10n.formationOurTeam,
          players: players.where((p) => !p.isMercenary).toList(),
          state: state,
        ),
        ..._section(
          context,
          title: context.l10n.formationMercenary,
          players: players.where((p) => p.isMercenary).toList(),
          state: state,
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
      ],
    );
  }

  List<Widget> _section(
    BuildContext context, {
    required String title,
    required List<Player> players,
    required FormationState state,
  }) {
    if (players.isEmpty) return const [];

    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
        sliver: SliverToBoxAdapter(
          child: Text(
            '$title ${players.length}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: context.colors.textPrimary,
            ),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisExtent: 64,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
          ),
          itemCount: players.length,
          itemBuilder: (_, index) {
            final player = players[index];
            return _BenchPlayerCard(
              player: player,
              slot: state.currentLineup
                  .where((s) => s.contains(player.id))
                  .firstOrNull,
              playedHalves: LineupPlanner.playedHalves(
                state.lineups,
                player.id,
              ),
            );
          },
        ),
      ),
    ];
  }
}

/// 선수 카드 : 이름 / 선호 포지션 / 전체 출전 쿼터
/// 현재 쿼터에 뛰면 파란 테두리, 0.5 쿼터 교체면 주황 테두리
class _BenchPlayerCard extends StatelessWidget {
  final Player player;

  /// 현재 쿼터에 서는 자리 (벤치면 null)
  final SlotAssignment? slot;
  final int playedHalves;

  const _BenchPlayerCard({
    required this.player,
    required this.slot,
    required this.playedHalves,
  });

  @override
  Widget build(BuildContext context) {
    final card = _buildCard(context);

    return LongPressDraggable<int>(
      data: player.id,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(width: 80, height: 64, child: card),
      ),
      childWhenDragging: Opacity(opacity: 0.4, child: card),
      child: card,
    );
  }

  Widget _buildCard(BuildContext context) {
    final colors = context.colors;
    final borderColor = switch (slot) {
      null => colors.divider,
      final s when s.hasSubstitution => AppColor.Substitution_Orange,
      _ => AppColor.Primary,
    };
    final quarters = playedHalves.isEven
        ? '${playedHalves ~/ 2}'
        : (playedHalves / 2).toStringAsFixed(1);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
      decoration: BoxDecoration(
        color: colors.surfaceSubtle,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: slot == null ? 1 : 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            player.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
          Text(
            player.preferredPositions.map((p) => p.label).join('·'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10, color: colors.textSecondary),
          ),
          Text(
            context.l10n.formationPlayed(quarters),
            style: TextStyle(fontSize: 10, color: colors.textTertiary),
          ),
        ],
      ),
    );
  }
}
