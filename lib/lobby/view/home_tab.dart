import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:jjajwo/common/di/locator.dart';
import 'package:jjajwo/common/dio/sample/sample_post_model.dart';
import 'package:jjajwo/common/layout/default_layout.dart';
import 'package:jjajwo/common/pagination/bloc/pagination_bloc.dart';
import 'package:jjajwo/common/pagination/repository/base_pagination_repository.dart';
import 'package:jjajwo/common/pagination/view/pagination_list_view.dart';
import 'package:jjajwo/common/theme/app_colors.dart';
import 'package:jjajwo/l10n/l10n.dart';

/// 홈 탭
/// 공통 페이지네이션(PaginationListView) 사용 예시 : 샘플 게시글을 20개씩 무한스크롤로 불러온다.
class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultLayout(
      title: context.l10n.tabHome,
      body: BlocProvider(
        create: (_) => PaginationBloc<SamplePostModel>(
          repository: getIt<IBasePaginationRepository<SamplePostModel>>(),
        ),
        child: PaginationListView<SamplePostModel>(
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, _, item) => ListTile(
            leading: CircleAvatar(
              backgroundColor: context.colors.surfaceSubtle,
              child: Text('${item.id}', style: const TextStyle(fontSize: 12)),
            ),
            title: Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              item.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
